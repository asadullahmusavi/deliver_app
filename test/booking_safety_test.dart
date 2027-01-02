import 'package:delivery_portal/core/error/app_exception.dart';
import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/features/branches/data/branches_repository_impl.dart';
import 'package:delivery_portal/features/branches/domain/branch.dart';
import 'package:delivery_portal/features/new_shipment/data/booking_recovery.dart';
import 'package:delivery_portal/features/new_shipment/data/cash_checkout.dart';
import 'package:delivery_portal/features/new_shipment/domain/carrier_quote.dart';
import 'package:delivery_portal/features/new_shipment/domain/oman_place.dart';
import 'package:delivery_portal/features/new_shipment/presentation/cash_checkout_screen.dart';
import 'package:delivery_portal/features/new_shipment/presentation/new_shipment_controller.dart';
import 'package:delivery_portal/shared/widgets/oman_route_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';

const _quote = '88888888-4444-4444-8888-aaaaaaaaaaaa';
const _batch = '88888888-4444-4444-8888-bbbbbbbbbbbb';
const _reference = 'booking-$_quote';
const _from = LatLng(23.584, 58.408);
const _to = LatLng(22.933, 57.533);
const _contacts = [(name: 'Omar', phone: '91234567', contents: 'Cards')];

class _Api extends Fake implements ApiClient {
  int user = 31;
  String? phone;
  bool? hasPickupPhone;
  AppException? failure;
  bool canCollect = true;
  bool hasReference = false;
  bool voided = false;
  int eta = 8;
  String service = 'standard';
  int submitted = 0;
  Map<String, dynamic> last = {};
  Map<String, dynamic> recovered = {'found': true, 'batch_id': _batch};

  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    if (path == ApiEndpoints.me) {
      return {
        'id': user,
        'name': 'Customer',
        'phone': phone,
        'has_pickup_phone': hasPickupPhone
      };
    }
    expect(path, '${ApiEndpoints.bookingRequests}/recover');
    expect(queryParameters, {'client_request_id': _reference});
    return recovered;
  }

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    last = data! as Map<String, dynamic>;
    if (path == ApiEndpoints.quotes) return {'quotes': []};
    if (path == ApiEndpoints.checkoutQuotes) {
      return {
        'quote_id': _quote,
        'currency': 'OMR',
        'expires_in': 600,
        'total_omr': '2.500',
        'pickup_fee_omr': '0.500',
        'donation_omr': '0.000',
        'amount_supported': true,
        'lines': [
          {
            'client_order_id': 'parcel-0',
            'shipping_omr': '2.000',
            'eta_hours': eta,
            'service': service,
          },
        ],
      };
    }
    expect(path, ApiEndpoints.shipments);
    submitted++;
    if (failure case final error?) throw error;
    return {
      'batch_id': _batch,
      'status': 'approved',
      'total_omr': '2.500',
      'payment_status': voided ? 'void' : 'pending',
      'can_request_cash': canCollect,
      if (hasReference) 'payment_id': _quote,
    };
  }
}

CashCheckout _model(_Api api, [BookingRecovery? recovery]) =>
    CashCheckout.forStops(api,
        from: _from,
        pickup: 'Muscat',
        recovery: recovery,
        stops: [
          CheckoutStop(
            rate: CarrierQuote.fromJson({
              'carrier': 'Courier',
              'carrier_id': 4,
              'branch_id': 17,
              'price_omr': '2.500',
              'pickup_fee_omr': '0.500',
              'eta_hours': 8,
              'service': 'standard',
            }),
            to: _to,
            branch: 'Depot · Nizwa · #17',
            branchConfirmed: true,
            address: 'Nizwa',
            count: 1,
          ),
        ]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('Map pins preserve coordinates and share address data between quote and booking',
      () async {
    final api = _Api();
    final model = CashCheckout.forStops(api,
        from: _from,
        pickup: 'Muscat',
        stops: [
          CheckoutStop(
            rate: _model(api).stops.first.rate,
            to: const LatLng(23.58630123, 58.42974123),
            branch: 'Depot · Nizwa · #17',
            branchConfirmed: true,
            address: '23.58630, 58.42974',
            count: 1,
          ),
        ]);
    await model.quote('Muscat', '23.58630, 58.42974, Gate 10');
    final destination = api.last['orders'][0]['destination'];
    expect(destination, {
      'address': '23.58630, 58.42974, Gate 10',
      'latitude': 23.58630123,
      'longitude': 58.42974123,
      'city': 'Bawshar',
      'area': 'Al Khuwair',
      'map_pin': true,
    });
    await model.bookStops(_contacts);
    expect(api.last['orders'][0]['destination'], destination);
    expect(api.last.containsKey('sender'), isFalse);
  });

  test('Named pickup and street keep directory IDs and area through booking',
      () async {
    final api = _Api();
    const pickup = Place('الخوض', _from,
        cityId: 5, areaId: 28, cityName: 'Seeb', areaName: 'Al Khoudh');
    const street = Place('شارع البركات', LatLng(23.62951, 58.210605),
        cityId: 5, areaId: 30001, cityName: 'Seeb', areaName: 'Al Khoudh');
    final model = CashCheckout.forStops(api,
        from: pickup.point,
        pickup: pickup.name,
        pickupPlace: pickup,
        stops: [
          CheckoutStop(
            rate: _model(api).stops.first.rate,
            to: street.point,
            selectedPlace: street,
            branch: 'Depot · Nizwa · #17',
            branchConfirmed: true,
            address: street.name,
            count: 1,
          ),
        ]);
    await model.quote(pickup.name, 'شارع البركات، بوابة ١');
    expect(api.last['origin']['area_id'], 28);
    final destination = api.last['orders'][0]['destination'];
    expect(destination, {
      'address': 'شارع البركات، بوابة ١',
      'latitude': street.point.latitude,
      'longitude': street.point.longitude,
      'city': 'Seeb',
      'area': 'Al Khoudh',
      'city_id': 5,
      'area_id': 30001,
      'map_pin': false,
    });
    await model.bookStops(_contacts);
    expect(api.last['orders'][0]['destination'], destination);
  });

  test('Arabic directory selection uses consistent city and neighborhood names', () {
    expect(Place.shipmentLocation(const LatLng(23.613, 58.484), 'القرم، بوشر'),
        (city: 'Bawshar', area: 'Al Qurum', mapPin: false));
    expect(Place.shipmentLocation(const LatLng(23.60136, 58.43111), 'الخوير الشمالية'),
        (city: 'Bawshar', area: 'Al Khuwair North', mapPin: false));
    expect(Place.shipmentLocation(const LatLng(23.613, 58.484), '23.613, 58.484').mapPin, isTrue);
  });

  test('Incomplete pickup details use the account without inventing a phone',
      () async {
    for (final phone in [null, '+96891234567']) {
      final api = _Api()
        ..phone = phone
        ..hasPickupPhone = phone != null;
      final model = _model(api, await BookingRecovery.open(api));
      await model.quote('Muscat', 'Nizwa');
      await model.bookStops(_contacts,
          pickupName: 'Shop', pickupPhone: phone == null ? '' : '1234');
      expect(api.last.containsKey('sender'), isFalse);
      expect(api.last['orders'][0]['recipient']['phone'], '+96891234567');
    }
  });

  test('A complete pickup contact from the import overrides the account',
      () async {
    final api = _Api()
      ..phone = '+96891111111'
      ..hasPickupPhone = true;
    final model = _model(api, await BookingRecovery.open(api));
    await model.quote('Muscat', 'Nizwa');
    await model.bookStops(_contacts,
        pickupName: ' Shop ', pickupPhone: '92345678');
    expect(api.last['sender'], {'name': 'Shop', 'phone': '+96892345678'});
  });

  test('A lost response survives reopening and is scoped to the owner',
      () async {
    final api = _Api()
      ..failure = const AppException(message: 'Lost reply', statusCode: 503);
    final record = await BookingRecovery.open(api);
    final model = _model(api, record);
    await model.quote('Muscat, gate 2', 'Nizwa');
    expect(api.last['orders'][0]['branch_confirmed'], isTrue);
    await expectLater(model.bookStops(_contacts), throwsA(isA<AppException>()));
    expect(model.submitted, isTrue);
    expect(api.last.containsKey('sender'), isFalse);
    final data = await const FlutterSecureStorage().readAll();
    expect(data.values.single, _reference);
    api.user = 32;
    expect(await (await BookingRecovery.open(api)).pending(), isNull);
    api.user = 31;
    final reopened = await BookingRecovery.open(api);
    expect(await reopened.pending(), _reference);
    await expectLater(
        reopened.reserve('new-booking'), throwsA(isA<AppException>()));
    api.recovered = {};
    await expectLater(reopened.receipt(_reference), throwsFormatException);
    expect(await reopened.pending(), _reference);
    api.recovered = {'found': true, 'batch_id': _batch};
    expect(await reopened.receipt(_reference), _batch);
    await reopened.clear(_reference);
    expect(await reopened.pending(), isNull);
    expect(api.submitted, 1);
  });

  test('Only an explicit booking pause releases a 503 for editing', () async {
    final api = _Api()
      ..phone = '+96891234567'
      ..failure = const AppException(
          message: 'Paused', statusCode: 503, code: 'booking_disabled');
    final record = await BookingRecovery.open(api);
    final model = _model(api, record);
    await model.quote('Muscat', 'Nizwa');
    await expectLater(model.bookStops(_contacts), throwsA(isA<AppException>()));
    expect(api.submitted, 1);
    expect(model.submitted, isFalse);
    expect(model.price, isNull);
    expect(await record.pending(), isNull);
  });

  test('Approved cash reference requires eligibility and pending payment',
      () async {
    for (final api in [
      _Api(),
      _Api()..hasReference = true,
      _Api()..voided = true,
      _Api()..canCollect = false,
    ]) {
      final model = _model(api);
      await model.quote('Muscat', 'Nizwa');
      await model.bookStops(_contacts);
      expect(
          model.canCollect, api.canCollect && !api.hasReference && !api.voided);
    }
  });

  testWidgets('Review submits directly when the account has no pickup phone',
      (tester) async {
    final api = _Api()..hasPickupPhone = false;
    final model = _model(api, await BookingRecovery.open(api));
    await model.quote('Muscat', 'Nizwa');
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('en')));
    await tester.pumpWidget(MaterialApp(home: CashCheckoutScreen(loc, model)));
    await tester.pumpAndSettle();
    final pickup = find.byKey(const ValueKey('pickup_contact_phone'));
    expect(pickup, findsNothing);
    await tester.enterText(
        find.byKey(const ValueKey('detail_recipient')), 'Omar');
    await tester.enterText(
        find.byKey(const ValueKey('checkout_recipient_phone')), '91234567');
    await tester.enterText(
        find.byKey(const ValueKey('detail_contents')), 'Cards');
    await tester.tap(find.text(loc.tr('checkout_submit')));
    await tester.pumpAndSettle();
    expect(pickup, findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
    expect(api.last.containsKey('sender'), isFalse);
    expect(api.last['orders'][0]['recipient']['phone'], '+96891234567');
    expect(api.submitted, 1);
  });

  testWidgets('A slower offer at the same price needs explicit acceptance',
      (tester) async {
    final api = _Api()..eta = 48;
    final model = _model(api);
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('en')));
    await tester.pumpWidget(MaterialApp(home: CashCheckoutScreen(loc, model)));
    await tester.pumpAndSettle();
    expect(model.price!.stops.single.hours, 48);
    expect(find.text('48 ${loc.tr('hours')}'), findsOneWidget);
    FilledButton submit() => tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, loc.tr('checkout_submit')));
    expect(submit().onPressed, isNull);
    final consent = find.text(loc.tr('accept_revised_terms'));
    await tester.ensureVisible(consent);
    await tester.pumpAndSettle();
    await tester.tap(consent);
    await tester.pumpAndSettle();
    expect(submit().onPressed, isNotNull);
    expect(api.submitted, 0);
  });

  test('A different service cannot silently replace the selected one',
      () async {
    final model = _model(_Api()..service = 'vip');
    await expectLater(model.quote('Muscat', 'Nizwa'), throwsFormatException);
    expect(model.price, isNull);
  });

  test('COD and per-parcel rates require exact 10-baisa increments', () {
    expect(CashCheckout.normalizeGoods('1.230'), '1.230');
    expect(CashCheckout.normalizeGoods('1.235'), isNull);
    final quote = CarrierQuote.fromJson({
      'carrier': 'Courier',
      'price_omr': '2.970',
      'pickup_fee_omr': '0.500',
      'eta_hours': 8,
    });
    expect(quote.supportsPrecision(2), isFalse);
    expect(quote.supportsPrecision(1), isTrue);
  });

  test('Same-named sites remain distinct and share carrier memberships',
      () async {
    final sites = [
      for (final id in [16, 17])
        parseBranch({
          'id': id,
          'name': 'Depot',
          'company': 'A · B',
          'carrier_ids': [4, 8],
          'city': 'Sohar',
        }),
    ];
    expect(sites.map((site) => site.choiceKey).toSet(), hasLength(2));
    expect(sites.map((site) => site.choiceLabel).toSet(), hasLength(2));
    for (final carrier in ['A', 'B']) {
      final filters = BranchFilter()
        ..company = carrier
        ..query = 'صُحار';
      expect(filters.matches(sites, (v) => v), sites);
    }
    final api = _Api();
    final model = NewShipmentController(api, from: _from, to: _to);
    addTearDown(model.dispose);
    model.change(
        count: 2,
        pickup: sites.last.choiceLabel,
        pickupId: sites.last.numericId);
    await model.compare();
    expect(api.last['branch_id'], 17);
    expect(api.last.containsKey('branch'), isFalse);
    expect(api.last['orders'], 2);
  });

  test('Directions select the destination and never a viewport or origin', () {
    for (final link in [
      'https://example.org/?origin=23.584,58.408&destination=22.933%2C57.533',
      'https://example.org/?destination=22.933,57.533&origin=23.584,58.408',
      'https://example.org/maps/dir/23.584,58.408/22.933,57.533/@24,58,8z',
      'https://example.org/maps/place/@23.584,58.408/data=!3d22.933!4d57.533',
    ]) {
      expect(Place.parse(link)?.point, _to, reason: link);
    }
    const multiple = '23.584,58.408 ; 22.933,57.533';
    expect(Place.parse(multiple), isNull);
    expect(Place.coordinates(multiple), hasLength(2));
    expect(Place.parse('25.2048,55.2708'), isNull);
    expect(Place.outsideRegion('25.2048,55.2708'), isTrue);
    for (final area in Place.search('', arabic: false)) {
      expect(Place.inRegion(area.point), isTrue, reason: area.name);
    }
  });

  test('Route previews are local until enabled and offline estimates survive',
      () async {
    const from = LatLng(23.58412, 58.40837);
    final calls = <Uri>[];
    final client = MockClient((request) async {
      calls.add(request.url);
      return http.Response('', 503);
    });
    final route = await OsrmRouteClient.fetchRoute(from, _to, client: client);
    expect(route.isEstimated, isTrue);
    expect(calls, isEmpty);
    final fallback = await OsrmRouteClient.fetchRoute(from, _to,
        client: client, allowNetwork: true);
    expect(calls.single.toString(), isNot(contains('23.58412')));
    expect(fallback.points, [from, _to]);
    expect(fallback.isEstimated, isTrue);
  });
}
