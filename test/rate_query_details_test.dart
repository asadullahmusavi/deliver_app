import 'package:delivery_portal/core/error/app_exception.dart';
import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/features/new_shipment/domain/rate_query.dart';
import 'package:delivery_portal/features/new_shipment/presentation/rate_query_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Directory extends Fake implements ApiClient {
  int reads = 0;
  bool fail = false;

  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    expect(path, ApiEndpoints.carriers);
    reads++;
    if (fail) throw const AppException(message: 'secret exception');
    return {
      'carriers': [
        {
          'id': 1, 'name': 'Dune', 'home_delivery': false,
          'branch_pickup': true, 'token': 'secret token',
        }
      ],
    };
  }
}

void main() {
  test('Only public quote fields and numeric counts are displayed', () {
    final snapshot = RateQuery.result(
      {'orders': 2},
      [
        {
          'carrier': 'Oasis', 'carrier_id': 5, 'price_omr': '5.200',
          'token': 'secret', 'phone': 'secret', 'service': {'secret': 42}
        },
      ],
      {'matching_rows': 'secret'},
    );
    expect(snapshot.check, isNull);
    expect(snapshot.quotes!.single, {
      'carrier': 'Oasis', 'carrier_id': 5, 'price_omr': '5.200'
    });
    final failure = RateQuery.failure({},
        const AppException(message: 'secret', statusCode: 422),
        receivedResponse: false);
    expect(failure.status, 422);
    expect(failure.error, 'rate_query_failed');
    expect(failure.quotes, isNull);
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('Query details show duplicate counts and hide private data in $lang',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 590);
      addTearDown(tester.view.reset);
      final loc = AppLocaleController();
      addTearDown(loc.dispose);
      await tester.runAsync(() => loc.load(Locale(lang)));
      final api = _Directory()..fail = lang == 'ar';
      final result = RateQuery.result(
        {'branch': null, 'branch_pickup': false, 'orders': 1},
        [],
        {'matching_rows': 4, 'duplicate_groups': 2, 'other_options': 3,
          'internal': 'secret'},
      );
      await tester.pumpWidget(MaterialApp(
        home: Directionality(
          textDirection: loc.textDirection,
          child: Scaffold(
            body: SingleChildScrollView(
              child: RateQueryDetails(loc, api, result, 0),
            ),
          ),
        ),
      ));
      expect(api.reads, 0);
      expect(find.text(loc.tr('rate_query_duplicate', params: {'count': '2'})),
          findsOneWidget);
      await tester.tap(find.text(loc.tr('rate_query_view')));
      await tester.pumpAndSettle();
      expect(api.reads, 1);
      expect(find.textContaining('"matching_rows": 4'), findsOneWidget);
      expect(find.textContaining('"quotes": []'), findsOneWidget);
      expect(find.textContaining('"branch": null'), findsOneWidget);
      if (api.fail) {
        expect(find.text(loc.tr('rate_query_directory_failed')), findsOneWidget);
      } else {
        expect(find.textContaining('Dune'), findsOneWidget);
      }
      expect(find.textContaining('secret'), findsNothing);
      await tester.tap(find.text(loc.tr('close')));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
