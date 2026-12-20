import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_portal/app/app.dart';
import 'package:delivery_portal/core/localization/app_locale_controller.dart';

void main() {
  testWidgets('DeliveryPortalApp boots', (WidgetTester tester) async {
    final AppLocaleController localeController = AppLocaleController();
    await localeController.load(const Locale('en'));

    await tester.pumpWidget(
      DeliveryPortalApp(localeController: localeController),
    );
    await tester.pump();

    expect(find.byType(DeliveryPortalApp), findsOneWidget);
  });
}