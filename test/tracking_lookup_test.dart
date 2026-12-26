import 'dart:async';

import 'package:delivery_portal/core/error/app_exception.dart';
import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/features/shipments/data/shipments_api.dart';
import 'package:delivery_portal/features/shipments/data/shipments_repository_impl.dart';
import 'package:delivery_portal/features/shipments/presentation/shipment_detail_sheet.dart';
import 'package:delivery_portal/features/shipments/presentation/tracking_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _parcel = <String, dynamic>{'tracking_number': 'MSR-123'};

class _Api extends Fake implements ApiClient {
  final response = Completer<Map<String, dynamic>>();

  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) {
    expect(path, '/shipments/track');
    expect(queryParameters, {'tracking_number': 'MSR-123', 'history': 1});
    return response.future;
  }
}

Future<void> _start(WidgetTester tester, _Api api,
    {Widget Function(Widget)? wrap}) async {
  final loc = AppLocaleController();
  addTearDown(loc.dispose);
  final field = TrackingField(
      repository: ShipmentsRepositoryImpl(ShipmentsApi(api)), loc: loc);
  await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: wrap == null ? field : wrap(field))));
  await tester.enterText(find.byType(TextField), 'msr-123');
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pump();
  expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
}

void main() {
  test('Validate direct, shipment and data results against the lookup',
      () async {
    for (final key in [null, 'shipment', 'data']) {
      Future<String?> search(Map<String, dynamic> parcel) async {
        final api = _Api();
        api.response.complete(key == null ? parcel : {key: parcel});
        final result = await ShipmentsApi(api).trackShipment(' msr-123 ');
        return result?.trackingNumber;
      }

      expect(await search(_parcel), 'MSR-123');
      expect(await search({'tracking_number': ' msr-123 '}), isNotNull);
      for (final invalid in [
        {'tracking_number': 'MSR-999'},
        {'tracking_number': 'MSR123'},
        {'tracking_number': null},
        {'id': 'MSR-123'},
      ]) {
        await expectLater(search(invalid), throwsA(isA<AppException>()));
      }
    }
  });

  test('A missing shipment or 404 is still a tracking miss', () async {
    final api = _Api();
    final lookup = ShipmentsApi(api).trackShipment('MSR-123');
    api.response
        .completeError(const AppException(message: 'Missing', statusCode: 404));
    expect(await lookup, isNull);
    final empty = _Api();
    empty.response.complete({'shipment': null});
    expect(await ShipmentsApi(empty).trackShipment('MSR-123'), isNull);
  });

  testWidgets('A visible lookup opens the requested shipment', (tester) async {
    final api = _Api();
    await _start(tester, api);
    api.response.complete({'shipment': _parcel});
    await tester.pumpAndSettle();
    expect(find.byType(ShipmentDetailSheet), findsOneWidget);
  });

  testWidgets('Returning to a retained tab does not revive a pending lookup',
      (tester) async {
    final api = _Api();
    final active = ValueNotifier(true);
    addTearDown(active.dispose);
    await _start(tester, api,
        wrap: (field) => ValueListenableBuilder<bool>(
            valueListenable: active,
            child: field,
            builder: (_, enabled, child) => IndexedStack(
                  index: enabled ? 0 : 1,
                  children: [
                    TickerMode(enabled: enabled, child: child!),
                    const SizedBox()
                  ],
                )));
    active.value = false;
    await tester.pump();
    active.value = true;
    await tester.pump();
    api.response.complete(_parcel);
    await tester.pumpAndSettle();
    expect(find.byType(ShipmentDetailSheet), findsNothing);

    // The same field can still launch an intentional new search.
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.byType(ShipmentDetailSheet), findsOneWidget);
  });

  testWidgets('An offstage field ignores its late response', (tester) async {
    final api = _Api();
    final hidden = ValueNotifier(false);
    addTearDown(hidden.dispose);
    await _start(tester, api,
        wrap: (field) => ValueListenableBuilder<bool>(
            valueListenable: hidden,
            child: field,
            builder: (_, offstage, child) =>
                Offstage(offstage: offstage, child: child)));
    hidden.value = true;
    await tester.pump();
    api.response.complete(_parcel);
    await tester.pumpAndSettle();
    expect(find.byType(ShipmentDetailSheet), findsNothing);
  });

  testWidgets('Tracking results cannot open over another dialog',
      (tester) async {
    final api = _Api();
    await _start(tester, api);
    showDialog<void>(
        context: tester.element(find.byType(TrackingField)),
        builder: (_) => const AlertDialog(title: Text('Other dialog')));
    await tester.pumpAndSettle();
    api.response.complete(_parcel);
    await tester.pumpAndSettle();
    expect(find.byType(ShipmentDetailSheet), findsNothing);
    expect(find.text('Other dialog'), findsOneWidget);
  });
}
