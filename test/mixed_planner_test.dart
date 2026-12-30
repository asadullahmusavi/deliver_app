import 'dart:async';

import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/core/network/live_scope.dart';
import 'package:delivery_portal/core/theme/app_theme.dart';
import 'package:delivery_portal/features/branches/data/branches_repository_impl.dart';
import 'package:delivery_portal/features/new_shipment/presentation/carrier_panel.dart';
import 'package:delivery_portal/features/new_shipment/presentation/live_rates_panel.dart';
import 'package:delivery_portal/features/new_shipment/presentation/new_shipment_controller.dart';
import 'package:delivery_portal/features/new_shipment/presentation/new_shipment_screen.dart';
import 'package:delivery_portal/features/new_shipment/presentation/order_review.dart';
import 'package:delivery_portal/features/new_shipment/presentation/rate_card.dart';
import 'package:delivery_portal/features/new_shipment/presentation/recipient_fields.dart';
import 'package:delivery_portal/features/new_shipment/presentation/review_footer.dart';
import 'package:delivery_portal/features/new_shipment/presentation/route_editor.dart';
import 'package:delivery_portal/features/new_shipment/presentation/shipment_announcements.dart';
import 'package:delivery_portal/features/new_shipment/presentation/shipping_guide.dart';
import 'package:delivery_portal/features/shipments/domain/shipments_repository.dart';
import 'package:delivery_portal/features/shipments/presentation/tracking_field.dart';
import 'package:delivery_portal/shared/widgets/oman_route_map.dart';
import 'package:delivery_portal/shared/widgets/portal_brand.dart';
import 'package:delivery_portal/features/new_shipment/presentation/pickup_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

class _History extends Fake implements ShipmentsRepository {}

const _quoteId = '88888888-4444-4444-8888-aaaaaaaaaaaa';
const _batchId = '88888888-4444-4444-8888-bbbbbbbbbbbb';

class _Api extends Fake implements ApiClient {
  final requests = <Map<String, dynamic>>[];
  final posts = <String>[];
  bool fail = false;
  bool timeout = false;
  List<dynamic> rows = [];
  Completer<void>? accountGate;
  Map<String, dynamic> recovery = {};
  int checks = 0;
  String? historyBatch;

  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    if (path == ApiEndpoints.me) {
      await accountGate?.future;
      return {'id': 42, 'has_pickup_phone': true};
    }
    if (path == ApiEndpoints.bookingRequests) {
      historyBatch = queryParameters?['batch_id'] as String?;
      return {'items': [], 'has_more': false};
    }
    if (path == '${ApiEndpoints.bookingRequests}/recover') {
      expect(queryParameters, {'client_request_id': 'booking-$_quoteId'});
      checks++;
      return recovery;
    }
    if (path == ApiEndpoints.announcements) return {'items': []};
    if (path == ApiEndpoints.rewards) {
      return {
        'points': 0,
        'free_shipments': 0,
        'points_per_shipment': 10,
        'free_shipment_threshold': 100,
        'referral_bonus': 30,
      };
    }
    expect(path, ApiEndpoints.branches);
    return {
      'branches': [
        {'name': 'Depot', 'city': 'Sur'}
      ]
    };
  }

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    posts.add(path);
    requests.add(data! as Map<String, dynamic>);
    if (timeout && path == ApiEndpoints.shipments) {
      throw TimeoutException('No booking response');
    }
    if (fail) throw const FormatException();
    return switch (path) {
      ApiEndpoints.quotes => {'quotes': rows},
      ApiEndpoints.checkoutQuotes => {
          'amount_supported': true,
          'quote_id': _quoteId,
          'currency': 'OMR',
          'expires_in': 600,
          'total_omr': '3.600',
          'pickup_fee_omr': '0.500',
          'donation_omr': '0.000',
          'lines': [
            {'client_order_id': 'parcel-0', 'shipping_omr': '3.100'},
          ],
        },
      ApiEndpoints.shipments => {
          'batch_id': _batchId,
          'total_omr': '3.600',
          'status': 'pending_review',
          'payment_status': 'pending',
        },
      _ => throw StateError('Unexpected POST $path'),
    };
  }
}

Future<AppLocaleController> _openPlanner(WidgetTester tester, _Api api,
    {Size size = const Size(1280, 840),
    bool secureCheckout = false,
    ValueNotifier<bool>? active}) async {
  if (secureCheckout) FlutterSecureStorage.setMockInitialValues({});
  final loc = AppLocaleController();
  addTearDown(loc.dispose);
  await tester.runAsync(() => loc.load(const Locale('en')));
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  Widget planner(bool visible) => NewShipmentScreen(
        active: visible,
        secureCheckout: secureCheckout,
        loc: loc,
        client: api,
        branches: BranchesRepositoryImpl(api, demo: false),
        shipments: _History(),
        openBranches: () {},
        openAi: () {},
      );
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
        body: active == null
            ? planner(true)
            : ValueListenableBuilder<bool>(
                valueListenable: active,
                builder: (_, visible, __) => IndexedStack(
                    index: visible ? 0 : 1,
                    children: [planner(visible), const Text('Masar AI')])),
      ),
    ),
  ));
  await tester.pumpAndSettle();

  return loc;
}

Future<AppLocaleController> _selectRate(WidgetTester tester, _Api api,
    {ValueNotifier<bool>? active}) async {
  api.rows = [
    {
      'carrier': 'Courier',
      'carrier_id': 8,
      'service': 'standard',
      'price_omr': '3.600',
      'pickup_fee_omr': '0.500',
      'eta_hours': 8,
    }
  ];
  final loc =
      await _openPlanner(tester, api, secureCheckout: true, active: active);
  OmanRouteMap map() => tester.widget(find.byType(OmanRouteMap));
  map().onFromChanged!(const LatLng(23.613, 58.484));
  await tester.pumpAndSettle();
  map().onToChanged!(const LatLng(22.933, 57.533));
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 350));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Courier'));
  await tester.pumpAndSettle();
  return loc;
}

void main() {
  testWidgets('Delayed review never opens over another tab or on return',
      (tester) async {
    final api = _Api();
    final active = ValueNotifier(true);
    addTearDown(active.dispose);
    final loc = await _selectRate(tester, api, active: active);
    final review = find.text(loc.tr('review_confirm'));
    for (final returnEarly in [false, true]) {
      final gate = api.accountGate = Completer<void>();
      await tester.tap(review);
      await tester.pump();
      active.value = false;
      await tester.pumpAndSettle();
      expect(find.text('Masar AI'), findsOneWidget);
      if (returnEarly) {
        active.value = true;
        await tester.pumpAndSettle();
      }
      gate.complete();
      await tester.pumpAndSettle();
      expect(find.byType(RecipientFields), findsNothing);
      expect(api.posts, [ApiEndpoints.quotes]);
      active.value = true;
      await tester.pumpAndSettle();
    }
    await tester.tap(review);
    await tester.pumpAndSettle();
    expect(find.byType(RecipientFields), findsOneWidget);
  });

  for (final found in [true, false]) {
    testWidgets(
        'History reconciles a timed-out order without replay (found=$found)',
        (tester) async {
      final api = _Api()..timeout = true;
      final loc = await _selectRate(tester, api);
      Future<void> press(String key) async {
        final target = find.text(loc.tr(key));
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      Future<void> back() async {
        await tester.pageBack();
        await tester.pumpAndSettle();
      }

      await press('review_confirm');
      for (final entry in {
        'detail_recipient': 'Salim',
        'checkout_recipient_phone': '91234567',
        'detail_contents': 'Books'
      }.entries) {
        final field = find.byKey(ValueKey(entry.key));
        await tester.ensureVisible(field);
        await tester.enterText(field, entry.value);
        await tester.pump();
      }
      await press('checkout_submit');
      await back();
      final resume = find.text(loc.tr('resume_checkout'));
      expect(resume, findsOneWidget);
      const storage = FlutterSecureStorage();
      // Neither empty history nor an invalid recovery reply proves absence.
      await press('booking_history');
      await back();
      expect(api.checks, 1);
      expect(resume, findsOneWidget);
      expect((await storage.readAll()).values, ['booking-$_quoteId']);
      api.recovery = {'found': found, if (found) 'batch_id': _batchId};
      await press('booking_history');
      await back();
      expect(find.text(loc.tr('recover_heading')), findsOneWidget);
      await press('close');
      expect(resume, findsOneWidget);
      expect((await storage.readAll()).values, ['booking-$_quoteId']);
      await press('booking_history');
      await back();
      await tester.tap(find.widgetWithText(FilledButton,
          loc.tr(found ? 'booking_history' : 'recover_continue')));
      await tester.pumpAndSettle();
      if (found) {
        expect(api.historyBatch, _batchId);
        await back();
      } else {
        expect(find.text(loc.tr('review_confirm')), findsOneWidget);
        await press('review_confirm');
        expect(find.text('Salim'), findsOneWidget);
        await back();
      }
      expect(api.checks, 3);
      expect(resume, findsNothing);
      expect(await storage.readAll(), isEmpty);
      expect(api.posts.where((p) => p == ApiEndpoints.shipments), hasLength(1));
      expect(
          tester.widget<OmanRouteMap>(find.byType(OmanRouteMap)).hasDestination,
          !found);
    });
  }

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
        from: const LatLng(23.613, 58.484), to: const LatLng(22.933, 57.533));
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
      'rate_check': true,
    });
    expect(rates.data!.single.service, 'vip');
    rates.change(count: 1, pickup: null);
    expect(rates.branch, isNull);
    expect(rates.data, isNull);
  });

  testWidgets(
      'To opens full search and replaces the active pin and rate coordinates',
      (tester) async {
    final api = _Api();
    final loc = await _openPlanner(tester, api);
    Future<void> select(String action, String name) async {
      final trigger = find.text(loc.tr(action)).first;
      await tester.ensureVisible(trigger);
      await tester.tap(trigger);
      await tester.pumpAndSettle();
      expect(find.byType(PickupPage), findsOneWidget);
      await tester.enterText(find.byType(TextField), name);
      await tester.pumpAndSettle();
      await tester.tap(find.text(name).last);
      await tester.pumpAndSettle();
    }

    await select('search_by_name', 'Sohar');
    final pickup =
        tester.widget<OmanRouteMap>(find.byType(OmanRouteMap)).fromPoint;
    await select('pickup_to', 'Nizwa');
    final branch = find.byKey(const ValueKey('method-branch'));
    await tester.ensureVisible(branch);
    await tester.pumpAndSettle();
    await tester.tap(branch);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(api.requests.last['branch_pickup'], isTrue);
    await select('search_by_name', 'Salalah');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    final map = tester.widget<OmanRouteMap>(find.byType(OmanRouteMap));
    expect(map.fromPoint, pickup);
    expect(map.toPoint, const LatLng(17.019, 54.089));
    expect(
        tester
            .widget<RouteEditor>(find.byType(RouteEditor))
            .basket
            .current
            .address,
        'Salalah');
    expect(api.requests.last['to'], '17.01900, 54.08900');
    expect(api.requests.last['branch_pickup'], isFalse);
    expect(api.requests.last['branch'], isNull);
    expect(api.requests.last.containsKey('branch_id'), isFalse);
    expect(map.routeToBranch, isFalse);
  });

  testWidgets(
      'Pasted links set pickup first and use both pins in the rate request',
      (tester) async {
    final api = _Api();
    final loc = await _openPlanner(tester, api);
    OmanRouteMap map() => tester.widget(find.byType(OmanRouteMap));
    RouteEditor editor() => tester.widget(find.byType(RouteEditor));
    Future<void> paste(String coordinates) async {
      final hasPickup = map().hasPickup;
      await tester.tap(find.text(loc.tr('location_link')));
      await tester.pumpAndSettle();
      final dialog = find.byType(PickupPage);
      expect(tester.widget<PickupPage>(dialog).destination, hasPickup);
      final input =
          find.descendant(of: dialog, matching: find.byType(TextField));
      await tester.enterText(input, 'https://maps.google.com/?q=$coordinates');
      await tester.pumpAndSettle();
      expect(find.descendant(of: dialog, matching: find.byType(ListTile)),
          findsOneWidget);
      await tester.tap(find.text(loc.tr('confirm')));
      await tester.pumpAndSettle();
    }

    expect(editor().originSelected, isTrue);
    expect(find.text(loc.tr('home_pickup_hint')), findsOneWidget);
    await paste('23.57440,58.40954');
    expect(find.text(loc.tr('home_recipient_hint')), findsOneWidget);
    expect(map().hasPickup, isTrue);
    expect(map().fromPoint, const LatLng(23.57440, 58.40954));
    expect(map().hasDestination, isFalse);
    expect(editor().originSelected, isFalse);
    expect(api.posts, isEmpty);
    await paste('23.58456,58.42273');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(api.requests.single['from'], '23.57440, 58.40954');
    expect(api.requests.single['to'], '23.58456, 58.42273');
    expect(find.byType(RecipientFields), findsNothing);
  });

  testWidgets(
      'Map taps set pickup first and retry keeps recipient entry in checkout',
      (tester) async {
    final api = _Api();
    final loc = await _openPlanner(tester, api, size: const Size(390, 820));
    final tr = loc.tr;
    OmanRouteMap map() => tester.widget(find.byType(OmanRouteMap));
    final footer = find.byType(ReviewFooter);
    final next =
        find.descendant(of: footer, matching: find.byType(FilledButton));
    Future<void> settle() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
    }

    Future<void> press(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await settle();
    }

    void expectPlannerOnly() {
      expect(find.byType(RecipientFields), findsNothing);
      for (final field in [
        'detail_recipient',
        'checkout_recipient_phone',
        'detail_contents',
      ]) {
        expect(find.byKey(ValueKey(field)), findsNothing);
      }
    }

    expect(map().hasPickup, isFalse);
    expect(map().hasDestination, isFalse);
    expect(map().selectionMode, 'from');
    expectPlannerOnly();
    final center = tester.getCenter(find.byType(OmanRouteMap));
    // Tap the map itself so a misrouted first tap cannot pass this test.
    await tester.tapAt(center + const Offset(-48, -20));
    await settle();
    expect(map().hasPickup, isTrue);
    expect(map().hasDestination, isFalse);
    expect(map().selectionMode, 'to');
    final pickup = map().fromPoint;
    expect(api.posts, isEmpty);
    expect(find.byType(LiveRatesPanel), findsNothing);
    await tester.tapAt(center + const Offset(70, -34));
    // FlutterMap first waits for a possible double tap, then rates debounce.
    await tester.pump(const Duration(milliseconds: 350));
    await settle();
    expect(map().fromPoint, pickup);
    expect(map().hasDestination, isTrue);
    expect(map().toPoint, isNot(pickup));
    expect(
        api.requests.single['from'], NewShipmentController.coordinates(pickup));
    expect(api.requests.single['to'],
        NewShipmentController.coordinates(map().toPoint));
    expectPlannerOnly();
    expect(find.text(tr('no_live_rates')), findsOneWidget);
    expect(find.text(tr('choose_rate_for', params: {'n': '1'})), findsNothing);
    expect(find.text(tr('review_confirm')), findsNothing);
    expect(
        find.descendant(of: footer, matching: find.text(tr('refresh_rates'))),
        findsOneWidget);

    final preview = find.byKey(const ValueKey('open-order-preview'));
    expect(find.ancestor(of: preview, matching: find.byType(ExpansionTile)),
        findsNothing);
    await press(preview);
    expect(find.byType(OrderReview), findsOneWidget);
    expect(find.byType(CarrierPanel), findsOneWidget);
    expect(api.posts, [ApiEndpoints.quotes]);
    await tester.enterText(
        find.byType(TextFormField).first, 'Preview customer');
    await tester.pageBack();
    await settle();
    expectPlannerOnly();
    api.fail = true;
    await press(next);
    expect(find.text(tr('rates_failed_short')), findsOneWidget);
    expectPlannerOnly();

    api.fail = false;
    api.rows = [
      {'carrier': 'Sample', 'price_omr': '3.600', 'eta_hours': 8}
    ];
    await press(next);
    expect(find.text(tr('rate_unavailable')), findsOneWidget);
    expect(find.text(tr('review_confirm')), findsNothing);
    expect(find.text(tr('rates_empty_short')), findsOneWidget);
    expectPlannerOnly();
    api.rows = [
      {
        'carrier': 'Courier',
        'price_omr': '3.600',
        'eta_hours': 8,
        'service': 'standard',
        'carrier_id': 9,
        'pickup_fee_omr': '0.500',
      },
    ];
    await press(next);
    expect(api.posts, List.filled(4, ApiEndpoints.quotes));
    expect(api.requests.toString(), isNot(contains('Preview customer')));
    expectPlannerOnly();
    await press(find.text('Courier'));
    expectPlannerOnly();
    // Tapping a pin to edit must not invalidate a confirmed stop.
    map().onSelectionModeChanged!('from');
    await settle();
    expect(find.text(tr('review_confirm')), findsOneWidget);
    await press(next);
    expect(api.posts.last, ApiEndpoints.checkoutQuotes);
    expect(find.byType(RecipientFields), findsOneWidget);
    expect(find.text('Preview customer'), findsNothing);
    expect(api.requests.toString(), isNot(contains('Preview customer')));
    expect(find.byKey(const ValueKey('detail_recipient')), findsOneWidget);
    expect(
        find.byKey(const ValueKey('checkout_recipient_phone')), findsOneWidget);
    expect(find.byKey(const ValueKey('detail_contents')), findsOneWidget);
    expect(api.posts, isNot(contains(ApiEndpoints.shipments)));
  });

  testWidgets('Signed-in map review books the selected live rate without OTP',
      (tester) async {
    final api = _Api()
      ..rows = [
        {
          'carrier': 'Courier A',
          'carrier_id': 8,
          'service': 'vip',
          'price_omr': '4.000',
          'pickup_fee_omr': '0.500',
          'eta_hours': 8,
        },
        {
          'carrier': 'Courier B',
          'carrier_id': 9,
          'service': 'standard',
          'price_omr': '3.600',
          'pickup_fee_omr': '0.500',
          'points_per_shipment': 10,
          'eta_hours': 16,
        },
      ];
    final loc = await _openPlanner(tester, api);
    Future<void> press(String key) async {
      final button = find.text(loc.tr(key));
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    OmanRouteMap map() =>
        tester.widget<OmanRouteMap>(find.byType(OmanRouteMap));
    final review = find.text(loc.tr('review_confirm'));
    final next = find.descendant(
        of: find.byType(ReviewFooter), matching: find.byType(FilledButton));
    Future<void> nextStep(String label) async {
      expect(review, findsNothing);
      await tester.ensureVisible(next);
      await tester.pumpAndSettle();
      expect(
          find
              .descendant(of: next, matching: find.text(loc.tr(label)))
              .hitTestable(),
          findsOneWidget);
      await tester.tap(next);
      await tester.pumpAndSettle();
    }

    await nextStep('set_pickup');
    expect(find.byType(PickupPage), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Qurum');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Al Qurum, Bawshar'));
    await tester.pumpAndSettle();
    expect(map().fromPoint, const LatLng(23.613, 58.484));
    expect(map().hasDestination, isFalse);
    expect(find.byType(LiveRatesPanel), findsNothing);
    expect(api.posts, isEmpty);
    await nextStep('set_destination');
    expect(
        tester.widget<PickupPage>(find.byType(PickupPage)).destination, isTrue);
    expect(find.text(loc.tr('pickup_to')), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Niz');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nizwa'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(api.posts, [ApiEndpoints.quotes]);
    expect(api.requests.single['from'], '23.61300, 58.48400');
    expect(api.requests.single['to'], '22.93300, 57.53300');
    expect(find.byType(RecipientFields), findsNothing);
    expect(find.text(loc.tr('compare')), findsNothing);
    expect(find.byType(CarrierPanel), findsNothing);
    expect(find.text('Courier B').hitTestable(), findsOneWidget);
    Iterable<RateCard> cards() =>
        tester.widgetList<RateCard>(find.byType(RateCard));
    RateCard selected() => cards().singleWhere((card) => card.selected);
    expect(cards().first.cheapest, isTrue);
    expect(cards().last.fastest, isTrue);
    expect(cards().any((card) => card.selected), isFalse);
    await tester.tap(find.text('Courier B'));
    await tester.pumpAndSettle();
    expect(selected().quote.carrierId, 9);
    await tester.tap(find.widgetWithText(ChoiceChip, loc.tr('fastest')));
    await tester.pumpAndSettle();
    expect(cards().first.quote.carrierId, 8);
    expect(selected().quote.carrierId, 9);
    await tester.ensureVisible(find.text('Courier A'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Courier A'));
    await tester.pumpAndSettle();
    expect(selected().quote.carrierId, 8);
    expect(api.posts, [ApiEndpoints.quotes]);
    final plus = find.byTooltip(loc.tr('add_parcel'));
    await tester.ensureVisible(plus);
    await tester.pumpAndSettle();
    await tester.tap(plus);
    await tester.pump();
    expect(cards(), isEmpty);
    expect(find.text('4.000 OMR'), findsNothing);
    await tester.tap(find.byTooltip(loc.tr('remove_parcel')));
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(api.posts, [ApiEndpoints.quotes, ApiEndpoints.quotes]);
    expect(api.requests.last['orders'], 1);
    expect(cards().any((card) => card.selected), isFalse);
    expect(find.text(loc.tr('choose_rate_for', params: {'n': '1'})),
        findsOneWidget);
    await tester.tap(next);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Courier B'));
    await tester.pumpAndSettle();
    expect(review.hitTestable(), findsOneWidget);
    final footer = find.byType(ReviewFooter);
    expect(find.descendant(of: footer, matching: find.text('3.600 OMR')),
        findsOneWidget);
    expect(find.text('1 shipment · +10 points'), findsOneWidget);
    expect(find.text('incl. pickup fee 0.500'), findsOneWidget);
    // Changing the delivery point must retire the old quote.
    api.rows.last['price_omr'] = '3.500';
    map().onToChanged!(const LatLng(22.935, 57.536));
    await tester.pumpAndSettle();
    expect(review, findsNothing);
    expect(next.hitTestable(), findsOneWidget);
    expect(find.descendant(of: footer, matching: find.textContaining('OMR')),
        findsNothing);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(api.posts, List.filled(3, ApiEndpoints.quotes));
    await tester.tap(find.text('3.500 OMR'));
    await tester.pumpAndSettle();
    await press('review_confirm');
    expect(find.byType(OrderReview), findsNothing);
    expect(find.textContaining('Courier B'), findsNWidgets(2));
    expect(find.text(loc.tr('home_bawshar')), findsNothing);
    expect(find.text(loc.tr('demo_tag')), findsNothing);
    expect(find.text(loc.tr('simulation')), findsNothing);
    expect(api.posts.last, ApiEndpoints.checkoutQuotes);
    expect(find.text(loc.tr('rate_total_changed')), findsOneWidget);
    expect(find.text('3.600 OMR'), findsOneWidget);
    expect(find.text('Complete order').hitTestable(), findsOneWidget);
    final consent = find.text(loc.tr('accept_revised_terms'));
    expect(consent, findsOneWidget);
    await tester.ensureVisible(consent);
    await tester.pumpAndSettle();
    await tester.tap(consent);
    await tester.pumpAndSettle();
    await press('checkout_submit');
    expect(api.posts, isNot(contains(ApiEndpoints.shipments)));
    expect(find.text(loc.tr('required')).hitTestable(), findsWidgets);
    expect(find.byKey(const ValueKey('checkout_sender')), findsNothing);
    expect(find.byKey(const ValueKey('checkout_sender_phone')), findsNothing);
    for (final entry in {
      'detail_recipient': 'Saeed',
      'checkout_recipient_phone': '90000001',
      'detail_contents': 'Books',
    }.entries) {
      final field = find.byKey(ValueKey(entry.key));
      await tester.ensureVisible(field);
      await tester.enterText(field, entry.value);
      await tester.pump();
    }
    await press('checkout_submit');

    expect(api.posts, [
      ApiEndpoints.quotes,
      ApiEndpoints.quotes,
      ApiEndpoints.quotes,
      ApiEndpoints.checkoutQuotes,
      ApiEndpoints.shipments,
    ]);
    final booking = api.requests.last;
    expect(booking['quote_id'], _quoteId);
    expect(booking['payment_method'], 'cash');
    expect(api.requests.any((body) => body.containsKey('sender')), isFalse);
    expect(booking['origin'], {
      'address': 'Al Qurum, Bawshar',
      'latitude': 23.613,
      'longitude': 58.484,
    });
    final parcel = (booking['orders'] as List<dynamic>).single;
    expect(parcel['carrier_id'], 9);
    expect(parcel['service'], 'standard');
    expect(parcel['destination'], {
      'address': '22.93500, 57.53600',
      'latitude': 22.935,
      'longitude': 57.536,
    });
    expect(parcel['recipient'], {'name': 'Saeed', 'phone': '+96890000001'});
    expect(parcel['contents'], 'Books');
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text(loc.tr('checkout_pending')), findsOneWidget);
    expect(find.text(_batchId), findsOneWidget);
    await press('close');
    expect(review, findsNothing);
    expect(find.text(loc.tr('change_btn')).hitTestable(), findsOneWidget);
    expect(map().hasDestination, isFalse);
    await nextStep('set_pickup');
    expect(find.byType(PickupPage), findsOneWidget);
  });

  testWidgets(
      'Map edit replaces Nizwa and Back after timeout reuses the booking',
      (tester) async {
    final api = _Api()
      ..rows = [
        {
          'carrier': 'Courier',
          'carrier_id': 8,
          'service': 'standard',
          'price_omr': '3.600',
          'pickup_fee_omr': '0.500',
          'eta_hours': 8,
        }
      ];
    final loc = await _openPlanner(tester, api, size: const Size(390, 820));
    final footer = find.descendant(
        of: find.byType(ReviewFooter), matching: find.byType(FilledButton));
    Future<void> tap(Finder button) async {
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    Future<void> press(String key) => tap(find.text(loc.tr(key)));
    Future<void> enter(String key, String value) async {
      final field = find.byKey(ValueKey(key));
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
      await tester.pump();
    }

    Future<void> chooseRate() async {
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      await tap(find.text('Courier'));
      await press('review_confirm');
    }

    await press('change_btn');
    await tester.enterText(find.byType(TextField), 'Qurum');
    await tester.pumpAndSettle();
    await tap(find.text('Al Qurum, Bawshar'));
    await tap(footer);
    await tap(find.text('Nizwa'));
    await chooseRate();
    expect(api.requests.last['orders'][0]['destination'], {
      'address': 'Nizwa',
      'latitude': 22.933,
      'longitude': 57.533,
    });
    await enter('detail_recipient', 'Salim');
    await enter('checkout_recipient_phone', '+968 9123 4567');
    await enter('detail_contents', 'Books');
    expect(find.text('91234567'), findsOneWidget);
    tester.view.viewInsets = const FakeViewPadding(bottom: 310);
    await tester.pumpAndSettle();
    expect(find.text(loc.tr('checkout_submit')).hitTestable(), findsOneWidget);
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    await press('edit_delivery');
    expect(find.byKey(const ValueKey('checkout_destination')), findsNothing);
    expect(find.byKey(const ValueKey('checkout_destination_details')),
        findsNothing);
    await tap(find.text(loc.tr('change_pin')).last);
    await press('search_by_name');
    await tap(find.text('Salalah'));
    expect(find.text(loc.tr('review_confirm')), findsNothing);
    await chooseRate();
    expect(api.requests.last['orders'][0]['destination'], {
      'address': 'Salalah',
      'latitude': 17.019,
      'longitude': 54.089,
    });
    expect(find.text('Salim'), findsOneWidget);
    expect(find.text('91234567'), findsOneWidget);
    expect(find.text('Books'), findsOneWidget);

    api.timeout = true;
    await press('checkout_submit');
    expect(find.text(loc.tr('checkout_retry')), findsOneWidget);
    final original = api.requests.last;
    expect(original['client_request_id'], 'booking-$_quoteId');
    expect(original['orders'][0]['recipient']['phone'], '+96891234567');
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text(loc.tr('review_confirm')), findsNothing);
    expect(find.text(loc.tr('booking_history')), findsOneWidget);
    expect(find.byType(LiveRatesPanel), findsNothing);
    final attempts = api.requests.length;
    await press('resume_checkout');
    expect(api.requests, hasLength(attempts));
    expect(find.text('Salim'), findsOneWidget);
    expect(find.text('91234567'), findsOneWidget);
    expect(find.text('Books'), findsOneWidget);
    expect(find.text(loc.tr('edit_delivery')), findsNothing);
    expect(find.text(loc.tr('checkout_submit')), findsNothing);
    api.timeout = false;
    await press('retry');
    expect(api.posts.last, ApiEndpoints.shipments);
    expect(api.requests.last, same(original));
    expect(
        api.posts.where((p) => p == ApiEndpoints.checkoutQuotes), hasLength(2));
    expect(find.text(_batchId), findsOneWidget);
    await press('close');
    expect(find.text(loc.tr('resume_checkout')), findsNothing);
    expect(
        tester.widget<OmanRouteMap>(find.byType(OmanRouteMap)).hasDestination,
        isFalse);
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
      // No disclosure control or separate sheet is needed to see these.
      expect(find.byKey(const ValueKey('planner-tools')), findsNothing);
      expect(find.byType(ExpansionTile), findsNothing);
      // On phones tracking and the route editor lead the scrollable sheet.
      await tester.ensureVisible(find.text(loc.tr('rate_now')));
      await tester.pumpAndSettle();
      expect(find.text(loc.tr('rate_now')).hitTestable(), findsOneWidget);
      expect(find.byType(TrackingField), findsOneWidget);
      expect(find.byType(RewardsCard), findsOneWidget);
      expect(find.byType(ShippingGuide), findsOneWidget);
      expect(find.byType(ShipmentAnnouncements), findsOneWidget);
      expect(find.text(loc.tr('home_kindness_title')), findsOneWidget);
      expect(find.byKey(const ValueKey('planner-merchant')), findsNothing);
      expect(tester.getTopLeft(find.byType(TrackingField)).dy,
          lessThan(tester.getTopLeft(find.byType(RouteEditor)).dy));
      Future<void> press(String key) async {
        final button = find.text(loc.tr(key));
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      Future<void> choose(LatLng point) async {
        tester
            .widget<OmanRouteMap>(find.byType(OmanRouteMap))
            .onToChanged!(point);
        await tester.pumpAndSettle();
      }

      final tracking = find.descendant(
          of: find.byType(TrackingField), matching: find.byType(TextField));
      await tester.enterText(tracking, 'MSR-2612');
      final map = tester.widget<OmanRouteMap>(find.byType(OmanRouteMap));
      expect(map.hasPickup, isFalse);
      expect(map.selectionMode, 'from');
      map.onFromChanged!(const LatLng(23.556, 58.405));
      await tester.pumpAndSettle();
      expect(find.byType(LiveRatesPanel), findsNothing);
      expect(api.requests, isEmpty);
      await choose(const LatLng(23.613, 58.484));
      expect(find.text('MSR-2612'), findsOneWidget);
      expect(find.byType(RewardsCard), findsOneWidget);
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
        'rate_check': true,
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

      // With an explicit pickup only identified services are actionable.
      expect(find.text(loc.tr('choose_live_pickup')), findsNothing);
      Iterable<RateCard> liveCards() =>
          tester.widgetList<RateCard>(find.descendant(
              of: find.byType(LiveRatesPanel),
              matching: find.byType(RateCard)));
      final unavailable =
          liveCards().singleWhere((card) => card.quote.carrier == 'Courier A');
      expect(unavailable.onTap, isNull);
      expect(
          liveCards().where((card) => card.onTap != null).single.quote.carrier,
          'Courier B');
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
