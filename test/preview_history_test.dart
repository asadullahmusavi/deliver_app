import 'package:delivery_portal/core/config/env.dart';
import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/theme/app_theme.dart';
import 'package:delivery_portal/features/shipments/data/sample_shipments_repository.dart';
import 'package:delivery_portal/features/shipments/data/shipment_dto.dart';
import 'package:delivery_portal/features/shipments/data/shipments_api.dart';
import 'package:delivery_portal/features/shipments/data/shipments_repository_impl.dart';
import 'package:delivery_portal/features/shipments/domain/shipment_entity.dart';
import 'package:delivery_portal/features/shipments/presentation/sample_shipment_history.dart';
import 'package:delivery_portal/features/shipments/presentation/shipment_detail_sheet.dart';
import 'package:delivery_portal/features/shipments/presentation/shipments_controller.dart';
import 'package:delivery_portal/features/shipments/presentation/shipments_screen.dart';
import 'package:delivery_portal/shared/widgets/preview_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _EmptyApi extends Fake implements ShipmentsApi {
  String? tracked;

  @override
  Future<({List<ShipmentEntity> items, int? cursor, Map<String, int>? totals})>
      page([int? before]) async =>
          (items: const <ShipmentEntity>[], cursor: null, totals: null);

  @override
  Future<List<ShipmentEntity>> fetchShipments() async => [];

  @override
  Future<ShipmentEntity?> trackShipment(String trackingNumber) async {
    tracked = trackingNumber;
    return null;
  }
}

void main() {
  test('Empty live results and tracking misses stay independent of samples',
      () async {
    final api = _EmptyApi();
    final live = ShipmentsRepositoryImpl(api);
    const sample = SampleShipmentsRepository();
    expect(await live.fetchShipments(), isEmpty);
    expect(await live.trackShipment(' msr-2612-4710 '), isNull);
    expect(api.tracked, 'MSR-2612-4710');
    expect((await sample.trackShipment('msr26124710'))?.isSample, isTrue);
    expect(ShipmentDto.fromJson({'price_omr': '0.000'}).priceOmr, 0);
  });

  testWidgets('Missing shipment fields are not replaced by guessed values',
      (tester) async {
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('en')));
    final row = ShipmentDto.fromJson({
      'tracking_number': 'ACCOUNT-1',
      'from_city': null,
      'carrier': null,
      'to_city': 'Muscat',
      'price_omr': null,
      'paid_by_sender': null,
    });
    expect(row.isSample, isFalse);
    expect(row.carrier, isEmpty);
    expect(row.priceOmr, isNull);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ListView(children: [
          ShipmentCard(item: row, loc: loc, onTap: () {}),
          ShipmentDetailSheet(shipment: row, loc: loc),
        ]),
      ),
    ));
    expect(find.text('Muscat'), findsNWidgets(2));
    expect(find.text(loc.tr('sent')), findsOneWidget);
    expect(find.text(loc.tr('detail_price')), findsNothing);
    expect(find.text(loc.tr('paid_by_sender')), findsNothing);
    expect(find.byType(PreviewBadge), findsNothing);
  });

  for (final locale in ['en', 'ar']) {
    testWidgets('Sample history is opt-in and follows the tab in $locale',
        (tester) async {
      tester.view.physicalSize = const Size(320, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final loc = AppLocaleController();
      addTearDown(loc.dispose);
      await tester.runAsync(() => loc.load(Locale(locale)));
      Widget view(ShipmentTabFilter tab) => MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: Directionality(
                textDirection: loc.textDirection,
                child: ListView(children: [SampleShipmentHistory(loc, tab: tab)]),
              ),
            ),
          );
      await tester.pumpWidget(view(ShipmentTabFilter.received));
      expect(find.byType(ShipmentCard), findsNothing);
      await tester.tap(find.text(loc.tr('sample_shipments')));
      await tester.pumpAndSettle();
      expect(find.byType(ShipmentCard), findsOneWidget);
      expect(find.text(loc.tr('demo_tag')), findsOneWidget);
      await tester.tap(find.text('MSR-2612-4688'));
      await tester.pumpAndSettle();
      expect(find.text('Nadia Al Lawati'), findsOneWidget);
      expect(find.text(loc.tr('demo_badge')), findsOneWidget);
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      await tester.pumpWidget(view(ShipmentTabFilter.sent));
      await tester.pumpAndSettle();
      expect(find.byType(ShipmentCard), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('An empty account offers samples without changing its counts',
      (tester) async {
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('en')));
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: ShipmentsScreen(
          repository: ShipmentsRepositoryImpl(_EmptyApi()),
          loc: loc,
          onNew: () {},
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text(loc.tr('empty')), findsOneWidget);
    final preview = find.byType(SampleShipmentHistory);
    await tester.ensureVisible(preview);
    await tester.pumpAndSettle();
    await tester.tap(find.text(loc.tr('sample_shipments')));
    await tester.pumpAndSettle();
    expect(find.byType(ShipmentCard), findsNWidgets(3));
    expect(find.text('0'), findsNWidgets(4));
  }, skip: AppEnv.demo);
}
