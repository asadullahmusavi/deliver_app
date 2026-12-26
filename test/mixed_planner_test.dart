import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/core/theme/app_theme.dart';
import 'package:delivery_portal/features/branches/data/branches_repository_impl.dart';
import 'package:delivery_portal/features/new_shipment/presentation/carrier_panel.dart';
import 'package:delivery_portal/features/new_shipment/presentation/live_rates_panel.dart';
import 'package:delivery_portal/features/new_shipment/presentation/new_shipment_controller.dart';
import 'package:delivery_portal/features/new_shipment/presentation/new_shipment_screen.dart';
import 'package:delivery_portal/features/new_shipment/presentation/order_review.dart';
import 'package:delivery_portal/features/new_shipment/presentation/shipment_announcements.dart';
import 'package:delivery_portal/features/new_shipment/presentation/shipping_guide.dart';
import 'package:delivery_portal/features/shipments/domain/shipments_repository.dart';
import 'package:delivery_portal/features/shipments/presentation/tracking_field.dart';
import 'package:delivery_portal/shared/widgets/oman_route_map.dart';
import 'package:delivery_portal/shared/widgets/portal_brand.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

class _History extends Fake implements ShipmentsRepository {}

class _Api extends Fake implements ApiClient {
  final requests = <Map<String, dynamic>>[];
  bool fail = false;
  List<dynamic> rows = [];

  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    expect(path, ApiEndpoints.branches);
    return {
      'branches': [
        {'name': 'Depot', 'city': 'Sur'}
      ]
    };
  }

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    expect(path, ApiEndpoints.quotes);
    requests.add(data! as Map<String, dynamic>);
    if (fail) throw const FormatException();
    return {'quotes': rows};
  }
}

void main() {
  test('A branch quote uses only its live branch, stop pair and parcel count',
      () async {
    final api = _Api()
      ..rows = [
        {
          'carrier': 'Courier',
          'price_omr': '4.000',
          'service': 'vip',
          'eta_hours': 8,
        },
      ];
    final rates = NewShipmentController(api,
        from: const LatLng(23.613, 58.484),
        to: const LatLng(22.933, 57.533));
    addTearDown(rates.dispose);
    rates.change(count: 3, pickup: 'Depot · Sur');
    rates.sort(true);
    await rates.compare();
    expect(api.requests.single, {
      'from': '23.61300, 58.48400',
      'to': '22.93300, 57.53300',
      'branch': 'Depot · Sur',
      'branch_pickup': true,
      'orders': 3,
      'sort': 'fastest',
    });
    expect(rates.data!.single.service, 'vip');
    rates.change(count: 1, pickup: null);
    expect(rates.branch, isNull);
    expect(rates.data, isNull);
  });

  for (final language in ['en', 'ar']) {
    testWidgets('Live comparison and local checkout stay separate in $language',
        (tester) async {
      final loc = AppLocaleController();
      final api = _Api();
      await tester.runAsync(() => loc.load(Locale(language)));
      addTearDown(loc.dispose);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize =
          language == 'ar' ? const Size(340, 720) : const Size(1280, 840);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light(),
        builder: (context, child) => Directionality(
          textDirection: loc.textDirection,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
        ),
        home: Scaffold(
          body: NewShipmentScreen(
              loc: loc,
              client: api,
              branches: BranchesRepositoryImpl(api, demo: false),
              shipments: _History(),
              openBranches: () {},
              openAi: () {}),
        ),
      ));
      await tester.pumpAndSettle();
      expect(find.byType(TrackingField), findsOneWidget);
      expect(find.byType(RewardsCard), findsOneWidget);
      expect(find.byType(ShippingGuide), findsOneWidget);
      expect(find.byType(ShipmentAnnouncements), findsOneWidget);

      Future<void> press(String key) async {
        final button = find.text(loc.tr(key));
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      Future<void> choose(LatLng point) async {
        tester.widget<OmanRouteMap>(find.byType(OmanRouteMap)).onToChanged!(point);
        await tester.pumpAndSettle();
      }

      await choose(const LatLng(23.613, 58.484));
      expect(find.byType(LiveRatesPanel), findsOneWidget);
      expect(find.byType(CarrierPanel), findsOneWidget);
      expect(find.text(loc.tr('preview_prices')), findsOneWidget);
      expect(api.requests, isEmpty);

      await press('compare');
      expect(api.requests.single, {
        'from': '23.55600, 58.40500',
        'to': '23.61300, 58.48400',
        'branch': null,
        'branch_pickup': false,
        'orders': 1,
        'sort': 'cheapest',
      });
      expect(find.text(loc.tr('no_live_rates')), findsOneWidget);
      expect(find.text('Daleeli'), findsOneWidget);

      api.fail = true;
      await press('compare');
      expect(find.text(loc.tr('request_failed')), findsOneWidget);
      expect(find.text(loc.tr('no_live_rates')), findsNothing);
      api.fail = false;
      api.rows = [
        {'carrier': 'Courier A', 'price_omr': '4.250', 'eta_hours': 8},
        {
          'carrier': 'Courier B',
          'carrier_id': 9,
          'branch_id': null,
          'service': 'standard',
          'price_omr': '3.100',
          'eta_hours': 16,
        },
      ];
      await press('retry');
      expect(find.text('Courier A'), findsOneWidget);
      expect(find.text(loc.tr('request_failed')), findsNothing);
      expect(tester.getTopLeft(find.text('Courier B')).dy,
          lessThan(tester.getTopLeft(find.text('Courier A')).dy));

      // A price can be compared from the example pin, never submitted.
      expect(find.text(loc.tr('choose_live_pickup')), findsOneWidget);
      expect(find.text(loc.tr('checkout_select')), findsNothing);
      tester.widget<OmanRouteMap>(find.byType(OmanRouteMap))
          .onFromChanged!(const LatLng(23.556, 58.405));
      await tester.pumpAndSettle();
      expect(find.text(loc.tr('checkout_select')), findsOneWidget);
      await choose(const LatLng(22.933, 57.533));
      expect(find.text('Courier A'), findsNothing);
      await press('preview_review');
      expect(find.byType(OrderReview), findsOneWidget);
      expect(find.text(loc.tr('simulation')), findsOneWidget);
      expect(api.requests, hasLength(3));
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
