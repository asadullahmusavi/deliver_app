import 'dart:async';

import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/core/network/live_scope.dart';
import 'package:delivery_portal/core/theme/app_theme.dart';
import 'package:delivery_portal/features/branches/data/branches_repository_impl.dart';
import 'package:delivery_portal/features/new_shipment/presentation/live_rates_panel.dart';
import 'package:delivery_portal/features/new_shipment/presentation/new_shipment_screen.dart';
import 'package:delivery_portal/features/new_shipment/presentation/rate_card.dart';
import 'package:delivery_portal/features/new_shipment/presentation/route_editor.dart';
import 'package:delivery_portal/features/shipments/domain/shipments_repository.dart';
import 'package:delivery_portal/shared/widgets/oman_route_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

class _History extends Fake implements ShipmentsRepository {}

typedef _Json = Map<String, dynamic>;

_Json _quote({String price = '2.500', int id = 8}) => {
      'carrier': 'Courier $id',
      'carrier_id': id,
      'service': 'standard',
      'price_omr': price,
      'pickup_fee_omr': '0.500',
      'eta_hours': 10,
    };

class _Api extends Fake implements ApiClient {
  final requests = <_Json>[];
  List<_Json> branches = [];
  List<_Json> quotes = [_quote()];
  Completer<_Json>? pending;

  @override
  Future<_Json> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    if (path == ApiEndpoints.branches) return {'branches': branches};
    if (path == ApiEndpoints.rewards) {
      return {
        'points': 0,
        'free_shipments': 0,
        'points_per_shipment': 10,
        'free_shipment_threshold': 100,
        'referral_bonus': 30,
      };
    }
    return {'items': []};
  }

  @override
  Future<_Json> postJson(String path, {Object? data}) async {
    expect(path, ApiEndpoints.quotes);
    requests.add(data! as _Json);
    if (pending case final reply?) {
      pending = null;
      return reply.future;
    }
    return {'quotes': quotes};
  }
}

class _Planner {
  _Planner(this.tester);
  final WidgetTester tester;
  final loc = AppLocaleController();
  final api = _Api();
  OmanRouteMap get map => tester.widget(find.byType(OmanRouteMap));
  RouteEditor get editor => tester.widget(find.byType(RouteEditor));
  LiveRatesPanel get panel => tester.widget(find.byType(LiveRatesPanel));
  Iterable<RateCard> get cards => tester.widgetList(find.byType(RateCard));

  Future<void> open() async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 820);
    addTearDown(tester.view.reset);
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('en')));
    await tester.pumpWidget(LiveScope(
      client: api,
      child: MaterialApp(
        // Pause the home carousel while waiting for rate and checkout requests.
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        theme: AppTheme.light(),
        home: Scaffold(
          body: NewShipmentScreen(
            loc: loc,
            client: api,
            branches: BranchesRepositoryImpl(api, demo: false),
            shipments: _History(),
            openBranches: () {},
            openAi: () {},
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(map.selectionMode, 'from');
    expect(map.hasPickup, isFalse);
    map.onFromChanged!(const LatLng(23.556, 58.405));
    await settle();
    expect(map.selectionMode, 'to');
    expect(map.hasPickup, isTrue);
    expect(map.hasDestination, isFalse);
    expect(api.requests, isEmpty);
    map.onToChanged!(const LatLng(23.613, 58.484));
    await settle();
  }

  Future<void> settle() async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
  }

  Future<void> tap(Finder target) async {
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    await tester.pump();
  }

  Future<void> action(String key) => tap(find.byTooltip(loc.tr(key)));
}

void main() {
  testWidgets(
      'Editing the pickup retains the destination and reprices the route',
      (tester) async {
    final planner = _Planner(tester);
    await planner.open();
    await planner.tap(find.text('Courier 8'));
    expect(planner.panel.selection, isNotNull);
    final destination = planner.map.toPoint;
    planner.editor.edit(true);
    await planner.settle();
    expect(planner.map.selectionMode, 'from');
    expect(planner.panel.selection, isNotNull);
    planner.map.onFromChanged!(const LatLng(23.57440, 58.40954));
    await planner.settle();
    expect(planner.map.toPoint, destination);
    expect(planner.map.hasDestination, isTrue);
    expect(planner.map.fromPoint, const LatLng(23.57440, 58.40954));
    expect(planner.api.requests, hasLength(2));
    expect(planner.api.requests.last['from'], '23.57440, 58.40954');
    expect(planner.api.requests.last['to'], '23.61300, 58.48400');
    expect(planner.panel.selection, isNull);
    expect(planner.cards.single.selected, isFalse);
  });

  testWidgets('A branch survives changing orders and pickup before pricing',
      (tester) async {
    final planner = _Planner(tester);
    const branch = LatLng(23.59, 58.43);
    planner.api.branches = [
      for (final id in [16, 17])
        {
          'name': 'Hub',
          'city': 'Muscat',
          'id': id,
          'latitude': branch.latitude,
          'longitude': branch.longitude,
        },
    ];
    await planner.open();
    Future<void> tapKey(String key) async {
      final button = find.byKey(ValueKey(key));
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await planner.settle();
    }

    planner.api.quotes = [
      {..._quote(), 'branch_id': 16, 'service': 'vip'}
    ];
    await tapKey('method-branch');
    expect(planner.api.requests.last['branch_id'], 16);
    expect(find.text(planner.loc.tr('branch_vip')), findsOneWidget);
    await tapKey('method-home');
    expect(planner.api.requests.last['branch_pickup'], false);
    await tapKey('method-branch');
    await tapKey('change-branch');
    await tapKey('id:17');
    expect(planner.map.routeDestination, branch);
    expect(planner.map.branches.single.id, 'id:17');
    planner.editor.add();
    await tester.pump();
    planner.map.onToChanged!(const LatLng(22.933, 57.533));
    await planner.settle();
    expect(planner.map.branches, isEmpty);
    planner.map.onFromChanged!(const LatLng(23.557, 58.403));
    await planner.settle();
    planner.editor.choose(0);
    await planner.settle();
    expect(planner.api.requests.last['branch_id'], 17);
    expect(planner.panel.initialBranch?.numericId, 17);
    expect(planner.map.routeDestination, branch);
    expect(planner.map.toPoint, const LatLng(23.613, 58.484));
  });

  testWidgets('Parcel controls count all stops before adding more',
      (tester) async {
    final planner = _Planner(tester);
    await planner.open();
    planner.panel.onCountChanged!(60);
    await tester.pump();
    planner.editor.add();
    await tester.pump();
    planner.map.onToChanged!(const LatLng(22.933, 57.533));
    await planner.settle();
    expect(planner.panel.maxCount, 40);
    planner.panel.onCountChanged!(40);
    await tester.pump();
    planner.editor.choose(0);
    await planner.settle();
    expect(planner.editor.canAdd, isFalse);
    expect(planner.panel.maxCount, 60);
    final add = tester
        .widgetList<IconButton>(find.byType(IconButton))
        .singleWhere((btn) => btn.tooltip == planner.loc.tr('add_parcel'));
    expect(add.onPressed, isNull);
    expect(find.text(planner.loc.tr('checkout_limit')), findsWidgets);
  });

  testWidgets('Each order keeps its parcel count when either pin moves',
      (tester) async {
    final planner = _Planner(tester);
    await planner.open();
    await planner.action('add_parcel');
    // Move the pin before the comparison delay, without choosing a rate.
    planner.map.onToChanged!(const LatLng(22.935, 57.536));
    await planner.settle();
    expect(planner.api.requests.last['orders'], 2);
    await planner.tap(find.text('Courier 8'));
    expect(planner.panel.selection!.stop.count, 2);

    planner.editor.add();
    await tester.pump();
    planner.map.onToChanged!(const LatLng(22.933, 57.533));
    await planner.settle();
    expect(planner.api.requests.last['orders'], 1);
    planner.map.onFromChanged!(const LatLng(23.557, 58.403));
    await planner.settle();
    planner.editor.choose(0);
    await planner.settle();
    expect(planner.api.requests.last['orders'], 2);
    expect(planner.panel.selection, isNull);
    expect(planner.cards.single.selected, isFalse);
  });

  testWidgets('Undo restores the correct recipient, parcels and valid rate',
      (tester) async {
    final planner = _Planner(tester);
    planner.api.quotes = [_quote(), _quote(id: 9, price: '3.500')];
    await planner.open();
    await planner.action('add_parcel');
    await planner.settle();
    await planner.tap(find.text('Courier 8'));
    await planner.tap(find.text(planner.loc.tr('fastest')));
    final order = planner.editor.basket.current;
    order.liveRecipient
      ..name = 'Salim'
      ..phone = '91234567'
      ..details = 'Unit 3'
      ..contents = 'Books';
    planner.editor.add();
    await planner.settle();
    final other = planner.editor.basket.current;
    await planner.tap(find.byTooltip(planner.loc.tr('remove_order')).first);
    expect(planner.editor.basket.orders, [other]);
    await planner.tap(find.text(planner.loc.tr('undo_remove_order')));
    await planner.settle();
    expect(planner.editor.basket.orders, [order, other]);
    expect(planner.editor.basket.current.liveRecipient.phone, '91234567');
    expect(planner.panel.selection!.stop.count, 2);
    expect(planner.panel.selection!.fastest, isTrue);
    expect(planner.cards.first.selected, isTrue);
    planner.editor.remove(0);
    await planner.settle();
    planner.map.onFromChanged!(const LatLng(23.557, 58.403));
    await planner.settle();
    await planner.tap(find.text(planner.loc.tr('undo_remove_order')));
    await planner.settle();
    expect(planner.panel.selection, isNull);
    expect(planner.api.requests.last['orders'], 2);
    expect(planner.editor.basket.current.liveRecipient.details, 'Unit 3');
  });

  testWidgets('A failed refresh keeps the selected rate and allows retry',
      (tester) async {
    final planner = _Planner(tester);
    await planner.open();
    await planner.tap(find.text('Courier 8'));
    final initial = planner.panel.selection!;
    final reply = planner.api.pending = Completer<_Json>();
    await planner.action('refresh_rates');
    expect(planner.cards.single.selected, isTrue);
    reply.completeError(const FormatException('Bad reply'));
    await tester.pumpAndSettle();
    expect(planner.panel.selection, initial);
    expect(planner.cards.single.selected, isTrue);
    expect(find.text(planner.loc.tr('rates_refresh_failed')), findsOneWidget);

    planner.api.quotes = [_quote(id: 2), _quote()];
    await planner.tap(find.text(planner.loc.tr('retry')));
    await planner.settle();
    expect(find.text(planner.loc.tr('rates_refresh_failed')), findsNothing);
    expect(planner.panel.selection!.options, hasLength(2));
    final selected = planner.cards.singleWhere((card) => card.selected);
    expect(selected.quote.carrierId, 8);
    expect(planner.panel.selection!.stop.rate, same(selected.quote));

    planner.api.quotes = [_quote(price: '2.900')];
    await planner.action('refresh_rates');
    await planner.settle();
    expect(planner.panel.selection, isNull);
    expect(planner.cards.single.selected, isFalse);
    expect(planner.cards.single.quote.priceBaisa, 2900);
    expect(find.text(planner.loc.tr('rates_choice_changed')), findsOneWidget);
    await planner.tap(find.text('Courier 8'));
    expect(find.text(planner.loc.tr('rates_choice_changed')), findsNothing);

    planner.api.quotes = [];
    await planner.action('refresh_rates');
    await planner.settle();
    expect(planner.cards, isEmpty);
    expect(planner.panel.selection, isNull);
    expect(find.text(planner.loc.tr('no_live_rates')), findsOneWidget);
  });

  testWidgets('An outdated refresh cannot revive a previous parcel count',
      (tester) async {
    final planner = _Planner(tester);
    await planner.open();
    await planner.tap(find.text('Courier 8'));
    final reply = planner.api.pending = Completer<_Json>();
    await planner.action('refresh_rates');
    await planner.action('add_parcel');
    expect(planner.cards, isEmpty);
    expect(planner.panel.selection, isNull);
    planner.api.quotes = [_quote(price: '4.500')];
    await planner.settle();
    await planner.tap(find.text('Courier 8'));
    reply.complete({
      'quotes': [_quote()]
    });
    await planner.settle();
    expect(planner.panel.selection!.stop.count, 2);
    expect(planner.panel.selection!.stop.rate.priceBaisa, 4500);
    expect(planner.cards.single.selected, isTrue);
  });
}
