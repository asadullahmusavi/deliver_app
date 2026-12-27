import 'package:delivery_portal/core/error/app_exception.dart';
import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/features/operations/presentation/operations_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const batch = '88888888-4444-4444-8888-aaaaaaaaaaaa';

class _Client extends Fake implements ApiClient {
  bool canApprove = true;
  int? failure;
  bool closed = false;
  bool secondPage = false;
  final pages = <int>[];
  final requests = <Object?>[];
  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    expect(path, '/operations/bookings');
    pages.add(queryParameters!['page'] as int);
    return {
      'items': [
        if ((secondPage && pages.last == 1) ||
            (!closed && pages.last == (secondPage ? 2 : 1)))
          {
            'batch_id': secondPage && pages.last == 1
                ? '88888888-4444-4444-8888-bbbbbbbbbbbb'
                : batch,
            'date': '2026-12-25',
            'total_omr': '4.500',
            'origin': pages.last == 1 ? 'Grand Mosque' : 'Qurum',
            'can_approve': canApprove,
            'orders': [
              for (final i in [1, 2])
                {
                  'destination': 'City Centre',
                  'carrier': 'Coast',
                  'branch': i == 1 ? 'Central' : null,
                  'service': i == 1 ? 'standard' : 'vip',
                  'contents': 'Books $i',
                  'cod_amount_omr': i == 1 ? '15.000' : null
                }
            ]
          }
      ],
      'has_more': pages.last == 1 && !closed,
    };
  }

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    expect(path, '/operations/bookings/$batch/review');
    requests.add(data);
    if (failure != null) {
      throw AppException(statusCode: failure, message: 'Test failure');
    }
    closed = true;
    final approved = (data as Map)['decision'] == 'approve';
    return {
      'status': approved ? 'approved' : 'rejected',
      'tracking_numbers': approved ? ['T1', 'T2'] : <String>[]
    };
  }
}

Future<AppLocaleController> _showQueue(WidgetTester tester, _Client client,
    {String language = 'en'}) async {
  tester.view.physicalSize = const Size(360, 760);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final loc = AppLocaleController();
  await tester.runAsync(() => loc.load(Locale(language)));
  await tester.pumpWidget(MaterialApp(
      builder: (_, child) =>
          Directionality(textDirection: loc.textDirection, child: child!),
      home: OperationsScreen(client: client, loc: loc)));
  await tester.pumpAndSettle();
  return loc;
}

Future<void> tap(WidgetTester tester, String label) async {
  final found = find.text(label).last;
  await tester.ensureVisible(found);
  await tester.pumpAndSettle();
  await tester.tap(found);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
      'Review validates all locations and confirms one approval for both parcels',
      (tester) async {
    final client = _Client();
    final loc = await _showQueue(tester, client);
    Future<void> press(String key) => tap(tester, loc.tr(key));
    await press('booking_next');
    expect(find.text(loc.tr('ops_empty')), findsNothing);
    expect(find.text(loc.tr('booking_previous')), findsNothing);
    await press('ops_review');
    await press('ops_approve');
    expect(find.text(loc.tr('ops_required')), findsNWidgets(5));
    expect(client.requests, isEmpty);
    for (final (i, value) in [' Muscat ', 'Sohar', 'Market'].indexed) {
      final field = find.byType(TextFormField).at(i);
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
      await tester.pumpAndSettle();
    }
    await press('ops_copy');
    await press('ops_approve');
    expect(client.requests, isEmpty);
    await press('ops_back');
    expect(client.requests, isEmpty);
    client.failure = 422;
    await press('ops_approve');
    await press('ops_approve');
    expect(find.text(loc.tr('ops_invalid')), findsOneWidget);
    client.failure = null;
    await press('ops_approve');
    await press('ops_approve');
    expect(client.requests.last, {
      'decision': 'approve',
      'pickup_city': 'Muscat',
      'destinations': [
        for (var i = 0; i < 2; i++) {'city': 'Sohar', 'area': 'Market'},
      ]
    });
    expect(find.text('T1\nT2'), findsOneWidget);
    await press('close');
    expect(find.text(loc.tr('ops_empty')), findsOneWidget);
    expect(client.pages, [1, 2, 1, 1]);
  });
  testWidgets('Arabic queue allows confirmed rejection without location fields',
      (tester) async {
    final client = _Client()..canApprove = false;
    final loc = await _showQueue(tester, client, language: 'ar');
    Future<void> press(String key) => tap(tester, loc.tr(key));
    await press('ops_review');
    expect(find.text(loc.tr('ops_approve')), findsNothing);
    expect(find.byType(TextFormField), findsNothing);
    await press('ops_reject');
    expect(client.requests, isEmpty);
    await press('ops_reject');
    expect(client.requests, [
      {'decision': 'reject'}
    ]);
    await press('close');
    expect(find.text(loc.tr('ops_empty')), findsOneWidget);
  });
  testWidgets('Clearing the last item on page two reveals work on page one',
      (tester) async {
    final client = _Client()..secondPage = true;
    final loc = await _showQueue(tester, client);
    Future<void> press(String key) => tap(tester, loc.tr(key));
    await press('booking_next');
    expect(find.text('Qurum'), findsOneWidget);
    await press('ops_review');
    await press('ops_reject');
    await press('ops_reject');
    await press('close');
    expect(client.pages, [1, 2, 2, 1]);
    expect(client.requests, hasLength(1));
    expect(find.text('Grand Mosque'), findsOneWidget);
    expect(find.text(loc.tr('ops_empty')), findsNothing);
    expect(find.text(loc.tr('booking_previous')), findsNothing);
  });

  testWidgets('A stale decision blocks further action and refreshes the queue',
      (tester) async {
    final client = _Client()..failure = 409;
    final loc = await _showQueue(tester, client);
    Future<void> press(String key) => tap(tester, loc.tr(key));
    await press('ops_review');
    await press('ops_reject');
    await press('ops_reject');
    expect(find.text(loc.tr('ops_stale')), findsOneWidget);
    expect(find.text(loc.tr('ops_approve')), findsNothing);
    client.closed = true;
    await press('ops_refresh');
    expect(find.text(loc.tr('ops_empty')), findsOneWidget);
    expect(client.requests, hasLength(1));
  });
}
