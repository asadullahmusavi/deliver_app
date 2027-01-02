import 'package:delivery_portal/features/new_shipment/presentation/cash_checkout_screen.dart';
import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/core/network/live_scope.dart';
import 'package:delivery_portal/features/branches/data/branches_repository_impl.dart';
import 'package:delivery_portal/features/new_shipment/domain/checkout_stop.dart';
import 'package:delivery_portal/features/new_shipment/domain/oman_place.dart';
import 'package:delivery_portal/features/new_shipment/domain/order_draft.dart';
import 'package:delivery_portal/features/new_shipment/presentation/live_rates_panel.dart';
import 'package:delivery_portal/features/new_shipment/presentation/new_shipment_screen.dart';
import 'package:delivery_portal/features/new_shipment/presentation/rate_card.dart';
import 'package:delivery_portal/features/new_shipment/presentation/review_footer.dart';
import 'package:delivery_portal/features/new_shipment/presentation/route_editor.dart';
import 'package:delivery_portal/features/shipments/domain/shipments_repository.dart';
import 'package:delivery_portal/shared/widgets/oman_route_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

class _Shipments extends Fake implements ShipmentsRepository {}

class _Client extends Fake implements ApiClient {
  late Map<String, dynamic> quote;
  final comparisons = <Map<String, dynamic>>[];

  @override
  Future<Map<String, dynamic>> getJson(String path,
          {Map<String, dynamic>? queryParameters}) async =>
      {'branches': <dynamic>[]};

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    if (path == ApiEndpoints.checkoutQuotes) {
      quote = data! as Map<String, dynamic>;
      return {
        'quote_id': '88888888-4444-4444-8888-aaaaaaaaaaaa',
        'currency': 'OMR',
        'expires_in': 600,
        'total_omr': '6.500',
        'pickup_fee_omr': '0.500',
        'donation_omr': '0.000',
        'amount_supported': true,
        'lines': [
          for (int i = 0; i < 3; i++)
            {
              'client_order_id': 'parcel-$i',
              'shipping_omr': '2.000',
              'eta_hours': 24,
              'service': 'standard',
            }
        ],
      };
    }
    expect(path, ApiEndpoints.quotes);
    comparisons.add(data! as Map<String, dynamic>);
    return {
      'quotes': [
        {
          'carrier': 'Courier ${comparisons.length}',
          'carrier_id': comparisons.length,
          'service': 'standard',
          'price_omr': '2.500',
          'pickup_fee_omr': '0.500',
          'eta_hours': 24,
        }
      ]
    };
  }
}

void main() {
  test(
      'different names may share an approximate rate point but not an exact pin',
      () {
    const point = LatLng(23.62, 58.18);
    const parent = Place('Al Khoudh', point, cityId: 5, areaId: 28);
    const district =
        Place('District', point, cityId: 5, areaId: 101, approximate: true);
    final order = OrderDraft()
      ..selectedPickup = parent
      ..destination = point
      ..selectedPlace = district;
    expect(order.incompleteRoute, isFalse);
    expect(distinctNamedAreas(parent, district), isTrue);
    order.selectedPlace = parent;
    expect(order.incompleteRoute, isTrue);
    order.selectedPlace = const Place('Another exact pin', point, areaId: 102);
    expect(order.incompleteRoute, isTrue);
    order.selectedPlace = null;
    expect(order.incompleteRoute, isTrue);
  });

  testWidgets(
      'adding, switching and undoing orders preserve each complete route',
      (tester) async {
    final api = _Client();
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('en')));
    await tester.binding.setSurfaceSize(const Size(1280, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(LiveScope(
        client: api,
        child: MaterialApp(
            home: Scaffold(
                body: NewShipmentScreen(
                    loc: loc,
                    branches: BranchesRepositoryImpl(api, demo: false),
                    shipments: _Shipments(),
                    client: api,
                    openAi: () {},
                    openBranches: () {})))));
    await tester.pump();
    RouteEditor editor() => tester.widget(find.byType(RouteEditor));
    ReviewFooter footer() => tester.widget(find.byType(ReviewFooter));
    OmanRouteMap map() => tester.widget(find.byType(OmanRouteMap));
    LiveRatesPanel rates() => tester.widget(find.byType(LiveRatesPanel));

    Future<void> fill(int number, LatLng from, LatLng to) async {
      expect(editor().basket.active, number - 1);
      expect(editor().pickup, loc.tr('choose_stop'));
      expect(editor().basket.current.destination, isNull);
      expect(map().hasPickup, isFalse);
      expect(map().hasDestination, isFalse);
      final label = loc.tr('choose_rate_for', params: {'n': '$number'});
      if (number > 1) expect(footer().actionLabel, label);
      map().onFromChanged!(from);
      await tester.pump();
      expect(editor().basket.current.selectedPickup?.point, from);
      expect(editor().basket.current.destination, isNull);
      if (number > 1) expect(footer().actionLabel, label);
      map().onToChanged!(to);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      await tester.pump();
      expect(footer().actionLabel, label);
      expect(rates().from, from);
      expect(rates().to, to);
      tester.widget<RateCard>(find.byType(RateCard)).onTap!();
      await tester.pump();
      expect(rates().selection!.stop.rate.carrierId, number);
      expect(footer().actionLabel, isNull);
    }

    const first = LatLng(23.556, 58.405);
    const second = LatLng(24.34745, 56.70937);
    const third = LatLng(23.67027, 58.18911);
    await fill(1, first, second);
    editor().basket.current.livePickup.details = 'Gate 7';
    editor().add();
    await tester.pump();
    expect(editor().basket.current.livePickup.details, isEmpty);
    await fill(2, second, third);
    editor().add();
    await tester.pump();
    await fill(3, third, first);
    footer().onReview!();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    final review =
        tester.widget<CashCheckoutScreen>(find.byType(CashCheckoutScreen));
    expect(
        review.checkout.pickups!.map((p) => p.point), [first, second, third]);
    expect(review.pickupDrafts!.map((p) => p.details), ['Gate 7', '', '']);
    expect(api.quote['origin']['latitude'], first.latitude);
    expect(api.quote['origin']['address'], contains('Gate 7'));
    expect(api.quote['orders'][1]['origin']['latitude'], second.latitude);
    expect(api.quote['orders'][2]['origin']['latitude'], third.latitude);
    expect(api.quote['orders'][0]['destination']['latitude'], second.latitude);
    expect(api.quote['orders'][1]['destination']['latitude'], third.latitude);
    expect(api.quote['orders'][2]['destination']['latitude'], first.latitude);
    review.onChangePickup!(1);
    Navigator.pop(tester.element(find.byType(CashCheckoutScreen)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    expect(editor().basket.active, 1);
    expect(editor().originSelected, isTrue);
    editor().choose(0);
    await tester.pump();
    expect(rates().from, first);
    expect(rates().to, second);
    expect(rates().selection!.stop.rate.carrierId, 1);
    expect(editor().basket.current.livePickup.details, 'Gate 7');
    editor().remove(1);
    await tester.pump();
    editor().onUndo!();
    await tester.pump();
    expect(rates().from, second);
    expect(rates().to, third);
    expect(rates().selection!.stop.rate.carrierId, 2);
    expect(api.comparisons, hasLength(3));
    map().onFromChanged!(const LatLng(23.5, 58.15));
    await tester.pump();
    expect(rates().selection, isNull);
    editor().choose(2);
    await tester.pump();
    expect(rates().from, third);
    expect(rates().to, first);
    expect(rates().selection!.stop.rate.carrierId, 3);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
