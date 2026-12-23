import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/theme/app_theme.dart';
import 'package:delivery_portal/features/new_shipment/presentation/demo_planner.dart';
import 'package:delivery_portal/features/new_shipment/presentation/route_editor.dart';
import 'package:delivery_portal/features/new_shipment/presentation/shipping_guide.dart';
import 'package:delivery_portal/features/new_shipment/presentation/carrier_panel.dart';
import 'package:delivery_portal/features/shipments/domain/shipments_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _UnusedRepository extends Fake implements ShipmentsRepository {}

void main() {
  for (final code in ['en', 'ar']) {
    testWidgets(
        'Shipment tour protects drafts and supports skip and replay in $code',
        (tester) async {
      final loc = AppLocaleController();
      await tester.runAsync(() => loc.load(Locale(code)));
      final tr = loc.tr;
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize =
          code == 'en' ? const Size(1440, 820) : const Size(360, 740);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
          theme: AppTheme.light(),
          builder: (context, child) => Directionality(
              textDirection: loc.textDirection,
              child: MediaQuery(
                  data:
                      MediaQuery.of(context).copyWith(disableAnimations: true),
                  child: child!)),
          home: Scaffold(
              body: DemoPlanner(loc, _UnusedRepository(),
                  openBranches: () {}, openAi: () {}))));
      await tester.pumpAndSettle();
      final draft = tester.widget<RouteEditor>(find.byType(RouteEditor)).basket;
      draft.current.recipient = 'Ali';
      Future<void> press(String label) async {
        final button = find.text(tr(label));
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
      }

      await press('guide_start');
      expect(find.text(tr('tour_location_title')), findsOneWidget);
      await press('guide_next');
      expect(find.byType(CarrierPanel), findsOneWidget);
      await press('guide_next');
      expect(find.text(tr('tour_review_title')), findsOneWidget);
      tester.view.physicalSize = const Size(760, 390);
      await tester.pumpAndSettle();
      await press('guide_next');
      expect(find.text(tr('tour_multiple_title')), findsOneWidget);
      await press('guide_done');
      expect(tester.widget<RouteEditor>(find.byType(RouteEditor)).basket,
          same(draft));
      expect(draft.current.recipient, 'Ali');
      expect(draft.current.destination, isNull);
      expect(find.byType(CarrierPanel), findsNothing);
      await tester.ensureVisible(find.byTooltip(tr('close')).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(tr('close')).first);
      await tester.pumpAndSettle();
      expect(find.byType(ShippingGuide), findsNothing);
      final help = find.byTooltip(tr('guide_title'));
      await tester.ensureVisible(help);
      await tester.pumpAndSettle();
      await tester.tap(help);
      await tester.pumpAndSettle();
      await press('guide_skip');
      expect(find.text(tr('guide_skip')), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
