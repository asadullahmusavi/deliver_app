import 'package:delivery_portal/app/app.dart';
import 'package:delivery_portal/core/config/env.dart';
import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/features/auth/presentation/login_screen.dart';
import 'package:delivery_portal/features/branches/presentation/branches_screen.dart';
import 'package:delivery_portal/features/shipments/presentation/shipment_detail_sheet.dart';
import 'package:delivery_portal/features/shipments/presentation/shipment_progress.dart';
import 'package:delivery_portal/features/shipments/presentation/tracking_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final language in ['en', 'ar']) {
    testWidgets('Sign in, track a pickup and sign out in $language',
        (tester) async {
      tester.view.physicalSize =
          language == 'en' ? const Size(1280, 900) : const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final loc = AppLocaleController();
      addTearDown(loc.dispose);
      await tester.runAsync(() => loc.load(Locale(language)));
      await tester.pumpWidget(DeliveryPortalApp(localeController: loc));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      final signIn = find.byType(FilledButton);
      await tester.ensureVisible(signIn);
      await tester.tap(signIn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Try'), findsNothing);
      expect(find.text(loc.tr('home_platform')), findsOneWidget);
      await tester.tap(find.text(loc.tr('branches')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(BranchesScreen), findsOneWidget);
      Navigator.pop(tester.element(find.byType(BranchesScreen)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byIcon(Icons.layers_outlined));
      await tester.pumpAndSettle();
      final input = find.descendant(
          of: find.byType(TrackingField), matching: find.byType(TextField));
      await tester.enterText(input, 'MSR-2612-4688');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.byType(ShipmentDetailSheet), findsOneWidget);
      expect(find.byType(ShipmentProgress), findsOneWidget);
      Finder stage(String key) => find.descendant(
          of: find.byType(ShipmentProgress), matching: find.text(loc.tr(key)));
      expect(stage('current_status'), findsOneWidget);
      expect(stage('step_arrived_branch'), findsOneWidget);
      expect(tester.getTopLeft(stage('step_delivered')).dy,
          greaterThan(tester.getTopLeft(stage('current_status')).dy));
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.logout));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    }, skip: !AppEnv.demo);
  }
}
