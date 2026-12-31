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
}
