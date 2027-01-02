import 'dart:async';

import 'package:delivery_portal/core/error/app_exception.dart';
import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/features/new_shipment/data/booking_recovery.dart';
import 'package:delivery_portal/features/new_shipment/data/cash_checkout.dart';
import 'package:delivery_portal/features/new_shipment/domain/carrier_quote.dart';
import 'package:delivery_portal/features/new_shipment/domain/checkout_draft.dart';
import 'package:delivery_portal/features/new_shipment/domain/order_draft.dart';
import 'package:delivery_portal/features/new_shipment/presentation/cash_checkout_screen.dart';
import 'package:delivery_portal/features/new_shipment/presentation/order_review.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

const _quote = '88888888-4444-4444-8888-aaaaaaaaaaaa';
const _batch = '88888888-4444-4444-8888-bbbbbbbbbbbb';
const _payment = '88888888-4444-4444-8888-cccccccccccc';

class _Client extends Fake implements ApiClient {
  final calls = <String>[];
  final bodies = <Map<String, dynamic>>[];
  String? fail;
  int? failureCode;
  Completer<void>? quoteGate;
  String bookingStatus = 'pending_review';
  String paymentStatus = 'pending';
  int? customerPaymentId;
  Map<String, bool> quoteFlags = const {};
  String? credit;
  String total = '3.500';
  String donation = '0.000';
  List<String> shipping = ['1.500', '1.500'];

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    calls.add(path);
    bodies.add(data! as Map<String, dynamic>);
    if (path == ApiEndpoints.checkoutQuotes && quoteGate != null) {
      await quoteGate!.future;
    }
    if (fail == path) {
      throw AppException(message: 'Failed', statusCode: failureCode);
    }
    return switch (path) {
      ApiEndpoints.checkoutQuotes => {
          ...quoteFlags,
          'credit_omr': credit,
          'quote_id': _quote,
          'currency': 'OMR',
          'expires_in': 600,
          'total_omr': total,
          'pickup_fee_omr': '0.500',
          'donation_omr': donation,
          'lines': [
            for (final (i, amount) in shipping.indexed)
              {'client_order_id': 'parcel-$i', 'shipping_omr': amount},
          ],
        },
      ApiEndpoints.shipments => {
          'batch_id': _batch,
          'customer_payment_id': customerPaymentId,
          'payment_id': null,
          'total_omr': total,
          'status': bookingStatus,
          'payment_status': paymentStatus,
        },
      ApiEndpoints.payments => {
          'customer_payment_id': customerPaymentId,
          'payment_id': customerPaymentId?.toString() ?? _payment,
          'status': 'awaiting_collection',
        },
      _ => throw StateError(path),
    };
  }

  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    if (path == ApiEndpoints.me) {
      return {'id': 7, 'name': 'Sender', 'phone': '+96891234567'};
    }
    calls.add(path);
    expect(path,
        ApiEndpoints.paymentStatus(customerPaymentId?.toString() ?? _payment));
    return {
      'currency': 'OMR',
      'customer_payment_id': customerPaymentId,
      'batch_id': _batch,
      'amount_omr': total,
      'booking_status': bookingStatus,
      'status':
          paymentStatus == 'pending' ? 'awaiting_collection' : paymentStatus,
    };
  }
}

CashCheckout _checkout(_Client client, {bool extras = false}) =>
    CashCheckout(client,
        rate: CarrierQuote.fromJson({
          'carrier': 'Courier',
          'carrier_id': 14,
          'service': 'vip',
          'branch_id': 5,
          'price_omr': '3.500',
          'eta_hours': 8,
          'cod_enabled': extras,
          'donation_omr': extras ? '0.125' : null,
        }),
        from: const LatLng(23.55, 58.41),
        to: const LatLng(22.55, 59.50),
        branch: 'Depot · Sur',
        count: 2);

Future<void> _submit(CashCheckout model, [String recipient = 'Recipient']) =>
    model.bookStops([(name: recipient, phone: '90000001', contents: 'Books')]);

CashCheckout _mapped(_Client client,
    {String pickup = 'Muscat',
    String destination = 'Sur',
    bool extras = false}) {
  final route = _checkout(client, extras: extras);
  final stop = route.stops.single;
  return CashCheckout.forStops(client,
      from: route.from,
      pickup: pickup,
      stops: [
        CheckoutStop(
            rate: stop.rate,
            to: stop.to,
            count: stop.count,
            branch: stop.branch,
            address: destination),
      ]);
}

Future<AppLocaleController> _openReview(WidgetTester tester, CashCheckout model,
    {String language = 'en', List<RecipientDraft>? recipients}) async {
  final loc = AppLocaleController();
  addTearDown(loc.dispose);
  await tester.runAsync(() => loc.load(Locale(language)));
  await tester.pumpWidget(MaterialApp(
      home: Directionality(
          textDirection: loc.textDirection,
          child: CashCheckoutScreen(loc, model, recipients: recipients))));
  return loc;
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String label, String value) async {
  final field = find.byKey(ValueKey(label));
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pump();
}

Future<void> _settleQuote(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Excel review searches all 200 contacts and submits one confirmed payment',
      (tester) async {
    final api = _Client()
      ..shipping = List.filled(200, '1.500')
      ..total = '300.500'
      ..credit = '400.000';
    final rate = CarrierQuote.fromJson({
      'carrier': 'Courier', 'carrier_id': 14, 'service': 'standard',
      'price_omr': '2.000', 'pickup_fee_omr': '0.500', 'eta_hours': 24,
    });
    final model = CashCheckout.forStops(api,
        merchantImport: true,
        pickup: 'Muscat',
        from: const LatLng(23.55, 58.41),
        stops: List.generate(200, (i) => CheckoutStop(
            rate: rate, to: const LatLng(22.55, 59.50), count: 1,
            branch: null, address: 'Sur, House $i')));
    final contacts = List.generate(200, (i) => RecipientDraft()
      ..name = 'Customer $i'
      ..phone = '${90000000 + i}'
      ..contents = 'Parcel $i');
    final loc = await _openReview(tester, model, recipients: contacts);
    await tester.pumpAndSettle();
    expect(api.calls, [ApiEndpoints.checkoutQuotes]);
    // The uploaded rows have already been reviewed inline. Payment is
    // immediately visible, and the merchant can re-open all recipients.
    expect(find.text('1. Customer 0'), findsNothing);
    await tester.tap(find.byType(ExpansionTile));
    await tester.pumpAndSettle();
    expect(find.text('1. Customer 0'), findsOneWidget);
    expect(find.text('200. Customer 199'), findsNothing);
    await tester.enterText(find.byType(TextField).first, 'Customer 199');
    await tester.pumpAndSettle();
    expect(find.text('200. Customer 199'), findsOneWidget);
    // The progress indicator stays active behind the confirmation.
    await tester.tap(find.text(loc.tr('checkout_submit')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Confirm all 200 orders?'), findsOneWidget);
    expect(api.calls, [ApiEndpoints.checkoutQuotes]);
    await tester.tap(find.widgetWithText(FilledButton, loc.tr('confirm')));
    await tester.pumpAndSettle();
    expect(api.calls, [ApiEndpoints.checkoutQuotes, ApiEndpoints.shipments]);
    expect(api.bodies.last['payment_method'], 'credit');
    final rows = api.bodies.last['orders'] as List;
    expect(rows, hasLength(200));
    expect(rows.last['recipient']['phone'], '+96890000199');
    expect(rows.first['contents'], 'Parcel 0');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('customer consent binds quote and booking, with locked contact fields',
      (tester) async {
    final api = _Client()..shipping = ['1.500']..total = '2.000';
    final model = CashCheckout.forStops(api,
        pickup: 'Muscat', from: const LatLng(23.55,58.41),
        stops: const [CheckoutStop(
          rate: CarrierQuote('Courier', 2, 24, carrierId: 14, service: 'standard'),
          to: LatLng(22.55,59.50), branch: null, count: 1, address: 'Sur',
          customerConsentId: _payment)]);
    final loc = await _openReview(tester, model, recipients: [
      RecipientDraft()..name = 'Sara'..phone = '90000001'..contents = 'Books'
    ]);
    await tester.pumpAndSettle();
    for (final key in ['detail_recipient', 'checkout_recipient_phone']) {
      expect(tester.widget<TextFormField>(find.byKey(ValueKey(key))).enabled, false);
    }
    expect(api.bodies.single['orders'][0]['recipient'], isNull);
    await _tap(tester, find.text(loc.tr('checkout_submit')));
    expect(api.bodies, hasLength(2));
    for (final body in api.bodies) {
      expect(body['orders'][0]['customer_consent_id'], _payment);
    }
    expect(api.bodies.last['orders'][0]['recipient']['name'], 'Sara');
    await tester.pumpWidget(const SizedBox());
  });

  test('Funded merchant defaults to credit and cash remains explicit',
      () async {
    final client = _Client()
      ..credit = '4.000'
      ..paymentStatus = 'credit_paid';
    final model = _checkout(client);
    await model.quote('A', 'B');
    expect(model.useCredit, isTrue);
    model.edit();
    client.credit = '1.000';
    await model.quote('A', 'B');
    expect(model.creditCoversTotal, isFalse);
    await expectLater(_submit(model), throwsA(isA<AppException>()));
    model.selectCredit(false);
    client.paymentStatus = 'pending';
    await _submit(model);
    expect(client.bodies.last['payment_method'], 'cash');
    final funded = _checkout(client);
    client.credit = '3.500';
    client.paymentStatus = 'credit_paid';
    await funded.quote('A', 'B');
    await _submit(funded);
    expect(client.bodies.last['payment_method'], 'credit');
    expect(funded.canCollect, isFalse);
  });

  testWidgets('Back to edit preserves explicit cash on a fresh funded quote',
      (tester) async {
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('en')));
    final client = _Client()..credit = '50.000';
    final draft = PickupDraft();
    late CashCheckout checkout;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () {
              checkout = _mapped(client);
              Navigator.push<void>(
                  context,
                  MaterialPageRoute(
                      builder: (_) => CashCheckoutScreen(loc, checkout,
                          pickupDraft: draft)));
            },
            child: const Text('Review'),
          ),
        ),
      ),
    ));
    await _tap(tester, find.text('Review'));
    expect(checkout.useCredit, isTrue);
    await _tap(tester, find.text(loc.tr('cash')));
    await _tap(tester, find.text(loc.tr('back_edit')));
    await _tap(tester, find.text('Review'));
    expect(client.calls, List.filled(2, ApiEndpoints.checkoutQuotes));
    expect(checkout.creditCoversTotal, isTrue);
    expect(checkout.useCredit, isFalse);
    await _enter(tester, 'detail_recipient', 'Recipient');
    await _enter(tester, 'checkout_recipient_phone', '90000001');
    await _enter(tester, 'detail_contents', 'Books');
    await _tap(tester, find.text(loc.tr('checkout_submit')));
    expect(client.calls.last, ApiEndpoints.shipments);
    expect(client.bodies.last['payment_method'], 'cash');
  });

  testWidgets('COD explanation leads to signup without submitting the order',
      (tester) async {
    final client = _Client();
    final loc = await _openReview(tester, _mapped(client));
    await tester.pumpAndSettle();
    expect(find.text(loc.tr('split')), findsOneWidget);
    expect(find.text('Apple Pay'), findsOneWidget);
    await _tap(tester, find.byKey(const ValueKey('cod-toggle')));
    await _tap(tester, find.text(loc.tr('cod_apply')));
    expect(find.text(loc.tr('merchant_title')), findsWidgets);
    expect(client.calls, [ApiEndpoints.checkoutQuotes]);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('Cash collection keeps the booking payment and donation', () async {
    final client = _Client()
      ..customerPaymentId = 42
      ..donation = '0.125'
      ..total = '3.625';
    final model = _checkout(client, extras: true);
    await model.quote('Muscat', 'Sur', donate: true);
    await _submit(model);
    expect(model.customerPaymentId, '42');
    expect(model.paymentId, isNull);
    expect(model.canCollect, isTrue);
    await model.requestCollection();
    expect(model.paymentId, '42');
    expect(model.canCollect, isFalse);
    client.paymentStatus = 'paid';
    await model.refreshStatus();
    expect(model.status, 'paid');
  });

  test('Cash submission and collection retry the original requests', () async {
    final client = _Client();
    final model = _checkout(client);
    await model.quote('Muscat', 'Sur');
    final quote = client.bodies.single;
    expect(quote.containsKey('sender'), isFalse);
    expect(quote['orders'], hasLength(2));
    final order = quote['orders'][0];
    expect(order['carrier_id'], 14);
    expect(order['branch_id'], 5);
    expect(order['delivery_method'], 'branch_pickup');
    expect(order['destination']['address'], 'Sur');
    expect(order.containsKey('recipient'), isFalse);

    client.fail = ApiEndpoints.shipments;
    await expectLater(_submit(model), throwsA(isA<AppException>()));
    expect(model.batchId, isNull);
    client.fail = null;
    await _submit(model, 'Changed');
    expect(client.bodies[1], client.bodies[2]);
    expect(client.bodies.last['payment_method'], 'cash');
    expect(client.bodies.last.containsKey('sender'), isFalse);
    expect(client.bodies.last['orders'][0]['recipient']['name'], 'Recipient');
    expect(
        client.bodies.last['orders'][1]['recipient']['phone'], '+96890000001');
    expect(model.batchId, _batch);
    expect(model.paymentId, isNull);

    client.fail = ApiEndpoints.payments;
    await expectLater(model.requestCollection(), throwsA(isA<AppException>()));
    client.fail = null;
    await model.requestCollection();
    expect(client.bodies[3], client.bodies[4]);
    expect(client.bodies.last['method'], 'cash');
    expect(client.bodies.last['batch_id'], _batch);
    await model.refreshStatus();
    expect(model.status, 'awaiting_collection');
    client
      ..bookingStatus = 'cancelled'
      ..paymentStatus = 'void';
    await model.refreshStatus();
    expect(model.bookingStatus, 'cancelled');
    expect(model.status, 'void');
    expect(model.canCollect, isFalse);
    expect(
        client.calls.where((p) => p == ApiEndpoints.shipments), hasLength(2));
  });

  for (final stage in ['approved', 'cancelled', 'rejected']) {
    test('Reconcile a $stage checkout retry without a second submission',
        () async {
      final client = _Client();
      final model = _checkout(client);
      await model.quote('Muscat', 'Sur');
      client.fail = ApiEndpoints.shipments;
      await expectLater(_submit(model), throwsA(isA<AppException>()));
      client
        ..fail = null
        ..bookingStatus = stage
        ..paymentStatus = stage == 'approved' ? 'awaiting_collection' : 'void';
      await _submit(model);
      expect(model.bookingStatus, stage);
      expect(model.batchId, _batch);
      await model.requestCollection();
      expect(client.calls, isNot(contains(ApiEndpoints.payments)));
    });
  }

  test(
      'A shared pickup saves every parcel with its own destination and recipient',
      () async {
    final client = _Client()
      ..shipping = ['1.500', '1.500', '2.000']
      ..total = '5.500';
    final checkout =
        CashCheckout.forStops(client, from: const LatLng(23.55, 58.41), stops: [
      _checkout(client).stops.single,
      const CheckoutStop(
          rate: CarrierQuote('Courier B', 2.5, 6,
              carrierId: 12, service: 'standard', codEnabled: true),
          to: LatLng(23.61, 58.48),
          count: 1,
          branch: null),
    ]);
    await checkout.quoteStops('Muscat', [
      (address: 'Sur', codAmount: null),
      (address: 'Qurum', codAmount: '١٢٫٥'),
    ]);
    expect(checkout.price!.pickupFee, '0.500');
    expect(checkout.price!.stops.last.shipping, '2.000');
    expect(checkout.price!.total, '5.500');
    expect(client.bodies.single['orders'][1].containsKey('recipient'), isFalse);
    await checkout.bookStops([
      (name: 'First', phone: '90000001', contents: 'Books'),
      (name: 'Second', phone: '٩٠٠٠٠٠٠٢', contents: 'Cards'),
    ]);
    expect(client.calls, [ApiEndpoints.checkoutQuotes, ApiEndpoints.shipments]);
    final orders = client.bodies.last['orders'] as List<dynamic>;
    expect(orders, hasLength(3));
    expect(orders.map((row) => row['carrier_id']), [14, 14, 12]);
    expect(orders.map((row) => row['branch_id']), [5, 5, null]);
    for (final body in client.bodies) {
      final lines = body['orders'] as List<dynamic>;
      expect(lines.map((row) => row['service']), ['vip', 'vip', 'standard']);
      expect(lines.map((row) => row['delivery_method']),
          ['branch_pickup', 'branch_pickup', 'home_delivery']);
    }
    expect(orders.map((row) => row['recipient']['name']),
        ['First', 'First', 'Second']);
    expect(orders.map((row) => row['cod_amount_omr']), [null, null, '12.500']);
    expect(orders.last['destination']['address'], 'Qurum');
    expect(orders.last['recipient']['phone'], '+96890000002');
    expect(client.bodies.last.containsKey('sender'), isFalse);
    expect(checkout.batchId, _batch);
  });

  test('A single rate cannot change across identical parcels', () async {
    final client = _Client()..shipping = ['1.400', '1.600'];
    await expectLater(
        _checkout(client).quote('Muscat', 'Sur'), throwsFormatException);
    expect(client.calls, [ApiEndpoints.checkoutQuotes]);
  });

  test('Unidentified carriers and inconsistent totals cannot be booked',
      () async {
    const anonymous = CarrierQuote('Unknown', 2, 8);
    expect(anonymous.canCheckout(pickup: false), isFalse);
    final client = _Client()..total = '1.000';
    final model = _checkout(client);
    await expectLater(model.quote('Muscat', 'Sur'), throwsFormatException);
    await _submit(model);
    expect(client.calls, [ApiEndpoints.checkoutQuotes]);
  });

  test('Only eligible options can be sent. Goods must use exact OMR precision',
      () async {
    final client = _Client();
    final basic = _checkout(client);
    await expectLater(
        basic.quote('A', 'B', donate: true), throwsFormatException);
    await expectLater(
        basic.quote('A', 'B', codAmount: '1'), throwsFormatException);
    final extra = _checkout(client, extras: true);
    for (final amount in ['0', '0.000', '2.3001', '-1', '1e5', '100000000']) {
      await expectLater(
          extra.quote('A', 'B', codAmount: amount), throwsFormatException);
    }
    expect(client.calls, isEmpty);
    await extra.quote('A', 'B');
    expect(client.bodies.single['donation'], isFalse);
    expect(client.bodies.single['orders'][0]['cod'], isFalse);
    expect(client.bodies.single['orders'][0]['cod_amount_omr'], isNull);
  });

  test('Donation applies once and COD stays outside the shipping total',
      () async {
    final client = _Client()
      ..donation = '0.125'
      ..total = '3.625';
    final model = _checkout(client, extras: true);
    await model.quote('A', 'B', codAmount: '20.5', donate: true);
    expect(model.price!.total, '3.625');
    await _submit(model);
    expect(client.bodies, hasLength(2));
    for (final body in client.bodies) {
      expect(body['donation'], isTrue);
      for (final order in body['orders'] as List<dynamic>) {
        expect(order['cod'], isTrue);
        expect(order['cod_amount_omr'], '20.500');
      }
    }
    client.donation = '0.100';
    client.total = '3.600';
    await expectLater(
        _checkout(client, extras: true).quote('A', 'B', donate: true),
        throwsFormatException);
  });

  test('Arabic COD input keeps the exact amount and rejects ambiguous values',
      () {
    expect(CashCheckout.normalizeGoods('۰٫۰۱'), '0.010');
    expect(CashCheckout.normalizeGoods('١٢٣.٤٥٠'), '123.450');
    expect(CashCheckout.normalizeGoods('١٢٣.٤٥٦'), isNull);
    expect(CashCheckout.normalizeGoods('0.001'), isNull);
    for (final bad in ['١٬٢٣٤', '۰٫۰۰۰', '۱٫۲۳۴۵', '١٢٫٣.٤', '۱۰۰۰۰۰۰۰۰']) {
      expect(CashCheckout.normalizeGoods(bad), isNull, reason: bad);
    }
  });

  testWidgets('Arabic order review accepts localized phones and amounts',
      (tester) async {
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('ar')));
    final basket = DemoBasket();
    basket.current
      ..cod = true
      ..recipient = 'سالم'
      ..contents = 'كتب';
    await tester.pumpWidget(MaterialApp(
        home: Directionality(
            textDirection: loc.textDirection,
            child: OrderReview(loc, basket, 'مسقط'))));
    expect(find.text(loc.tr('cash')), findsOneWidget);
    expect(find.byIcon(Icons.credit_card), findsNothing);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(1), '٩٠٠٠٠٠٠١');
    await tester.enterText(fields.last, '۲٫۳۴۵۶');
    final submit = find.textContaining(loc.tr('finish_demo'));
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text(loc.tr('invalid_amount')), findsOneWidget);
    await tester.enterText(fields.last, '۲٫۵');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(basket.current.phone, '90000001');
    expect(basket.current.collection, '2.5');
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets(
      'Wide review shows live points, reprices the donation once and keeps the footer pinned',
      (tester) async {
    tester.view.physicalSize = const Size(1918, 830);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final client = _Client()
      ..shipping = ['1.500']
      ..total = '2.000'
      ..credit = '5.000';
    final model = CashCheckout.forStops(client,
        from: const LatLng(23.55, 58.41),
        pickup: 'Home — Bawshar',
        stops: [
          CheckoutStop(
              rate: CarrierQuote.fromJson({
                'carrier': 'Genakom',
                'carrier_id': 14,
                'service': 'standard',
                'branch_id': 5,
                'price_omr': '2.000',
                'pickup_fee_omr': '0.500',
                'eta_hours': 24,
                'points_per_shipment': 10,
                'donation_omr': '0.100'
              }),
              branch: 'Al Maabilah Branch',
              branchDistanceKm: 0.9,
              count: 1,
              to: const LatLng(23.61, 58.20),
              address: 'Warehouse — South Maabilah')
        ]);
    final loc = await _openReview(tester, model);
    await tester.pumpAndSettle();
    expect(find.text('+10 points after delivery'), findsOneWidget);
    expect(find.textContaining('0.9 km from recipient'), findsOneWidget);
    expect(find.text('2.000 OMR'), findsOneWidget);
    expect(model.useCredit, isTrue);
    final submit = find.widgetWithText(FilledButton, loc.tr('checkout_submit'));
    final bounds = tester.getRect(submit);
    final back = tester
        .getRect(find.widgetWithText(OutlinedButton, loc.tr('back_edit')));
    expect(back.left, 14);
    expect(bounds.left, closeTo(back.right + 8, 0.01));
    expect(bounds.right, 1904);
    expect(bounds.height, 48);
    expect(tester.getSize(find.byKey(const ValueKey('detail_recipient'))).width,
        greaterThan(880));
    for (final tag in ['Visa', 'Mastercard', 'Apple Pay', loc.tr('pay_bank')]) {
      expect(find.text(tag), findsOneWidget);
    }
    client
      ..donation = '0.100'
      ..total = '2.100';
    await _tap(tester, find.text(loc.tr('donation')));
    expect(client.calls, List.filled(2, ApiEndpoints.checkoutQuotes));
    expect(client.bodies.last['donation'], isTrue);
    expect(find.text('2.100 OMR'), findsOneWidget);
    expect(tester.getRect(submit), bounds);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Review refreshes merchant funds without submitting a booking',
      (tester) async {
    final client = _Client();
    final model = _mapped(client);
    final loc = await _openReview(tester, model);
    await tester.pumpAndSettle();
    expect(find.text('Muscat'), findsOneWidget);
    expect(find.text('Sur'), findsOneWidget);
    expect(find.text(loc.tr('unavailable')), findsNothing);
    await _tap(tester, find.text(loc.tr('credit_refresh')));
    expect(model.useCredit, isFalse);
    expect(find.text(loc.tr('credit_missing')), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    client.credit = '5.000';
    await _tap(tester, find.text(loc.tr('credit_refresh')));
    expect(model.useCredit, isTrue);
    expect(find.text('5.000 OMR'), findsOneWidget);
    expect(client.calls, List.filled(3, ApiEndpoints.checkoutQuotes));
    await _tap(tester, find.text(loc.tr('cash')));
    expect(model.useCredit, isFalse);
  });

  testWidgets(
      'A mapped route prices once across rebuilds and waits for explicit booking',
      (tester) async {
    final client = _Client()..quoteGate = Completer<void>();
    final loc = await _openReview(tester, _mapped(client));
    expect(find.text(loc.tr('checkout_pricing')), findsOneWidget);
    expect(find.text('Sur'), findsOneWidget);
    expect(find.byKey(const ValueKey('pickup_address_details')), findsNothing);
    expect(find.byKey(const ValueKey('checkout_destination_details')),
        findsNothing);
    await _enter(tester, 'detail_contents', 'Books');
    expect(client.bodies.single.toString(), isNot(contains('Books')));
    expect(find.text('Get final price'), findsNothing);
    expect(find.text(loc.tr('checkout_submit')), findsNothing);
    addTearDown(tester.view.reset);
    tester.view.physicalSize = const Size(700, 800);
    await tester.pump();
    expect(client.calls, [ApiEndpoints.checkoutQuotes]);
    client.quoteGate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Books'), findsOneWidget);
    await _enter(tester, 'detail_contents', '');
    expect(client.bodies.single['origin']['address'], 'Muscat');
    expect(client.bodies.single['orders'][0]['destination']['address'], 'Sur');
    expect(find.text('3.500 OMR'), findsOneWidget);
    expect(find.text(loc.tr('checkout_terms')), findsOneWidget);
    expect(find.text('Get final price'), findsNothing);
    await _tap(tester, find.text(loc.tr('checkout_submit')));
    expect(client.calls, [ApiEndpoints.checkoutQuotes]);
    expect(find.text(loc.tr('required')), findsNWidgets(3));
    await _enter(tester, 'detail_recipient', 'Recipient');
    await _enter(tester, 'checkout_recipient_phone', '90000001');
    await _enter(tester, 'detail_contents', 'Books');
    await _tap(tester, find.text(loc.tr('checkout_submit')));
    expect(client.calls, [ApiEndpoints.checkoutQuotes, ApiEndpoints.shipments]);
    expect(client.bodies.last.containsKey('sender'), isFalse);
    expect(find.text(loc.tr('checkout_pending')), findsOneWidget);
  });

  testWidgets(
      'A precise pickup opens recipient entry without address confirmation',
      (tester) async {
    final client = _Client();
    final route = _mapped(client, destination: '23.55832, 58.38226');
    final model = CashCheckout.forStops(client,
        from: const LatLng(23.58870, 58.45830),
        pickup: '23.58870, 58.45830',
        stops: route.stops,
        recovery: await BookingRecovery.open(client));
    final loc = await _openReview(tester, model);
    await tester.pumpAndSettle();
    expect(client.calls, [ApiEndpoints.checkoutQuotes]);
    expect(find.text('Get final price'), findsNothing);
    expect(find.byKey(const ValueKey('detail_recipient')), findsOneWidget);
    expect(find.text('23.58870, 58.45830'), findsNothing);
    await _tap(tester, find.text(loc.tr('edit_delivery')));
    expect(find.text('23.58870, 58.45830'), findsOneWidget);
    expect(find.byKey(const ValueKey('detail_recipient')), findsOneWidget);
    expect(client.calls, [ApiEndpoints.checkoutQuotes]);
  });

  testWidgets(
      'City pickup automatically quotes the selected pin without directions',
      (tester) async {
    final client = _Client();
    final route = _mapped(client);
    final model = CashCheckout.forStops(client,
        from: route.from,
        pickup: 'Nizwa',
        stops: route.stops,
        recovery: await BookingRecovery.open(client));
    final loc = await _openReview(tester, model);
    await tester.pumpAndSettle();
    expect(client.calls, [ApiEndpoints.checkoutQuotes]);
    expect(find.byKey(const ValueKey('pickup_address_details')), findsNothing);
    expect(find.text('Get final price'), findsNothing);
    await _enter(tester, 'detail_recipient', 'Saeed');
    expect(client.bodies.single['origin']['address'], 'Nizwa');
    expect(client.bodies.single['origin']['latitude'], route.from.latitude);
    expect(client.bodies.single['origin']['longitude'], route.from.longitude);
    expect(client.bodies.single.toString(), isNot(contains('Saeed')));
    expect(find.text('Saeed'), findsOneWidget);
    expect(find.text(loc.tr('checkout_submit')), findsOneWidget);
  });

  testWidgets(
      'Incomplete or oversized map addresses stay editable without a request',
      (tester) async {
    final client = _Client();
    final first = _mapped(client);
    for (final model in [
      _mapped(client, pickup: '   '),
      _mapped(client, destination: ''),
      _mapped(client, destination: 'x' * 256),
      CashCheckout.forStops(client,
          from: first.from,
          pickup: first.pickup,
          stops: [...first.stops, ..._checkout(client).stops]),
    ]) {
      final loc = await _openReview(tester, model);
      await tester.pumpAndSettle();
      expect(
          tester
              .widget<FilledButton>(
                  find.widgetWithText(FilledButton, loc.tr('checkout_submit')))
              .onPressed,
          isNull);
      expect(client.calls, isEmpty);
      expect(
          find.byKey(const ValueKey('pickup_address_details')), findsNothing);
      if (model.pickup.trim().isEmpty) {
        expect(find.byKey(const ValueKey('pickup_address')), findsOneWidget);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets(
      'An automatic quote error and an expired quote both require manual repricing',
      (tester) async {
    final client = _Client()..fail = ApiEndpoints.checkoutQuotes;
    final loc = await _openReview(tester, _mapped(client));
    await tester.pumpAndSettle();
    expect(find.text(loc.tr('checkout_quote_retry')), findsOneWidget);
    expect(find.text('Muscat'), findsOneWidget);
    expect(find.byKey(const ValueKey('detail_recipient')), findsOneWidget);
    expect(find.byKey(const ValueKey('pickup_address_details')), findsNothing);
    expect(client.calls, [ApiEndpoints.checkoutQuotes]);
    await _tap(tester, find.text(loc.tr('edit_delivery')));
    client.fail = null;
    await _tap(tester, find.text(loc.tr('retry')));
    expect(find.text(loc.tr('checkout_quote_retry')), findsNothing);
    await _enter(tester, 'detail_recipient', 'Salim');
    await _enter(tester, 'checkout_recipient_phone', '90000001');
    await _enter(tester, 'detail_contents', 'Books');
    client
      ..fail = ApiEndpoints.shipments
      ..failureCode = 409;
    await _tap(tester, find.text(loc.tr('checkout_submit')));
    expect(find.text(loc.tr('checkout_changed')), findsOneWidget);
    expect(find.text(loc.tr('checkout_submit')), findsNothing);
    client.fail = null;
    await _tap(tester, find.text(loc.tr('retry')));
    expect(find.text('Salim'), findsOneWidget);
    expect(find.text('90000001'), findsOneWidget);
    expect(find.text('Books'), findsOneWidget);
    expect(client.calls, [
      ApiEndpoints.checkoutQuotes,
      ApiEndpoints.checkoutQuotes,
      ApiEndpoints.shipments,
      ApiEndpoints.checkoutQuotes,
    ]);
  });

  testWidgets(
      'Compact Arabic review exposes optional extras and keeps edits on repricing',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final client = _Client();
    final loc = await _openReview(tester, _mapped(client, extras: true),
        language: 'ar');
    await tester.pumpAndSettle();
    expect(client.bodies.single['donation'], isFalse);
    expect(client.bodies.single['orders'][0]['cod'], isFalse);
    expect(find.text(loc.tr('edit_delivery')).hitTestable(), findsOneWidget);
    for (final label in [
      'review_address',
      'cod',
      'checkout_donation',
      'review_fee'
    ]) {
      expect(find.textContaining(loc.tr(label)), findsWidgets);
    }
    await _enter(tester, 'detail_recipient', 'سالم');
    await _tap(tester, find.text(loc.tr('edit_delivery')));
    expect(find.byKey(const ValueKey('checkout_destination')), findsNothing);
    expect(find.text('Sur'), findsOneWidget);
    expect(find.byKey(const ValueKey('checkout_destination_details')),
        findsNothing);
    final options = find.byType(SwitchListTile);
    await _tap(tester, options.first);
    await _tap(tester, options.last);
    await _enter(tester, 'checkout_goods', '٥٫٣');
    expect(client.calls, [ApiEndpoints.checkoutQuotes]);
    client
      ..donation = '0.125'
      ..total = '3.625';
    await _settleQuote(tester);
    expect(client.calls,
        [ApiEndpoints.checkoutQuotes, ApiEndpoints.checkoutQuotes]);
    expect(client.bodies.last['donation'], isTrue);
    expect(client.bodies.last['orders'][0]['cod_amount_omr'], '5.300');
    expect(client.bodies.last['orders'][0]['destination']['address'], 'Sur');
    expect(find.text('3.625 OMR'), findsOneWidget);
    expect(find.text('سالم'), findsOneWidget);
    expect(find.text(loc.tr('checkout_submit')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('COD edits update the price once and never auto-submit',
      (tester) async {
    final client = _Client();
    final model = _mapped(client, extras: true);
    final loc = await _openReview(tester, model);
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const ValueKey('cod-toggle')));
    await _enter(tester, 'checkout_goods', '1');
    await tester.pump(const Duration(milliseconds: 300));
    await _enter(tester, 'checkout_goods', '12');
    expect(model.price, isNull);
    expect(
        tester
            .widget<FilledButton>(
                find.widgetWithText(FilledButton, loc.tr('checkout_submit')))
            .onPressed,
        isNull);
    await _settleQuote(tester);
    expect(client.calls, List.filled(2, ApiEndpoints.checkoutQuotes));
    expect(client.bodies.last['orders'][0]['cod_amount_omr'], '12.000');
    expect(model.price, isNotNull);
    await _tap(tester, find.byKey(const ValueKey('cod-toggle')));
    await _settleQuote(tester);
    expect(client.calls, List.filled(3, ApiEndpoints.checkoutQuotes));
    expect(client.bodies.last['orders'][0]['cod'], isFalse);
    expect(model.submitted, isFalse);
  });

  testWidgets('A new rate cannot silently remove requested cash collection',
      (tester) async {
    final client = _Client();
    final recipient = RecipientDraft()
      ..cod = true
      ..goods = '5.000';
    final loc =
        await _openReview(tester, _mapped(client), recipients: [recipient]);
    await tester.pumpAndSettle();
    expect(client.calls, isEmpty);
    expect(find.text(loc.tr('checkout_cod_forbidden')), findsOneWidget);
    expect(find.text('Get final price'), findsNothing);
    await _tap(tester, find.byType(SwitchListTile));
    await _settleQuote(tester);
    expect(client.bodies.single['orders'][0]['cod'], isFalse);
    expect(recipient.goods, '5.000');
  });

  testWidgets('Optional fees are off until selected and equal the review',
      (tester) async {
    final client = _Client()
      ..donation = '0.125'
      ..total = '3.625';
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('ar')));
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
        home: Directionality(
            textDirection: loc.textDirection,
            child: CashCheckoutScreen(loc, _checkout(client, extras: true)))));
    await tester.enterText(find.byKey(const ValueKey('pickup_address')), 'A');
    await tester.enterText(
        find.byKey(const ValueKey('checkout_destination')), 'B');
    final options = find.byType(SwitchListTile);
    expect(options, findsNWidgets(2));
    for (final option in [options.first, options.last]) {
      expect(tester.widget<SwitchListTile>(option).value, isFalse);
      await tester.ensureVisible(option);
      await tester.tap(option);
      await tester.pumpAndSettle();
    }
    await tester.enterText(find.byKey(const ValueKey('checkout_goods')), '٥٫۳');
    await _settleQuote(tester);
    expect(client.bodies.single['donation'], isTrue);
    expect(client.bodies.single['orders'][0]['cod_amount_omr'], '5.300');
    expect(find.text('2 × 5.300 OMR'), findsOneWidget);
    expect(find.text('3.625 OMR'), findsOneWidget);
    for (final entry in {
      'detail_recipient': 'سعيد',
      'checkout_recipient_phone': '٩٠٠٠٠٠٠١',
      'detail_contents': 'كتب',
    }.entries) {
      final field = find.byKey(ValueKey(entry.key));
      await tester.ensureVisible(field);
      await tester.enterText(field, entry.value);
    }
    final submit = find.text(loc.tr('checkout_submit'));
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    final payload = client.bodies.last;
    expect(payload.containsKey('sender'), isFalse);
    expect(payload['orders'][0]['recipient']['phone'], '+96890000001');
    expect(payload['orders'][0]['cod_amount_omr'], '5.300');
  });

  test('Legacy quotes cannot silently round per-parcel prices', () async {
    final client = _Client()
      ..shipping = ['1.505', '1.505']
      ..total = '3.510';
    final model = _checkout(client);
    await model.quote('Muscat', 'Sur');
    expect(model.price!.amountSupported, isFalse);
    await _submit(model);
    expect(client.calls, [ApiEndpoints.checkoutQuotes]);
  });

  testWidgets(
      'Unsupported amounts prevent submission in both the form and model',
      (tester) async {
    final client = _Client()..quoteFlags = {'amount_supported': false};
    final model = _mapped(client);
    final loc = await _openReview(tester, model);
    await tester.pumpAndSettle();
    expect(find.text(loc.tr('checkout_precision')), findsOneWidget);
    final submit = find.widgetWithText(FilledButton, loc.tr('checkout_submit'));
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
    await _submit(model);
    expect(client.calls, [ApiEndpoints.checkoutQuotes]);
  });

  for (final legacy in [false, true]) {
    final flag = legacy ? 'false' : 'absent';
    testWidgets(
        'Recipient entry and submission work with booking_enabled $flag',
        (tester) async {
      final client = _Client();
      if (legacy) client.quoteFlags = {'booking_enabled': false};
      final loc = await _openReview(tester, _checkout(client),
          language: legacy ? 'ar' : 'en');

      expect(client.calls, isEmpty);
      await _enter(tester, 'pickup_address', 'Muscat');
      await _enter(tester, 'checkout_destination', 'Sur');
      await _settleQuote(tester);
      expect(client.calls, [ApiEndpoints.checkoutQuotes]);
      expect(find.text('3.500 OMR'), findsOneWidget);
      expect(find.byKey(const ValueKey('detail_recipient')), findsOneWidget);
      expect(find.byKey(const ValueKey('checkout_sender')), findsNothing);
      expect(find.byKey(const ValueKey('checkout_sender_phone')), findsNothing);
      expect(find.byTooltip(loc.tr('checkout_account')), findsOneWidget);
      await _enter(tester, 'detail_recipient', 'Recipient');
      await _enter(tester, 'checkout_recipient_phone', '90000001');
      await _enter(tester, 'detail_contents', 'Books');
      await _tap(tester, find.text(loc.tr('checkout_submit')));
      expect(
          client.calls, [ApiEndpoints.checkoutQuotes, ApiEndpoints.shipments]);
      expect(find.text(loc.tr('checkout_pending')), findsOneWidget);
      await _tap(tester, find.text(loc.tr('checkout_collection')));
      expect(client.calls.last, ApiEndpoints.payments);
      await _tap(tester, find.text(loc.tr('checkout_status')));
      expect(client.calls.last, ApiEndpoints.paymentStatus(_payment));
    });
  }
}
