import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/features/customer_reference/customer_reference.dart';
import 'package:delivery_portal/features/customer_reference/reference_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _id = '72cc10eb-3271-4f84-97d1-5b6d12feee18';
const _code = 'ms123456';

Map<String, dynamic> _request({String status = 'approved'}) => {
      'id': _id,
      'code': _code,
      'status': status,
      'expires_at': DateTime.now()
          .toUtc()
          .add(const Duration(minutes: 10))
          .toIso8601String(),
    };

const _details = {
  'name': 'Sara',
  'phone': '+96891234567',
  'address': 'Seeb, Oman',
  'latitude': 23.67,
  'longitude': 58.18,
};

class _Client implements ApiClient {
  final calls = <String>[];

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    calls.add(path);
    if (path == '/customer-reference') {
      return {
        'code': _code,
        'name': 'Sara',
        'phone': '+96891234567',
        'requests': [
          {..._request(status: 'pending'), 'merchant_name': 'Muscat Books'},
        ],
      };
    }
    return {'requests': []};
  }

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    calls.add(path);
    expect(data, {'code': _code});
    return _request(status: 'pending');
  }

  @override
  void close() {}
}

void main() {
  test('the QR holds a public reference only and rejects arbitrary scans', () {
    final qr = referencePayload(_code);
    expect(qr, 'masar:customer:ms123456');
    expect(referenceCode(qr, scanned: true), _code);
    expect(referenceCode('  MS123456  '), _code);
    expect(referenceCode('ms١٢٣٤٥٦'), _code);
    expect(referenceCode(_code, scanned: true), isNull);
    expect(referenceCode('https://example.com/$_code', scanned: true), isNull);
    expect(referenceCode('$qr?address=home', scanned: true), isNull);
  });

  test(
    'approval must be live and cover the exact selected customer and request',
    () {
      final request = ShareRequest.fromJson(_request(), merchant: true);
      final response = {..._request(), 'customer': _details};
      final customer = ApprovedCustomer.fromResponse(request, response);
      expect(customer.consentId, _id);
      expect(customer.name, 'Sara');
      expect(customer.phone, '+96891234567');
      expect(customer.address, 'Seeb, Oman');
      expect(customer.point.latitude, 23.67);
      for (final change in [
        {'id': '72cc10eb-3271-4f84-97d1-5b6d12feee19'},
        {'code': 'ms987654'},
        for (final status in ['pending', 'expired', 'declined', 'used'])
          {'status': status},
        {'expires_at': '2020-01-01T00:00:00Z'},
        {'customer': null},
        {
          'customer': {..._details, 'latitude': 100},
        },
      ]) {
        expect(
          () =>
              ApprovedCustomer.fromResponse(request, {...response, ...change}),
          throwsFormatException,
        );
      }
    },
  );

  testWidgets(
    'manual reference asks permission before fetching any personal details',
    (tester) async {
      final client = _Client();
      await tester.pumpWidget(
        MaterialApp(home: MerchantReferenceScreen(client: client)),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), _code);
      expect(client.calls, ['/customer-requests']);
      await tester.tap(find.text('Request permission'));
      await tester.pumpAndSettle();
      expect(client.calls, ['/customer-requests', '/customer-requests']);
      expect(find.text('Use for delivery'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('customer QR stays private on a narrow phone until review', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final client = _Client();
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: CustomerReferenceScreen(client: client, loc: loc),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(_code), findsOneWidget);
    expect(find.text('+96891234567'), findsNothing);
    expect(find.text('Sara'), findsNothing);
    await tester.scrollUntilVisible(find.text('Review request'), 170);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review request'));
    await tester.pumpAndSettle();
    expect(find.text('Muscat Books'), findsOneWidget);
    expect(find.text('+96891234567'), findsOneWidget);
    expect(client.calls, ['/customer-reference', '/me']);
    await tester.pumpWidget(const SizedBox());
  });
}
