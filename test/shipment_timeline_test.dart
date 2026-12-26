import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/live_scope.dart';
import 'package:delivery_portal/features/shipments/data/sample_shipments_repository.dart';
import 'package:delivery_portal/features/shipments/data/shipment_dto.dart';
import 'package:delivery_portal/features/shipments/presentation/shipment_detail_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const code = 'MSR-123';

class _Tracking extends Fake implements ApiClient {
  int gets = 0, posts = 0;
  bool cancelled = false;
  bool offline = false;

  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    gets++;
    expect(path, '/shipments/track');
    expect(queryParameters, {'tracking_number': code, 'history': 1});
    if (offline) throw const FormatException();
    return {
      'shipment': <String, dynamic>{
        'tracking_number': code,
        'status_key': cancelled ? 'cancelled' : 'created',
        'can_cancel': !cancelled,
        'history': [
          if (cancelled)
            {'status_key': 'cancelled', 'occurred_at': '2026-12-20T10:09:00Z'},
          {'status_key': 'created', 'occurred_at': '2026-12-20T09:00:00Z'},
        ],
      },
    };
  }

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    expect(path, '/shipments/MSR-123/cancel');
    posts++;
    cancelled = true;
    // The write may complete even if the phone does not receive a reply.
    throw const FormatException('Connection lost');
  }
}

void main() {
  test('An optional timeline preserves distinct events and missing dates', () {
    final entity = ShipmentDto.fromJson({
      'can_cancel': 'true',
      'history': [
        {
          'status_key': 'out_for_delivery',
          'occurred_at': '2026-12-20T10:09:00Z'
        },
        {'status_key': 'assigned_to_driver', 'occurred_at': null},
      ]
    });
    expect(entity.canCancel, isFalse);
    expect(entity.history!.first.occurredAt!.toUtc(),
        DateTime.utc(2026, 12, 20, 10, 9));
    expect(entity.history!.last.statusKey, 'assigned_to_driver');
    expect(entity.history!.last.occurredAt, isNull);
    expect(ShipmentDto.fromJson({'history': []}).history, isEmpty);
    expect(ShipmentDto.fromJson({}).history, isNull);
  });

  for (final language in ['en', 'ar']) {
    testWidgets(
        'Live details reconcile cancellation and pause polling in $language',
        (tester) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      tester.view.physicalSize = const Size(320, 710);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final loc = AppLocaleController();
      addTearDown(loc.dispose);
      await tester.runAsync(() => loc.load(Locale(language)));
      final api = _Tracking();
      int changes = 0;
      await tester.pumpWidget(MaterialApp(
        home: LiveScope(
            client: api,
            child: Scaffold(
                body: Directionality(
              textDirection: loc.textDirection,
              child: ShipmentDetailSheet(
                shipment: ShipmentDto.fromJson(
                    {'tracking_number': code, 'status_key': 'created'}),
                loc: loc,
                onChanged: () => changes++,
              ),
            ))),
      ));
      await tester.pumpAndSettle();
      expect(api.gets, 1);
      expect(find.text(loc.tr('shipment_history')), findsOneWidget);
      expect(find.text(loc.tr('created')), findsOneWidget);
      expect(find.text(loc.tr('step_created')), findsOneWidget);
      expect(find.text(loc.tr('current_status')), findsOneWidget);
      final cancel = find.text(loc.tr('cancel_shipment'));
      expect(cancel, findsOneWidget);
      api.offline = true;
      await tester.pump(const Duration(seconds: 45));
      await tester.pumpAndSettle();
      expect(api.gets, 2);
      expect(cancel, findsNothing);
      expect(find.text(loc.tr('shipment_history_error')), findsOneWidget);
      api.offline = false;
      await tester.tap(find.byTooltip(loc.tr('refresh')));
      await tester.pumpAndSettle();
      await tester.tap(cancel);
      await tester.pumpAndSettle();
      await tester.tap(find.text(loc.tr('shipment_cancel_keep')));
      await tester.pumpAndSettle();
      expect(api.posts, 0);
      await tester.tap(cancel);
      await tester.pumpAndSettle();
      await tester
          .tap(find.widgetWithText(FilledButton, loc.tr('cancel_shipment')));
      await tester.pumpAndSettle();
      expect(api.posts, 1);
      expect(changes, 1);
      expect(cancel, findsNothing);
      expect(find.text(loc.tr('shipment_cancel_success')), findsOneWidget);
      expect(find.text(loc.tr('cancelled')), findsNWidgets(2));
      await tester.pump(const Duration(seconds: 46));
      expect(api.gets, 4);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('Sample details never contact the live API', (tester) async {
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    final api = _Tracking();
    await tester.pumpWidget(MaterialApp(
      home: LiveScope(
          client: api,
          child: Scaffold(
              body: ShipmentDetailSheet(
            shipment: SampleShipmentsRepository.samples.first,
            loc: loc,
          ))),
    ));
    await tester.pump(const Duration(seconds: 46));
    expect(api.gets, 0);
    expect(api.posts, 0);
  });
}
