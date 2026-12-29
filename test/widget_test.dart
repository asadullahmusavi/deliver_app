import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/response_list.dart';
import 'package:delivery_portal/core/theme/app_theme.dart';
import 'package:delivery_portal/core/utils/load_state.dart';
import 'package:delivery_portal/features/branches/data/branches_repository_impl.dart';
import 'package:delivery_portal/features/new_shipment/domain/carrier_quote.dart';
import 'package:delivery_portal/features/new_shipment/domain/order_draft.dart';
import 'package:delivery_portal/features/new_shipment/presentation/carrier_panel.dart';
import 'package:delivery_portal/features/new_shipment/presentation/demo_payment.dart';
import 'package:delivery_portal/features/new_shipment/presentation/new_shipment_screen.dart';
import 'package:delivery_portal/features/new_shipment/presentation/order_review.dart';
import 'package:delivery_portal/features/new_shipment/presentation/place_picker.dart';
import 'package:delivery_portal/features/new_shipment/presentation/planner_layout.dart';
import 'package:delivery_portal/features/new_shipment/presentation/route_editor.dart';
import 'package:delivery_portal/features/new_shipment/presentation/shipment_announcements.dart';
import 'package:delivery_portal/features/shipments/data/sample_shipments_repository.dart';
import 'package:delivery_portal/features/shipments/data/shipment_dto.dart';
import 'package:delivery_portal/features/shipments/domain/shipment_entity.dart';
import 'package:delivery_portal/features/shipments/domain/shipments_repository.dart';
import 'package:delivery_portal/features/shipments/presentation/shipments_controller.dart';
import 'package:delivery_portal/features/shipments/presentation/shipments_screen.dart';
import 'package:delivery_portal/shared/widgets/oman_route_map.dart';
import 'package:delivery_portal/shell/floating_dock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

class _PreviewApi extends Fake implements ApiClient {}

class _Repository implements ShipmentsRepository {
  @override
  Future<List<ShipmentEntity>> fetchShipments() async => [];

  @override
  Future<ShipmentEntity?> trackShipment(String trackingNumber) async {
    if (trackingNumber == 'bad') throw const FormatException();
    return ShipmentDto.fromJson({'tracking_number': trackingNumber});
  }
}

void main() {
  for (final code in ['en', 'ar']) {
    testWidgets(
        'Shipment announcements rotate and open the visible action in $code',
        (tester) async {
      final loc = AppLocaleController();
      await tester.runAsync(() => loc.load(Locale(code)));
      final opened = <Announcement>[];
      Widget app(double width, {bool reduced = false}) => MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
              body: MediaQuery(
                  data: MediaQueryData(
                      size: Size(width, 800), disableAnimations: reduced),
                  child: Directionality(
                      textDirection: loc.textDirection,
                      child: SizedBox(
                          width: width,
                          child: ShipmentAnnouncements(loc, opened.add))))));
      await tester.pumpWidget(app(320));
      expect(find.text(loc.tr(Announcement.start.title)), findsOneWidget);
      await tester.pump(const Duration(seconds: 8));
      expect(find.text(loc.tr(Announcement.charity.title)), findsOneWidget);
      await tester.pumpWidget(app(390, reduced: true));
      await tester.pump(const Duration(seconds: 10));
      for (final item in [...Announcement.values.skip(1), Announcement.start]) {
        expect(find.text(loc.tr(item.title)), findsOneWidget);
        await tester.tap(find.byType(FilledButton));
        expect(opened.last, item);
        await tester.tap(find.bySemanticsLabel(loc.tr('notice_next')));
        await tester.pump();
      }
      await tester.pumpWidget(app(560, reduced: true));
      await tester.fling(find.byType(ShipmentAnnouncements),
          Offset(code == 'ar' ? 160 : -160, 0), 600);
      await tester.pumpAndSettle();
      expect(find.text(loc.tr(Announcement.merchant.title)), findsOneWidget);
    });
  }

  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Both themes use the bundled Arabic and Latin typeface',
      (tester) async {
    await tester.runAsync(() async {
      final loader = FontLoader('Vazirmatn')
        ..addFont(rootBundle.load('assets/fonts/Vazirmatn.ttf'));
      await loader.load();
    });
    for (final theme in [AppTheme.light(), AppTheme.assistant()]) {
      expect(theme.textTheme.bodyMedium?.fontFamily, 'Vazirmatn');
      expect(theme.textTheme.titleLarge?.fontFamily, 'Vazirmatn');
      expect(theme.textTheme.labelLarge?.fontFamily, 'Vazirmatn');
    }
  });

  test('Basket charges one pickup fee and preserves separate selections', () {
    final basket = DemoBasket();
    basket.current.carrier = 'Wasalli';
    expect(basket.total, 2600);
    basket.add();
    basket.donation = true;
    expect(basket.total, 4400);
    expect(basket.byCarrier, {'Wasalli': 2100, 'Daleeli': 1700});
    basket.remove(1);
    expect(basket.current.carrier, 'Wasalli');
  });

  test('Location links require supported coordinates', () {
    expect(Place.parse('https://maps.example/?q=23.61%2C58.48')?.point.latitude,
        23.61);
    expect(Place.parse('0,0'), isNull);
  });

  testWidgets('Order review rejects missing recipient information',
      (tester) async {
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('en')));
    await tester.pumpWidget(
        MaterialApp(home: OrderReview(loc, DemoBasket(), 'Bawshar')));
    expect(find.text(loc.tr('cash')), findsOneWidget);
    expect(find.byIcon(Icons.credit_card), findsNothing);
    expect(find.text(loc.tr('cod')), findsOneWidget);
    expect(find.text(loc.tr('credit')), findsOneWidget);
    await tester.tap(find.textContaining(loc.tr('finish_demo')));
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  for (final code in ['en', 'ar']) {
    testWidgets('Cash preview closes directly and confirms no booking in $code',
        (tester) async {
      final loc = AppLocaleController();
      addTearDown(loc.dispose);
      await tester.runAsync(() => loc.load(Locale(code)));
      final api = _PreviewApi();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize =
          code == 'ar' ? const Size(390, 820) : const Size(1280, 840);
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
            branches: BranchesRepositoryImpl(api, demo: true),
            shipments: _Repository(),
            openBranches: () {},
            openAi: () {},
          ),
        ),
      ));
      await tester.pumpAndSettle();
      OmanRouteMap map() => tester.widget(find.byType(OmanRouteMap));
      expect(map().selectionMode, 'from');
      expect(map().hasPickup, isFalse);
      map().onFromChanged!(const LatLng(23.556, 58.405));
      await tester.pumpAndSettle();
      expect(map().selectionMode, 'to');
      expect(map().hasPickup, isTrue);
      map().onToChanged!(const LatLng(23.613, 58.484));
      await tester.pumpAndSettle();
      await tester.tap(find.text(loc.tr('review_confirm')));
      await tester.pumpAndSettle();
      expect(find.byType(DemoPayment), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      expect(find.text(loc.tr('simulation')), findsOneWidget);
      expect(find.text(loc.tr('finish_demo')), findsOneWidget);
      expect(find.text('2.200 OMR'), findsOneWidget);
      final fields = find.byType(TextFormField);
      expect(fields, findsNWidgets(3));
      await tester.enterText(fields.at(0), 'Saeed');
      await tester.enterText(fields.at(1), '90000001');
      await tester.enterText(fields.at(2), 'Books');
      final donation = find.widgetWithText(SwitchListTile, loc.tr('donation'));
      await tester.ensureVisible(donation);
      await tester.pumpAndSettle();
      await tester.tap(donation);
      await tester.pumpAndSettle();
      expect(find.text('2.300 OMR'), findsOneWidget);
      await tester.tap(find.text(loc.tr('finish_demo')));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(find.byType(OrderReview), findsNothing);
      expect(find.byType(NewShipmentScreen), findsOneWidget);
      expect(find.text(loc.tr('demo_done')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Compact Arabic navigation selects the shipments tab',
      (tester) async {
    final loc = AppLocaleController();
    await tester.runAsync(() => loc.load(const Locale('ar')));
    int selected = 0;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Directionality(
      textDirection: loc.textDirection,
      child: SizedBox(
          width: 320, child: FloatingDock(loc, 0, (i) => selected = i)),
    ))));
    await tester.tap(find.text(loc.tr('nav_all_shipments')));
    expect(selected, 2);
    expect(tester.takeException(), isNull);
  });

  // Use a local map surface to test the panel without requesting tiles or routes.
  for (final size in const [
    Size(320, 640),
    Size(390, 844),
    Size(1366, 820),
    Size(844, 390)
  ]) {
    testWidgets('Planner actions fit and stay reachable at $size',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final loc = AppLocaleController();
      final arabic = size.width == 320 || size.width == 844;
      await tester.runAsync(() => loc.load(Locale(arabic ? 'ar' : 'en')));
      final basket = DemoBasket();
      bool picked = false;
      await tester.pumpWidget(MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Directionality(
                textDirection: loc.textDirection,
                child: PlannerLayout(
                  map: (_) => const ColoredBox(color: Colors.blueGrey),
                  expanded: false,
                  onExpand: (_) {},
                  footer: ReviewBar(loc, basket, false, () {}),
                  content: (_) => SingleChildScrollView(
                      child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(children: [
                      RouteEditor(
                          loc: loc,
                          pickup: loc.tr('home_bawshar'),
                          basket: basket,
                          originSelected: false,
                          edit: (_) {},
                          pick: (_) => picked = true,
                          onMap: () {},
                          add: () {},
                          remove: (_) {},
                          choose: (_) {}),
                      CarrierPanel(loc, basket.current, (_) {}, (_) {}),
                    ]),
                  )),
                )),
          )));
      final search = find.text(loc.tr('search_by_name'));
      await tester.ensureVisible(search);
      await tester.pumpAndSettle();
      await tester.tap(search);
      expect(picked, isTrue);
      expect(tester.takeException(), isNull);
    });
  }

  test('Disposed requests finish without notifying dead screens', () async {
    final state = LoadState<int>();
    final request = state.run(() async => 42);
    state.dispose();
    await request;
    expect(state.busy, isFalse);
  });

  test('Failed tracking clears the previous result', () async {
    final controller = ShipmentsController(_Repository());
    addTearDown(controller.dispose);
    await controller.track('  ok ');
    expect(controller.tracking.data?.trackingNumber, 'ok');
    await controller.track('bad');
    expect(controller.tracking.data, isNull);
    expect(controller.tracking.failed, isTrue);
    expect(controller.tracking.busy, isFalse);
  });

  test('Terminal statuses, numeric payment flags and step fallback', () {
    final item =
        ShipmentDto.fromJson({'paid_by_sender': 1, 'status': 'Delivered'});
    expect(item.paidBySender, isTrue);
    expect(item.stepIndex, 4);
    expect(item.isInProgress, isFalse);
    expect(ShipmentDto.fromJson({'status': 'cancelled'}).isInProgress, isFalse);
  });

  test('Nested empty lists stay empty and malformed lists fail', () {
    expect(
        responseList({
          'data': {'items': []}
        }, 'shipments'),
        isEmpty);
    expect(
        () => responseList({'error': 'offline'}, 'shipments'), throwsException);
  });

  test('Time sorting uses numeric hours and invalid quotes are rejected', () {
    final quotes = [
      const CarrierQuote('A', 2, 24),
      const CarrierQuote('B', 3, 8),
    ]..sort(CarrierQuote.byTime);
    expect(quotes.first.carrier, 'B');
    expect(
        () => CarrierQuote.fromJson({'carrier': 'A'}), throwsFormatException);
  });

  testWidgets('English and Arabic assets resolve named placeholders',
      (tester) async {
    final loc = AppLocaleController();
    await tester.runAsync(() => loc.load(const Locale('en')));
    expect(
        loc.tr('branches_matching',
            params: const {'companies': '2', 'branches': '5'}),
        '2 companies · 5 branches matching');
    await tester.runAsync(() => loc.load(const Locale('ar')));
    expect(loc.tr('sub_brand'), 'مسار');
    expect(loc.textDirection, TextDirection.rtl);
  });

  testWidgets('Demo tracking shows sample detail fields on a compact screen',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final loc = AppLocaleController();
    await tester.runAsync(() => loc.load(const Locale('en')));
    await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
            body: ShipmentsScreen(
          repository: const SampleShipmentsRepository(),
          loc: loc,
          onNew: () {},
        ))));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'msr26124710');
    await tester.tap(find.text('Track'));
    await tester.pumpAndSettle();
    expect(find.text('Tariq Al Hinai'), findsOneWidget);
    expect(find.text('2.250 OMR'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
