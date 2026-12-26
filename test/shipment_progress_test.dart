import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/theme/app_theme.dart';
import 'package:delivery_portal/features/shipments/data/sample_shipments_repository.dart';
import 'package:delivery_portal/features/shipments/data/shipment_dto.dart';
import 'package:delivery_portal/features/shipments/presentation/shipment_detail_sheet.dart';
import 'package:delivery_portal/features/shipments/domain/shipment_timeline.dart';
import 'package:delivery_portal/features/shipments/presentation/shipment_progress.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

const _tracking = 'MSR-1234567890123456789012345678901234567890';
const _contents = 'كتب مدرسية وأدوات مكتبية ودفاتر ومستلزمات الرسم والقرطاسية';
final _progress = find.byType(ShipmentProgress);
Finder _inHistory(String label) =>
    find.descendant(of: _progress, matching: find.text(label));
final _markers = find.descendant(
    of: _progress,
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is Container &&
          [12.0, 14.0].contains(widget.constraints?.maxWidth) &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).shape == BoxShape.circle,
    ));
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
  testWidgets('Pickup matches the five stages with a ring and one future dot',
      (tester) async {
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('en')));
    final sample = SampleShipmentsRepository.samples[1];
    await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
            body: SizedBox(width: 364, child: ShipmentProgress(sample, loc)))));
    expect(_markers, findsNWidgets(5));
    final labels = [
      'Order created',
      'Picked up from sender',
      'In transit',
      'Arrived at branch — ready for pickup',
      'Current status',
      'Delivered'
    ];
    var y = -1.0;
    for (final label in labels) {
      final next = tester.getTopLeft(_inHistory(label)).dy;
      expect(next, greaterThan(y));
      y = next;
    }
    for (int i = 0; i < 5; i++) {
      final dot = tester.widget<Container>(_markers.at(i));
      final style = dot.decoration! as BoxDecoration;
      if (i == 3) {
        expect(style.color, Colors.white);
        expect(style.border!.top.color, const Color(0xFF3B82F6));
      } else {
        expect(style.color,
            i < 3 ? const Color(0xFF3B82F6) : const Color(0xFFD1D5DB));
      }
    }
  });

  testWidgets('Arabic at 320px keeps five dots aligned and dates accessible',
      (tester) async {
    final loc = await _showDetails(tester,
        language: 'ar', status: 'delivered', history: _delivered);
    final context = tester.element(find.byType(ShipmentDetailSheet));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(find.text(_tracking), findsOneWidget);
    expect(find.text(_contents), findsOneWidget);
    final date = tester.widget<Text>(find.text('23 Dec 2026'));
    expect(date.textDirection, TextDirection.ltr);
    expect(_markers, findsNWidgets(5));
    final column = tester.getCenter(_markers.first).dx;
    expect(column, greaterThan(260));
    for (var i = 1; i < 5; i++) {
      expect(tester.getCenter(_markers.at(i)).dx, closeTo(column, .1));
    }
    expect(_inHistory(loc.tr('current_status')), findsOneWidget);
    expect(tester.getTopLeft(_inHistory(loc.tr('step_created'))).dy,
        lessThan(tester.getTopLeft(_inHistory(loc.tr('step_delivered'))).dy));
    final times =
        find.descendant(of: _progress, matching: find.textContaining(' · '));
    expect(times, findsNothing);
    final toggle = find.byTooltip(loc.tr('shipment_times'));
    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(times, findsNWidgets(5));
    await tester.tap(find.byTooltip(loc.tr('shipment_hide_times')));
    await tester.pumpAndSettle();
    expect(times, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('A cancellation ends the timeline without a future delivery',
      (tester) async {
    final loc = await _showDetails(tester,
        status: 'cancelled', history: ['cancelled', 'created']);
    expect(_inHistory(loc.tr('cancelled')), findsOneWidget);
    expect(_inHistory(loc.tr('step_created')), findsOneWidget);
    expect(_markers, findsNWidgets(2));
    expect(_inHistory(loc.tr('step_delivered')), findsNothing);
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
  });

  testWidgets('An empty live history never synthesizes successful stages',
      (tester) async {
    final loc = await _showDetails(tester, status: 'in_transit', history: []);
    expect(find.text(loc.tr('shipment_history_empty')), findsOneWidget);
    expect(find.text(loc.tr('in_transit')), findsOneWidget);
    expect(_markers, findsNothing);
    expect(find.byTooltip(loc.tr('shipment_times')), findsNothing);
  });

  ShipmentTimeline timeline(String status, List<String> newestFirst,
          {bool branch = false}) =>
      ShipmentTimeline.forShipment(ShipmentDto.fromJson({
        'tracking_number': 'DEMO-1-44',
        'status_key': status,
        if (branch) 'pickup_branch': 'Muscat',
        'history': [
          for (final key in newestFirst) {'status_key': key}
        ],
      }));

  test('A live branch pickup matches the preview without inventing timestamps',
      () {
    final result =
        timeline('ready_at_branch', _delivered.sublist(1), branch: true);
    expect(result.currentIndex, 3);
    expect(result.events.map((e) => e.statusKey), _delivered.reversed);
    expect(result.events.last.occurredAt, isNull);
  });

  test('A home delivery preserves distinct attempts and skips branch pickup',
      () {
    final result = timeline('in_transit', [
      'out_for_delivery',
      'customer_not_answer',
      'out_for_delivery',
      'created'
    ]);
    expect(result.currentIndex, 3);
    expect(result.events.map((e) => e.statusKey), [
      'created',
      'out_for_delivery',
      'customer_not_answer',
      'out_for_delivery',
      'delivered'
    ]);
    final assigned =
        timeline('assigned_to_driver', ['assigned_to_driver', 'created']);
    expect(assigned.currentIndex, 1);
    expect(assigned.events.map((e) => e.statusKey), [
      'created',
      'assigned_to_driver',
      'picked_up',
      'in_transit',
      'delivered'
    ]);
  });

  test('Status changes ahead of history never imply a successful delivery', () {
    for (final key in ['cancelled', 'failed', 'returned', 'unknown']) {
      final result = timeline(key, ['created']);
      expect(result.currentIndex, 1);
      expect(result.events.map((e) => e.statusKey), ['created', key]);
      expect(result.events.last.occurredAt, isNull);
    }
  });

  test('Masar projects only the steps for the booked delivery method', () {
    for (final branch in [false, true]) {
      final history = [
        'in_transit',
        'picked_up',
        'assigned_to_driver',
        'created'
      ];
      final item = ShipmentDto.fromJson({
        'tracking_number': 'T000000000000415',
        'delivery_method': branch ? 'branch_pickup' : 'home_delivery',
        'status_key': history.first,
        'history': [
          for (final key in history) {'status_key': key}
        ],
      });
      final progress = ShipmentTimeline.forShipment(item);
      expect(progress.currentIndex, 3);
      expect(progress.events.map((e) => e.statusKey), [
        ...history.reversed,
        if (branch)
          'ready_at_branch'
        else ...['out_for_delivery', 'driver_delivered'],
        'delivered',
      ]);
    }
  });

  testWidgets('Reported handover stays active while confirmation is pending',
      (tester) async {
    final loc =
        await _showDetails(tester, status: 'driver_delivered', history: [
      'driver_delivered',
      'out_for_delivery',
      'in_transit',
      'picked_up',
      'assigned_to_driver',
      'created'
    ]);
    expect(_inHistory(loc.tr('driver_delivered')), findsOneWidget);
    expect(_inHistory(loc.tr('step_arrived_branch')), findsNothing);
    expect(_inHistory(loc.tr('step_delivered')), findsOneWidget);
    expect(_markers, findsNWidgets(7));
    final result = timeline('driver_delivered', ['driver_delivered']);
    expect(result.currentIndex, 0);
    expect(result.events.last.occurredAt, isNull);
  });
}
