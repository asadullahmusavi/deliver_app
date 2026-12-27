import 'package:delivery_portal/core/error/app_exception.dart';
import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/features/shipments/presentation/booking_history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const batch = '88888888-4444-4444-8888-bbbbbbbbbbbb';
const cash = '88888888-4444-4444-8888-cccccccccccc';

class _Api extends Fake implements ApiClient {
  bool collected = false;
  bool offline = false;
  int posts = 0;
  int loads = 0;
  String stage = 'pending_review';
  bool? cancelAllowed;
  bool conflict = false;
  String? tracked;
  List<String> trackingNumbers = [];
  List<Object>? parcels;
  String? cashStatus;

  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    if (path == '/shipments/track') {
      tracked = queryParameters?['tracking_number'] as String;
      return {
        'shipment': <String, dynamic>{
          'tracking_number': tracked,
          'recipient': 'Test recipient',
          'status_key': 'in_transit'
        }
      };
    }
    loads++;
    expect(path, '/booking-requests');
    if (offline) throw const FormatException();
    final first = queryParameters?['page'] == 1;
    return {
      'items': [
        if (first)
          <String, dynamic>{
            'batch_id': batch,
            'total_omr': '2.500',
            'date': '2026-12-26',
            'status': stage,
            if (cancelAllowed != null) 'can_cancel': cancelAllowed,
            if (parcels != null) 'parcels': parcels,
            if (trackingNumbers.isNotEmpty) 'tracking_numbers': trackingNumbers,
            'payment_id': collected ? cash : null,
            'payment_status':
                cashStatus ?? (collected ? 'awaiting_collection' : 'pending'),
            'can_request_cash': !collected,
          }
      ],
      'has_more': first
    };
  }

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    if (path == '/booking-requests/$batch/cancel') {
      posts++;
      if (conflict) {
        stage = 'approved';
        cancelAllowed = false;
        throw const AppException(message: 'Conflict', statusCode: 409);
      }
      stage = 'cancelled';
      cashStatus = 'void';
      return {'status': stage, 'payment_status': cashStatus};
    }
    expect(path, '/payments');
    expect(data, {
      'client_request_id': 'cash-$batch',
      'batch_id': batch,
      'method': 'cash'
    });
    posts++;
    collected = true;
    return {'payment_id': cash, 'status': 'awaiting_collection'};
  }
}

Future<AppLocaleController> _render(
    WidgetTester tester, _Api api, String language) async {
  tester.view.physicalSize = const Size(360, 780);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final loc = AppLocaleController();
  addTearDown(loc.dispose);
  await tester.runAsync(() => loc.load(Locale(language)));
  await tester.pumpWidget(MaterialApp(
      builder: (_, child) =>
          Directionality(textDirection: loc.textDirection, child: child!),
      home: BookingHistoryScreen(client: api, loc: loc)));
  await tester.pumpAndSettle();
  return loc;
}

void main() {
  testWidgets('Conflicting cancellation reloads the current review state',
      (tester) async {
    final api = _Api()
      ..cancelAllowed = true
      ..conflict = true;
    final loc = await _render(tester, api, 'en');
    await tester.tap(find.text(loc.tr('booking_cancel')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(loc.tr('booking_cancel')).last);
    await tester.pumpAndSettle();
    expect(api.loads, 2);
    expect(find.text(loc.tr('booking_changed')), findsOneWidget);
    expect(find.text(loc.tr('booking_approved')), findsOneWidget);
    expect(find.text(loc.tr('booking_cancel')), findsNothing);
  });

  testWidgets(
      'Inconsistent closed responses never enable money or cancellation actions',
      (tester) async {
    final api = _Api()
      ..stage = 'rejected'
      ..cashStatus = 'void'
      ..cancelAllowed = true;
    final loc = await _render(tester, api, 'en');
    expect(find.text(loc.tr('booking_rejected')), findsOneWidget);
    expect(find.text(loc.tr('booking_void')), findsOneWidget);
    expect(find.text(loc.tr('booking_cancel')), findsNothing);
    expect(find.text(loc.tr('checkout_collection')), findsNothing);
  });

  for (final language in ['en', 'ar']) {
    testWidgets('Identify every parcel before cancellation in $language',
        (tester) async {
      final api = _Api()
        ..cancelAllowed = true
        ..parcels = [
          {'recipient': 'Sara', 'destination': 'Salalah'},
          {'recipient': 'Ali', 'destination': 'Nizwa'},
          {'recipient': 'Sara', 'destination': 'Salalah'},
        ];
      final loc = await _render(tester, api, language);
      await tester.tap(find.text(loc.tr('booking_cancel')));
      await tester.pumpAndSettle();
      final dialog = find.byType(AlertDialog);
      for (final label in [
        "${loc.tr('booking_parcels')} · 3",
        'Sara × 2',
        'Salalah',
        'Ali',
        'Nizwa',
        batch,
      ]) {
        expect(find.descendant(of: dialog, matching: find.text(label)),
            findsOneWidget);
      }
      await tester.tap(find.text(loc.tr('booking_keep')));
      await tester.pumpAndSettle();
      expect(api.posts, 0);
    });

    testWidgets('Open an approved parcel from its request in $language',
        (tester) async {
      final api = _Api()
        ..stage = 'approved'
        ..trackingNumbers = ['MSR-01', 'MSR-02']
        ..cashStatus = 'collected';
      final loc = await _render(tester, api, language);
      expect(find.text(loc.tr('booking_paid')), findsOneWidget);
      expect(find.text(loc.tr('checkout_collection')), findsNothing);
      await tester.tap(find.text('MSR-02'));
      await tester.pumpAndSettle();
      expect(api.tracked, 'MSR-02');
      expect(find.text('Test recipient'), findsOneWidget);
    });

    for (final stage in ['pending_review', 'approved']) {
      testWidgets('Confirm before cancelling $stage in $language',
          (tester) async {
        final api = _Api()
          ..cancelAllowed = true
          ..collected = true
          ..stage = stage
          ..trackingNumbers = ['MSR-01'];
        final loc = await _render(tester, api, language);
        Future<void> tap(String key) async {
          await tester.tap(find.text(loc.tr(key)).last);
          await tester.pumpAndSettle();
        }

        await tap('booking_cancel');
        expect(
            find.text(loc.tr('booking_parcels_unavailable')), findsOneWidget);
        await tap('booking_keep');
        expect(api.posts, 0);
        await tap('booking_cancel');
        await tap('booking_cancel');
        expect(api.posts, 1);
        expect(api.loads, 2);
        expect(find.text(loc.tr('booking_cancel')), findsNothing);
        expect(find.text(loc.tr('booking_void')), findsOneWidget);
        expect(find.text(cash), findsNothing);
      });
    }

    testWidgets('Recover and resume a booking in $language', (tester) async {
      final api = _Api()..offline = true;
      final loc = await _render(tester, api, language);
      expect(find.text(loc.tr('booking_error')), findsOneWidget);
      api.offline = false;
      Future<void> tap(String key) async {
        await tester.tap(find.text(loc.tr(key)));
        await tester.pumpAndSettle();
      }

      await tap('retry');
      expect(find.text(batch), findsOneWidget);
      expect(find.text(loc.tr('booking_cancel')), findsNothing);
      await tap('booking_next');
      expect(find.text(batch), findsNothing);
      await tap('booking_previous');
      await tap('checkout_collection');
      expect(find.text(cash), findsOneWidget);
      expect(find.text(loc.tr('checkout_collection')), findsNothing);
      expect(api.posts, 1);
    });
  }
}
