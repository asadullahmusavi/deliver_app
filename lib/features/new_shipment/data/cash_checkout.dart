import 'package:latlong2/latlong.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/carrier_quote.dart';

typedef _Json = Map<String, dynamic>;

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

class CheckoutPrice {
  const CheckoutPrice._(
    this.id,
    this.total,
    this.pickupFee,
    this.perParcel,
    this.donation,
    this.goodsPerParcel,
    this.expiresAt,
    this.bookingEnabled,
  );

  final String id, total, pickupFee, perParcel;
  final String? donation, goodsPerParcel;
  final DateTime expiresAt;
  final bool bookingEnabled;

  factory CheckoutPrice._parse(_Json json, int count, DateTime started,
      String? donation, String? goodsPerParcel) {
    final ttl = json['expires_in'];
    final lines = json['lines'];
    if (json['currency'] != 'OMR' ||
        ttl is! int ||
        ttl <= 0 ||
        lines is! List<dynamic> ||
        lines.length != count ||
        json['donation_omr'] != (donation ?? '0.000')) {
      throw const FormatException('Invalid checkout quote');
    }
    final total = _amount(json['total_omr']);
    final pickup = _amount(json['pickup_fee_omr']);
    int baisa(String value) => int.parse(value.replaceAll('.', ''));
    // Only the one-time donation contributes to shipping. Goods are
    // collected separately from the recipient for each parcel.
    var sum = baisa(pickup) + (donation == null ? 0 : baisa(_amount(donation)));
    String? unit;
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (line is! _Json || line['client_order_id'] != 'parcel-$i') {
        throw const FormatException('Mismatched parcel');
      }
      unit ??= _amount(line['shipping_omr']);
      if (line['shipping_omr'] != unit) {
        throw const FormatException('Mismatched rates');
      }
      sum += baisa(unit);
    }
    if (unit == null || sum != baisa(total)) {
      throw const FormatException('Mismatched checkout total');
    }
    return CheckoutPrice._(
      _id(json['quote_id']),
      total,
      pickup,
      unit,
      donation,
      goodsPerParcel,
      started.add(Duration(seconds: ttl)),
      json['booking_enabled'] == true,
    );
  }
}

/// One quote covers parcels going together to one recipient. The caller owns
/// this session for the duration of review, including any network retries.
class CashCheckout {
  CashCheckout(
    this._client, {
    required this.rate,
    required this.from,
    required this.to,
    required this.branch,
    required this.count,
  });

  final ApiClient _client;
  final CarrierQuote rate;
  final LatLng from, to;
  final String? branch;
  final int count;

  CheckoutPrice? _price;
  CheckoutPrice? get price => _price;
  late _Json _origin;
  late List<_Json> _orders;
  _Json? _submission;
  bool get submitted => _submission != null;
  String? _batchId, _paymentId;
  String? get batchId => _batchId;
  String? get paymentId => _paymentId;
  String? _status;
  String? get status => _status;

  _Json _stop(LatLng point, String address) => {
        'address': address.trim(),
        'latitude': point.latitude,
        'longitude': point.longitude,
      };

  void edit() {
    if (!submitted) _price = null;
  }

  /// Match the backend's 8+3 precision and never round a collection amount.
  static String? normalizeGoods(String input) {
    final text = input.trim();
    if (!RegExp(r'^\d{1,8}(?:\.\d{1,3})?$').hasMatch(text)) return null;
    final parts = text.split('.');
    final whole = int.parse(parts.first);
    final fraction = parts.length == 1 ? '000' : parts.last.padRight(3, '0');
    if (whole == 0 && fraction == '000') return null;
    return '$whole.$fraction';
  }

  Future<void> quote(String origin, String destination,
      {bool donate = false, String? codAmount}) async {
    final donation = donate ? rate.donationOmr : null;
    final goods = codAmount == null ? null : normalizeGoods(codAmount);
    if ((donate && donation == null) ||
        (codAmount != null && (!rate.codEnabled || goods == null))) {
      throw const FormatException('Unavailable checkout option');
    }
    if (submitted ||
        !rate.canCheckout(pickup: branch != null) ||
        count < 1 ||
        count > 100 ||
        from == to ||
        origin.trim().isEmpty ||
        destination.trim().isEmpty) {
      throw const FormatException('Invalid route');
    }
    _price = null;
    _origin = _stop(from, origin);
    _orders = List.generate(
      count,
      (i) => <String, dynamic>{
        'client_order_id': 'parcel-$i',
        'destination': _stop(to, destination),
        'delivery_method': branch == null ? 'home_delivery' : 'branch_pickup',
        'branch_id': rate.branchId,
        'carrier_id': rate.carrierId,
        'service': rate.service,
        'cod': goods != null,
        'cod_amount_omr': goods,
      },
    );
    final started = DateTime.now();
    final response = await _client.postJson(
      ApiEndpoints.checkoutQuotes,
      data: {'origin': _origin, 'orders': _orders, 'donation': donate},
    );
    _price = CheckoutPrice._parse(response, count, started, donation, goods);
  }

  Future<void> book({
    required String sender,
    required String senderPhone,
    required String recipient,
    required String recipientPhone,
    required String contents,
  }) async {
    final offer = _price;
    if (offer == null || !offer.bookingEnabled || _batchId != null) return;
    if (!submitted && !DateTime.now().isBefore(offer.expiresAt)) {
      edit();
      throw const AppException(message: 'Expired quote', statusCode: 409);
    }
    // The server issues a unique UUID for each quote. Use that same ID on
    // retries and freeze the body until the server acknowledges the request.
    _submission ??= {
      'client_request_id': 'booking-${offer.id}',
      'quote_id': offer.id,
      'payment_method': 'cash',
      'origin': _origin,
      'donation': offer.donation != null,
      'sender': {'name': sender.trim(), 'phone': '+968$senderPhone'},
      'orders': [
        for (final order in _orders)
          {
            ...order,
            'recipient': {
              'name': recipient.trim(),
              'phone': '+968$recipientPhone',
            },
            'contents': contents.trim(),
          },
      ],
    };
    try {
      final result = await _client.postJson(
        ApiEndpoints.shipments,
        data: _submission,
      );
      if (result['status'] != 'pending_review' ||
          result['total_omr'] != offer.total) {
        throw const FormatException('Unrecognized booking receipt');
      }
      _batchId = _id(result['batch_id']);
    } on AppException catch (e) {
      if (const {403, 409, 422}.contains(e.statusCode)) {
        _submission = null;
        edit();
      }
      rethrow;
    }
  }

  Future<void> requestCollection() async {
    if (_batchId == null || _paymentId != null) return;
    _paymentId = await createCashReference(_client, _batchId!);
    _status = 'awaiting_collection';
  }

  Future<void> refreshStatus() async {
    final id = _paymentId;
    if (id == null) return;
    final result = await _client.getJson(ApiEndpoints.paymentStatus(id));
    final value = result['status'];
    if (result['batch_id'] != _batchId ||
        result['currency'] != 'OMR' ||
        result['amount_omr'] != _price?.total ||
        value is! String ||
        value.trim().isEmpty) {
      throw const FormatException('Unrecognized payment status');
    }
    _status = value;
  }
}

/// Both entry points reuse the same retry key, including after a restart.
Future<String> createCashReference(ApiClient client, String batch) async {
  final result = await client.postJson(
    ApiEndpoints.payments,
    data: {
      'client_request_id': 'cash-$batch',
      'batch_id': batch,
      'method': 'cash',
    },
  );
  if (result['status'] != 'awaiting_collection') {
    throw const FormatException('Unrecognized cash reference');
  }
  return _id(result['payment_id']);
}

class BookingRequest {
  BookingRequest._(_Json json)
      : id = _id(json['batch_id']),
        total = _amount(json['total_omr']),
        date = json['date'] as String,
        status = json['status'] as String,
        paymentStatus = json['payment_status'] as String,
        paymentId = json['payment_id'] == null ? null : _id(json['payment_id']),
        enabled = json['can_request_cash'] == true;

  final String id, total, date, status, paymentStatus;
  final String? paymentId;
  final bool enabled;
  bool get canCollect =>
      enabled &&
      status == 'pending_review' &&
      paymentId == null &&
      paymentStatus == 'pending';

  static Future<({List<BookingRequest> items, bool more})> load(
      ApiClient client, int page) async {
    final result = await client
        .getJson(ApiEndpoints.bookingRequests, queryParameters: {'page': page});
    return (
      items: (result['items'] as List)
          .map((e) => BookingRequest._(e as _Json))
          .toList(),
      more: result['has_more'] as bool
    );
  }
}
