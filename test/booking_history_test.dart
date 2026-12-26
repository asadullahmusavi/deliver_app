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

  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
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
            'status': 'pending_review',
            'payment_id': collected ? cash : null,
            'payment_status': collected ? 'awaiting_collection' : 'pending',
            'can_request_cash': !collected,
          }
      ],
      'has_more': first
    };
  }

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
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

void main() {
  for (final language in ['en', 'ar']) {
    testWidgets('Recover and resume a booking in $language', (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final loc = AppLocaleController();
      await tester.runAsync(() => loc.load(Locale(language)));
      final api = _Api()..offline = true;
      await tester.pumpWidget(MaterialApp(
          home: Directionality(
              textDirection: loc.textDirection,
              child: BookingHistoryScreen(client: api, loc: loc))));
      await tester.pumpAndSettle();
      expect(find.text(loc.tr('booking_error')), findsOneWidget);
      api.offline = false;
      Future<void> tap(String key) async {
        await tester.tap(find.text(loc.tr(key)));
        await tester.pumpAndSettle();
      }

      await tap('retry');
      expect(find.text(batch), findsOneWidget);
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
