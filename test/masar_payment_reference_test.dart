import 'package:flutter_test/flutter_test.dart';

import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/features/new_shipment/data/cash_checkout.dart';

class _Payments implements ApiClient {
  _Payments(this.fields);

  final Map<String, dynamic> fields;

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async =>
      {'status': 'awaiting_collection', ...fields};

  @override
  Future<Map<String, dynamic>> getJson(String path,
          {Map<String, dynamic>? queryParameters}) async =>
      {
        'items': [
          {
            'batch_id': _batch,
            'total_omr': '2.850',
            'date': '2026-12-31',
            'status': 'approved',
            'payment_status': 'pending',
            'can_request_cash': true,
            ...fields,
          },
        ],
        'has_more': false,
      };

  @override
  void close() {}
}

const _batch = '38b7f3c0-4d97-4286-85c1-a68e19becb29';

void main() {
  test('cash uses the payment number and accepts older UUIDs', () async {
    final current = _Payments({
      'payment_id': _batch,
      'shipping_payment_id': '1234567890123456789',
    });
    expect(await createCashReference(current, _batch), '1234567890123456789');
    final old = _Payments({'payment_id': _batch});
    expect(await createCashReference(old, _batch), _batch);
    final invalid = _Payments({'payment_id': _batch, 'shipping_payment_id': 0});
    await expectLater(
        createCashReference(invalid, _batch), throwsFormatException);
  });

  test('an unpaid row alone does not block requesting collection', () async {
    final client = _Payments({'payment_id': null, 'shipping_payment_id': '42'});
    final page = await BookingRequest.load(client, 1);
    expect(page.items.single.paymentId, isNull);
    expect(page.items.single.canCollect, isTrue);
  });

  test('payment rows and cash references have separate lifetimes', () async {
    for (final state in [
      'pending',
      'awaiting_collection',
      'paid',
      'credit_paid',
      'void'
    ]) {
      final client = _Payments({
        'customer_payment_id': 42,
        'payment_id': null,
        'payment_status': state,
        'can_cancel': true,
      });
      final request = (await BookingRequest.load(client, 1)).items.single;
      expect(request.customerPaymentId, '42');
      expect(request.canCollect, state == 'pending');
      expect(request.canCancel, !['paid', 'void'].contains(state));
      expect(request.paymentId,
          ['awaiting_collection', 'paid'].contains(state) ? '42' : null);
    }
  });

  test('cash must match the payment and batch that the user requested',
      () async {
    Future<String> collect(Map<String, dynamic> fields) =>
        createCashReference(_Payments(fields), _batch, customerPaymentId: '42');
    expect(
        await collect({'customer_payment_id': '42', 'payment_id': 42}), '42');
    expect(await collect({'customer_payment_id': 42}), '42');
    for (final fields in [
      {'customer_payment_id': 43},
      {'customer_payment_id': 42, 'payment_id': '43'},
      {'customer_payment_id': '42', 'shipping_payment_id': 43},
      {'customer_payment_id': '42', 'batch_id': 'another-booking'},
      {'customer_payment_id': 0},
      {'customer_payment_id': '42.00'},
    ]) {
      await expectLater(collect(fields), throwsFormatException);
    }
  });
}
