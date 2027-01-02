import 'package:flutter/foundation.dart' show mapEquals;
import 'package:latlong2/latlong.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/carrier_quote.dart';
import '../domain/checkout_input.dart';
import '../domain/checkout_stop.dart';
import '../domain/oman_place.dart';
import 'booking_recovery.dart';

export '../domain/checkout_stop.dart';

typedef _Json = Map<String, dynamic>;

const _bookingStages = {'pending_review', 'approved', 'rejected', 'cancelled'};

/// Keep server amounts as exact OMR strings. A malformed response never
/// supplies a price, a booking receipt or a cash reference.
String _amount(Object? value) {
  if (value is String && RegExp(r'^\d+\.\d{3}$').hasMatch(value)) return value;
  throw const FormatException('Invalid OMR amount');
}

String _id(Object? value) {
  if (value is String &&
      RegExp(r'^[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$')
          .hasMatch(value)) {
    return value;
  }
  throw const FormatException('Invalid checkout identifier');
}

// The payment row is shared by all parcels and exists before a cash request.
// Keep its ID separate from the cash reference shown in the app.
typedef _PaymentReferences = ({String? row, String? cash});

String _paymentNumber(Object value) {
  final digits = value.toString();
  if ((value is int || value is String) &&
      RegExp(r'^[1-9][0-9]{0,18}$').hasMatch(digits)) {
    return digits;
  }
  throw const FormatException('Invalid customer payment number');
}

_PaymentReferences _paymentReferences(_Json json) {
  final customer = json['customer_payment_id'];
  final shipping = json['shipping_payment_id'];
  final current = customer == null ? null : _paymentNumber(customer);
  final legacy = shipping == null ? null : _paymentNumber(shipping);
  if (current != null && legacy != null && current != legacy) {
    throw const FormatException('Conflicting payment numbers');
  }
  final number = current ?? legacy;
  final reference = json['payment_id'];
  final status = json['payment_status'] ?? json['status'];
  if (reference == null) {
    final issued =
        const {'awaiting_collection', 'paid', 'collected'}.contains(status);
    return (row: number, cash: issued ? number : null);
  }
  // Earlier API versions issued a UUID and optionally a public payment number.
  if (reference is String && reference.contains('-')) {
    final uuid = _id(reference);
    return (row: number, cash: number ?? uuid);
  }
  final cash = _paymentNumber(reference);
  if (number != null && cash != number) {
    throw const FormatException('Mismatched cash reference');
  }
  return (row: number ?? cash, cash: cash);
}

typedef DeliveryOptions = ({String address, String? codAmount});
typedef DeliveryContact = ({String name, String phone, String contents});
typedef StopPrice = ({String shipping, String? goods, int? hours});

class CheckoutPrice {
  const CheckoutPrice._(
    this.id,
    this.total,
    this.pickupFee,
    this.stops,
    this.donation,
    this.expiresAt,
    this.amountSupported,
  );

  final String id, total, pickupFee;
  final List<StopPrice> stops;
  final String? donation;
  final DateTime expiresAt;
  final bool amountSupported;

  factory CheckoutPrice._parse(_Json json, List<CheckoutStop> stops,
      DateTime started, String? donation, List<String?> goods) {
    final ttl = json['expires_in'];
    final lines = json['lines'];
    if (json['currency'] != 'OMR' ||
        ttl is! int ||
        ttl <= 0 ||
        lines is! List<dynamic> ||
        lines.length != stops.fold<int>(0, (sum, stop) => sum + stop.count) ||
        json['donation_omr'] != (donation ?? '0.000')) {
      throw const FormatException('Invalid checkout quote');
    }
    final total = _amount(json['total_omr']);
    final pickup = _amount(json['pickup_fee_omr']);
    int baisa(String value) => int.parse(value.replaceAll('.', ''));
    // Only the one-time donation contributes to shipping. Goods are
    // collected separately from the recipient for each parcel.
    var sum = baisa(pickup) + (donation == null ? 0 : baisa(_amount(donation)));
    final prices = <StopPrice>[];
    var parcel = 0;
    for (final (index, stop) in stops.indexed) {
      String? unit;
      int? hours;
      for (var i = 0; i < stop.count; i++) {
        final line = lines[parcel];
        if (line is! _Json || line['client_order_id'] != 'parcel-$parcel') {
          throw const FormatException('Mismatched parcel');
        }
        if (line.containsKey('service') &&
            line['service'] != stop.rate.service) {
          throw const FormatException('Mismatched courier service');
        }
        final eta = line['eta_hours'];
        if (eta != null && (eta is! int || eta < 1)) {
          throw const FormatException('Invalid delivery estimate');
        }
        if (i == 0) hours = eta as int?;
        if (eta != hours) {
          throw const FormatException('Inconsistent delivery estimates');
        }
        unit ??= _amount(line['shipping_omr']);
        if (line['shipping_omr'] != unit) {
          throw const FormatException('Mismatched rates');
        }
        sum += baisa(unit);
        parcel++;
      }
      prices.add((shipping: unit!, goods: goods[index], hours: hours));
    }
    if (sum != baisa(total)) {
      throw const FormatException('Mismatched checkout total');
    }
    return CheckoutPrice._(
      _id(json['quote_id']),
      total,
      pickup,
      List.unmodifiable(prices),
      donation,
      started.add(Duration(seconds: ttl)),
      // Older quotes may omit precision metadata. Validate each parcel
      // independently since its amount must fit the shipment ledger exactly.
      json['amount_supported'] != false &&
          prices.every((line) => line.shipping.endsWith('0')),
    );
  }
}

/// One quote and retry key cover the booking, including each parcel's pickup.
class CashCheckout {
  CashCheckout(
    ApiClient client, {
    required CarrierQuote rate,
    required LatLng from,
    required LatLng to,
    required String? branch,
    required int count,
  }) : this.forStops(client, from: from, stops: [
          CheckoutStop(rate: rate, to: to, branch: branch, count: count)
        ]);

  CashCheckout.forStops(this._client,
      {required this.from,
      required List<CheckoutStop> stops,
      this.pickup = '',
      this.pickupPlace,
      List<Place>? pickups,
      this.merchantImport = false,
      this.recovery})
      : pickups = pickups == null ? null : List.unmodifiable(pickups),
        stops = List.unmodifiable(stops) {
    if (pickups != null && pickups.length != stops.length) {
      throw ArgumentError('Every order needs a pickup.');
    }
  }

  final ApiClient _client;
  final BookingRecovery? recovery;
  final bool merchantImport;
  final LatLng from;
  final String pickup;
  final Place? pickupPlace;
  // Existing Excel imports and single-route callers have one shared pickup.
  final List<Place>? pickups;
  Place pickupAt(int index) => pickups?[index] ?? pickupPlace ?? Place(pickup, from);
  bool get multiplePickups => pickups != null && stops.length > 1;
  int get pickupCount => _pickupCount;
  int _pickupCount = 1;
  final List<CheckoutStop> stops;
  int get count => stops.fold(0, (sum, stop) => sum + stop.count);
  String? get donationOmr {
    if (stops.isEmpty) return null;
    final amount = stops.first.rate.donationOmr;
    return stops.every((s) => s.rate.donationOmr == amount) ? amount : null;
  }

  String? _credit;
  String? get credit => _credit;
  bool? _useCredit;
  bool get useCredit => _useCredit == true;
  bool get creditCoversTotal =>
      _credit != null &&
      price != null &&
      BigInt.parse(_credit!.replaceAll('.', '')) >=
          BigInt.parse(price!.total.replaceAll('.', '')) &&
      price!.total != '0.000';

  void selectCredit(bool value) {
    if (!submitted && (!value || creditCoversTotal)) _useCredit = value;
  }

  CheckoutPrice? _price;
  CheckoutPrice? get price => _price;
  late _Json _origin;
  late List<_Json> _orders;
  _Json? _submission;
  bool get submitted => _submission != null;
  String? get submissionReference =>
      _submission?['client_request_id'] as String?;
  String? _batchId, _paymentId, _customerPaymentId, _bookingStatus;
  String? get bookingStatus => _bookingStatus;
  bool _cashAllowed = false;
  bool get canCollect =>
      _batchId != null &&
      _cashAllowed &&
      (_bookingStatus == 'pending_review' || _bookingStatus == 'approved') &&
      _paymentId == null &&
      _status == 'pending';
  String? get batchId => _batchId;
  String? get paymentId => _paymentId;
  String? get customerPaymentId => _customerPaymentId;
  String? _status;
  String? get status => _status;

  _Json _stop(LatLng point, String address, {CheckoutStop? stop, Place? origin}) {
    final selected = stop?.address ?? origin?.name ?? pickup;
    // Honor the user's named result even if a different neighborhood is closer.
    // A map edit invalidates the previous directory selection.
    final candidate = stop == null ? origin : stop.selectedPlace;
    final place = candidate?.point == point ? candidate : null;
    final named = place?.cityId != null && place?.areaId != null;
    final location = named ? null : Place.shipmentLocation(
        point, selected.isEmpty ? address : selected);
    final city = place?.cityName ?? stop?.city ?? location?.city;
    final area = place?.areaName ?? stop?.area ?? location?.area;
    return {
      'address': address.trim(),
      'latitude': point.latitude,
      'longitude': point.longitude,
      if (city != null) 'city': city,
      if (area != null) 'area': area,
      if (named) ...{'city_id': place!.cityId, 'area_id': place.areaId},
      'map_pin': named
          ? place!.explicitPin
          : location!.mapPin || (stop?.explicitPin ?? false),
    };
  }

  void edit() {
    if (!submitted) _price = null;
  }

  /// Ledger amounts must be exact multiples of 10 baisa. Never round COD.
  static String? normalizeGoods(String input) {
    final text = CheckoutInput.decimal(input.trim());
    if (!RegExp(r'^\d{1,8}(?:\.\d{1,3})?$').hasMatch(text)) return null;
    final parts = text.split('.');
    final whole = int.parse(parts.first);
    final fraction = parts.length == 1 ? '000' : parts.last.padRight(3, '0');
    if (!fraction.endsWith('0') || (whole == 0 && fraction == '000')) {
      return null;
    }
    return '$whole.$fraction';
  }

  Future<void> quote(String origin, String destination,
          {bool donate = false, String? codAmount}) =>
      quoteStops(origin, [(address: destination, codAmount: codAmount)],
          donate: donate);

  Future<void> quoteStops(String origin, List<DeliveryOptions> options,
      {bool donate = false, bool? preferredCredit, List<String>? pickupAddresses}) async {
    if (submitted ||
        count < 1 ||
        count > (merchantImport ? 200 : 100) ||
        origin.trim().isEmpty ||
        (pickupAddresses != null && pickupAddresses.length != stops.length) ||
        options.length != stops.length) {
      throw const FormatException('Invalid route');
    }
    _price = null;
    final donation = donate ? donationOmr : null;
    if (donate && donation == null) {
      throw const FormatException('Unavailable donation');
    }
    final first = pickupAt(0);
    _origin = _stop(first.point, origin, origin: first);
    _orders = [];
    final uniquePickups = [_origin];
    final goods = <String?>[];
    for (final (i, stop) in stops.indexed) {
      final rate = stop.rate;
      final option = options[i];
      final source = pickupAt(i);
      final pickupText = pickupAddresses?[i] ?? (pickups == null ? origin : source.name);
      if (pickupText.trim().isEmpty || stop.count < 1 ||
          stop.count > 100 ||
          (source.point == stop.to && !merchantImport &&
              stop.customerConsentId == null &&
              !distinctNamedAreas(source, stop.selectedPlace)) ||
          (stop.customerConsentId != null && stop.count != 1) ||
          !rate.canCheckout(pickup: stop.branch != null) ||
          option.address.trim().isEmpty) {
        throw const FormatException('Invalid stop');
      }
      final amount =
          option.codAmount == null ? null : normalizeGoods(option.codAmount!);
      if (option.codAmount != null && (!rate.codEnabled || amount == null)) {
        throw const FormatException('Unavailable checkout option');
      }
      goods.add(amount);
      final pickupData = i == 0 || pickups == null
          ? _origin
          : _stop(source.point, pickupText, origin: source);
      final separatePickup = !mapEquals(pickupData, _origin);
      if (separatePickup &&
          !uniquePickups.any((previous) => mapEquals(pickupData, previous))) {
        uniquePickups.add(pickupData);
      }
      final destination = _stop(stop.to, option.address, stop: stop);
      for (var j = 0; j < stop.count; j++) {
        _orders.add({
          'client_order_id': 'parcel-${_orders.length}',
          if (stop.customerConsentId case final consent?)
            'customer_consent_id': consent,
          if (separatePickup) 'origin': pickupData,
          'destination': destination,
          'delivery_method':
              stop.branch == null ? 'home_delivery' : 'branch_pickup',
          'branch_id': rate.branchId,
          if (stop.branch != null && stop.branchConfirmed)
            'branch_confirmed': true,
          'carrier_id': rate.carrierId,
          'service': rate.service,
          'cod': amount != null,
          'cod_amount_omr': amount,
        });
      }
    }
    _pickupCount = uniquePickups.length;
    final started = DateTime.now();
    final response = await _client.postJson(
      ApiEndpoints.checkoutQuotes,
      data: {'origin': _origin, 'orders': _orders, 'donation': donate},
    );
    _credit =
        response['credit_omr'] == null ? null : _amount(response['credit_omr']);
    _price = CheckoutPrice._parse(response, stops, started, donation, goods);
    // Restore the draft's choice before applying the first-quote default.
    _useCredit ??= preferredCredit ?? creditCoversTotal;
  }

  Future<void> bookStops(List<DeliveryContact> contacts,
      {String? pickupPhone, String? pickupName}) async {
    final offer = _price;
    if (offer == null || !offer.amountSupported || _batchId != null) return;
    if (!submitted && !DateTime.now().isBefore(offer.expiresAt)) {
      edit();
      throw const AppException(message: 'Expired quote', statusCode: 409);
    }
    if (contacts.length != stops.length) {
      throw const FormatException('Missing contact');
    }
    final recipients = [
      for (final (i, stop) in stops.indexed)
        ...List.filled(stop.count, contacts[i])
    ];
    // The server issues a unique UUID for each quote. Use that same ID on
    // retries and freeze the body until the server acknowledges the request.
    if (!submitted && useCredit && !creditCoversTotal) {
      throw const AppException(message: 'Credit unavailable', statusCode: 409);
    }
    final reference = 'booking-${offer.id}';
    // An Excel order can specify a separate pickup contact. Otherwise the
    // server uses the signed-in account, including accounts without a phone.
    final senderName = pickupName?.trim() ?? '';
    final senderPhone = pickupPhone ?? '';
    final body = _submission ??
        <String, dynamic>{
          'client_request_id': reference,
          if (senderName.isNotEmpty &&
              senderName.runes.length <= 64 &&
              CheckoutInput.validPhone(senderPhone))
            'sender': {
              'name': senderName,
              'phone': CheckoutInput.phone(senderPhone),
            },
          'quote_id': offer.id,
          'payment_method': useCredit ? 'credit' : 'cash',
          'origin': _origin,
          'donation': offer.donation != null,
          'orders': [
            for (final (i, order) in _orders.indexed)
              {
                ...order,
                'recipient': {
                  'name': recipients[i].name.trim(),
                  'phone': CheckoutInput.phone(recipients[i].phone),
                },
                'contents': recipients[i].contents.trim(),
              },
          ],
        };
    // Persist before dispatch. A write failure cannot leave a sent request
    // without its retry key. Never replace an unresolved older booking.
    await recovery?.reserve(reference);
    _submission = body;
    try {
      final result = await _client.postJson(
        ApiEndpoints.shipments,
        data: _submission,
      );
      // A retry can arrive after the operator has already reviewed the request.
      final stage = result['status'];
      final paymentStatus = result['payment_status'] ?? 'pending';
      if (!_bookingStages.contains(stage) ||
          paymentStatus is! String ||
          result['total_omr'] != offer.total) {
        throw const FormatException('Unrecognized booking receipt');
      }
      final id = _id(result['batch_id']);
      final payment = _paymentReferences(result);
      _customerPaymentId = payment.row;
      _paymentId = payment.cash;
      _batchId = id;
      _bookingStatus = stage as String;
      _status = paymentStatus;
      _cashAllowed = result['can_request_cash'] == true ||
          (result['can_request_cash'] == null && stage == 'pending_review');
      await _resolved(reference);
    } on AppException catch (e) {
      if (const {403, 409, 422}.contains(e.statusCode) ||
          (e.statusCode == 503 && e.code == 'booking_disabled')) {
        _submission = null;
        edit();
        await _resolved(reference);
      }
      rethrow;
    }
  }

  Future<void> _resolved(String reference) async {
    try {
      await recovery?.clear(reference);
    } on Exception {
      // The server result is definitive. A stale local marker will be
      // reconciled on the next checkout, never by resending this order.
    }
  }

  Future<void> requestCollection() async {
    if (!canCollect) return;
    _paymentId = await createCashReference(_client, _batchId!,
        customerPaymentId: _customerPaymentId);
    _status = 'awaiting_collection';
  }

  Future<void> refreshStatus() async {
    final id = _paymentId;
    if (id == null) return;
    final result = await _client.getJson(ApiEndpoints.paymentStatus(id));
    final value = result['status'];
    final payment = _paymentReferences(result);
    if ((payment.cash != null && payment.cash != id) ||
        (payment.row != null &&
            _customerPaymentId != null &&
            payment.row != _customerPaymentId) ||
        result['batch_id'] != _batchId ||
        result['currency'] != 'OMR' ||
        result['amount_omr'] != _price?.total ||
        value is! String ||
        value.trim().isEmpty) {
      throw const FormatException('Unrecognized payment status');
    }
    // Older servers return only payment status. Never infer an approval from it.
    final stage = result['booking_status'];
    if (_bookingStages.contains(stage)) {
      _bookingStatus = stage as String;
    } else if (value == 'void' && _bookingStatus == 'pending_review') {
      _bookingStatus = null;
    }
    _customerPaymentId ??= payment.row;
    _status = value;
  }
}

/// Both entry points reuse the same retry key, including after a restart.
Future<String> createCashReference(ApiClient client, String batch,
    {String? customerPaymentId}) async {
  final result = await client.postJson(
    ApiEndpoints.payments,
    data: {
      'client_request_id': 'cash-$batch',
      'batch_id': batch,
      'method': 'cash',
    },
  );
  if (result['status'] != 'awaiting_collection' ||
      (result['batch_id'] != null && result['batch_id'] != batch)) {
    throw const FormatException('Unrecognized cash reference');
  }
  final payment = _paymentReferences(result);
  if (customerPaymentId != null &&
      payment.row != null &&
      customerPaymentId != payment.row) {
    throw const FormatException('Collection is for a different payment');
  }
  return payment.cash ??
      (throw const FormatException('Missing cash reference'));
}

typedef BookingParcel = ({String recipient, String destination});

/// Older API versions send no parcel summary. Reject a partial summary rather
/// than understating how many parcels a cancellation will affect.
List<BookingParcel> _bookingParcels(Object? value) {
  if (value is! List || value.length > 200) return const [];
  final parcels = <BookingParcel>[];
  for (final row in value) {
    if (row
        case {
          'recipient': final String name,
          'destination': final String address
        } when name.trim().isNotEmpty && address.trim().isNotEmpty) {
      parcels.add((recipient: name.trim(), destination: address.trim()));
    } else {
      return const [];
    }
  }
  return List.unmodifiable(parcels);
}

class BookingRequest {
  BookingRequest._(_Json json)
      : id = _id(json['batch_id']),
        total = _amount(json['total_omr']),
        date = json['date'] as String,
        status = json['status'] as String,
        paymentStatus = json['payment_status'] as String,
        _payment = _paymentReferences(json),
        _cashEnabled = json['can_request_cash'] == true,
        _cancelEnabled = json['can_cancel'] == true,
        parcels = _bookingParcels(json['parcels']),
        trackingNumbers = (json['tracking_numbers'] as List? ?? const [])
            .whereType<String>()
            .map((code) => code.trim())
            .where((code) => code.isNotEmpty && code.length <= 64)
            .toSet()
            .toList(growable: false);

  final String id, total, date, status, paymentStatus;
  final _PaymentReferences _payment;
  String? get paymentId => _payment.cash;
  String? get customerPaymentId => _payment.row;
  final List<String> trackingNumbers;
  final List<BookingParcel> parcels;
  final bool _cashEnabled, _cancelEnabled;

  bool get _open => status == 'pending_review' || status == 'approved';
  bool get canCollect =>
      _cashEnabled && _open && paymentId == null && paymentStatus == 'pending';
  bool get canCancel =>
      _cancelEnabled &&
      _open &&
      (paymentStatus == 'pending' ||
          paymentStatus == 'credit_paid' ||
          paymentStatus == 'awaiting_collection');

  Future<void> cancel(ApiClient client) async {
    if (!canCancel) throw StateError('Request no longer cancellable');
    final receipt = await client.postJson(ApiEndpoints.cancelBooking(id));
    if (receipt['status'] != 'cancelled' ||
        receipt['payment_status'] != 'void') {
      throw const FormatException('Unconfirmed cancellation');
    }
  }

  static Future<({List<BookingRequest> items, bool more, int unavailable})>
      load(ApiClient client, int page, {String? batchId}) async {
    final result = await client.getJson(ApiEndpoints.bookingRequests,
        queryParameters: {
          'page': page,
          if (batchId != null) 'batch_id': batchId
        });
    return (
      items: (result['items'] as List)
          .map((e) => BookingRequest._(e as _Json))
          .toList(),
      unavailable: result['unavailable'] as int? ?? 0,
      more: result['has_more'] as bool
    );
  }
}
