import 'package:delivery_portal/core/error/app_exception.dart';
import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/features/operations/presentation/dispatch_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Api extends Fake implements ApiClient {
  int? branchId;
  int? error;
  bool forbidden = false;
  int reads = 0;
  final assignments = <Object?>[];

  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    expect(path, '/operations/dispatch');
    reads++;
    if (forbidden) {
      throw const AppException(message: 'Forbidden', statusCode: 403);
    }
    final first = queryParameters?['page'] == 1;
    return {
      'items': [
        if (first && assignments.isEmpty)
          <String, dynamic>{
            'tracking_number': 'MSR-14',
            'city': 'Sohar',
            'area': 'Falaj',
            'service': 'standard',
            'branch_id': branchId,
          },
      ],
      'drivers': [
        <String, dynamic>{'id': 8, 'name': 'Salim'}
      ],
      'branches': [
        <String, dynamic>{'id': 3, 'name': 'Muscat Depot'}
      ],
      'has_more': first && assignments.isEmpty,
    };
  }

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    expect(path, '/operations/dispatch/MSR-14/assign');
    assignments.add(data);
    if (error != null) {
      throw AppException(message: 'Assignment failed', statusCode: error);
    }
    return {'status': 'assigned_to_driver', 'tracking_number': 'MSR-14'};
  }
}

Future<AppLocaleController> _open(WidgetTester tester, _Api api,
    [String lang = 'en']) async {
  tester.view.physicalSize = const Size(360, 780);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final loc = AppLocaleController();
  addTearDown(loc.dispose);
  await tester.runAsync(() => loc.load(Locale(lang)));
  await tester.pumpWidget(MaterialApp(
    builder: (_, child) =>
        Directionality(textDirection: loc.textDirection, child: child!),
    home: DispatchScreen(client: api, loc: loc),
  ));
  await tester.pumpAndSettle();
  return loc;
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

void main() {
  for (final lang in ['en', 'ar']) {
    testWidgets('Choose branch and driver before confirming in $lang',
        (tester) async {
      final api = _Api();
      final loc = await _open(tester, api, lang);
      await _tap(tester, loc.tr('booking_next'));
      expect(find.text(loc.tr('dispatch_empty')), findsNothing);
      expect(find.text(loc.tr('booking_previous')), findsNothing);
      expect(api.reads, 3);
      await _tap(tester, loc.tr('dispatch_assign'));
      final confirm =
          find.widgetWithText(FilledButton, loc.tr('dispatch_confirm'));
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
      await _tap(tester, loc.tr('dispatch_driver'));
      await _tap(tester, 'Salim');
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
      await _tap(tester, loc.tr('dispatch_branch'));
      await _tap(tester, 'Muscat Depot');
      expect(api.assignments, isEmpty);
      await _tap(tester, loc.tr('dispatch_confirm'));
      expect(api.assignments, [
        {'driver_id': 8, 'branch_id': 3}
      ]);
      expect(find.text(loc.tr('assigned_to_driver')), findsOneWidget);
      expect(find.text('MSR-14'), findsNothing);
    });
  }

  testWidgets('Locked branch cannot be replaced, absent branch blocks action',
      (tester) async {
    final api = _Api()..branchId = 13;
    final loc = await _open(tester, api);
    expect(find.text(loc.tr('dispatch_branch_missing')), findsOneWidget);
    expect(find.text(loc.tr('dispatch_assign')), findsNothing);
    api.branchId = 3;
    await tester.tap(find.byTooltip(loc.tr('refresh')));
    await tester.pumpAndSettle();
    await _tap(tester, loc.tr('dispatch_assign'));
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<int>), findsOneWidget);
    await _tap(tester, loc.tr('ops_back'));
    expect(api.assignments, isEmpty);
  });

  testWidgets('Access denial hides queue and retry controls', (tester) async {
    final api = _Api()..forbidden = true;
    final loc = await _open(tester, api);
    expect(find.text(loc.tr('dispatch_forbidden')), findsOneWidget);
    expect(find.text(loc.tr('dispatch_assign')), findsNothing);
  });

  for (final (code, key) in [
    (403, 'dispatch_forbidden'),
    (409, 'dispatch_stale'),
    (500, 'dispatch_unknown')
  ]) {
    testWidgets('Assignment error $code is not retried', (tester) async {
      final api = _Api()
        ..branchId = 3
        ..error = code;
      final loc = await _open(tester, api);
      await _tap(tester, loc.tr('dispatch_assign'));
      await _tap(tester, loc.tr('dispatch_driver'));
      await _tap(tester, 'Salim');
      await _tap(tester, loc.tr('dispatch_confirm'));
      expect(api.assignments, [
        {'driver_id': 8, 'branch_id': 3}
      ]);
      expect(api.reads, code == 403 ? 1 : 2);
      expect(find.text(loc.tr(key)), findsOneWidget);
      expect(find.text(loc.tr('assigned_to_driver')), findsNothing);
    });
  }
}
