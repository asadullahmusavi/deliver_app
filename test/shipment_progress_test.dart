import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/theme/app_theme.dart';
import 'package:delivery_portal/features/shipments/data/sample_shipments_repository.dart';
import 'package:delivery_portal/features/shipments/data/shipment_dto.dart';
import 'package:delivery_portal/features/shipments/presentation/shipment_detail_sheet.dart';
import 'package:delivery_portal/features/shipments/presentation/shipment_progress.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

const _tracking = 'MSR-1234567890123456789012345678901234567890';
const _contents = 'كتب مدرسية وأدوات مكتبية ودفاتر ومستلزمات الرسم والقرطاسية';
final _checks = find.descendant(
    of: find.byType(ShipmentProgress),
    matching: find.byIcon(Icons.check_rounded));
const _delivered = [
  'delivered',
  'ready_at_branch',
  'in_transit',
  'picked_up',
  'created'
];

Future<AppLocaleController> _showDetails(
  WidgetTester tester, {
  required String status,
  required List<String> history,
  String language = 'en',
}) async {
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final loc = AppLocaleController();
  addTearDown(loc.dispose);
  await tester.runAsync(() => loc.load(Locale(language)));
  final shipment = ShipmentDto.fromJson({
    'tracking_number': _tracking,
    'status_key': status,
    'from_city': 'مسقط، الخوير، بالقرب من المدخل الرئيسي للمبنى',
    'to_city': 'صلالة، شارع السلطان قابوس، مبنى الخدمات اللوجستية',
    'pickup_branch': 'فرع الاستلام الرئيسي للخدمات السريعة في محافظة ظفار',
    'recipient': 'سالم بن عبدالله بن أحمد بن سعيد البلوشي',
    'carrier': 'شركة الشحن والتوصيل السريع في سلطنة عمان',
    'price_omr': '1234.567',
    'date_label': '23 Dec 2026',
    'contents': _contents,
    'history': [
      for (final (i, key) in history.indexed)
        {
          'status_key': key,
          'occurred_at': DateTime.utc(2026, 12, 25, 16 - i).toIso8601String(),
        },
    ],
  });
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('en'), Locale('ar')],
    locale: loc.locale,
    home: Scaffold(body: ShipmentDetailSheet(shipment: shipment, loc: loc)),
  ));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  return loc;
}

void main() {
  testWidgets('A delivered Arabic shipment keeps all five checks at 320px',
      (tester) async {
    final loc = await _showDetails(tester,
        language: 'ar', status: 'delivered', history: _delivered);
    final context = tester.element(find.byType(ShipmentDetailSheet));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(find.text(_tracking), findsOneWidget);
    expect(find.text(_contents), findsOneWidget);
    for (final key in _delivered) {
      expect(find.text(loc.tr(key)), findsWidgets);
    }
    final date = tester.widget<Text>(find.text('23 Dec 2026'));
    expect(date.textDirection, TextDirection.ltr);
    expect(_checks, findsNWidgets(5));
    final column = tester.getCenter(_checks.first).dx;
    expect(column, greaterThan(260));
    for (var i = 1; i < 5; i++) {
      expect(tester.getCenter(_checks.at(i)).dx, closeTo(column, .1));
    }
    expect(find.byIcon(Icons.radio_button_checked), findsNothing);
    await tester.ensureVisible(find.text(loc.tr('created')).last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('A cancellation shows only events that were recorded',
      (tester) async {
    final loc = await _showDetails(tester,
        status: 'cancelled', history: ['cancelled', 'created']);
    expect(find.text(loc.tr('cancelled')), findsWidgets);
    expect(find.text(loc.tr('created')), findsOneWidget);
    for (final key in [
      'picked_up',
      'in_transit',
      'ready_at_branch',
      'delivered'
    ]) {
      expect(find.text(loc.tr(key)), findsNothing);
    }
    expect(_checks, findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsWidgets);
  });

  testWidgets('Only reached stages in a sample shipment get checks',
      (tester) async {
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    final sample = SampleShipmentsRepository.samples.first;
    await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: ShipmentProgress(sample, loc))));
    expect(_checks, findsNWidgets(sample.stepIndex + 1));
    expect(find.text(loc.tr('step_delivered')), findsOneWidget);
  });

  testWidgets('An empty live history never synthesizes successful stages',
      (tester) async {
    final loc = await _showDetails(tester, status: 'in_transit', history: []);
    expect(find.text(loc.tr('shipment_history_empty')), findsOneWidget);
    expect(find.text(loc.tr('in_transit')), findsOneWidget);
    for (final key in [
      'created',
      'picked_up',
      'ready_at_branch',
      'delivered'
    ]) {
      expect(find.text(loc.tr(key)), findsNothing);
    }
    expect(find.byIcon(Icons.check_rounded), findsNothing);
  });
}
