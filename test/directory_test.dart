import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/theme/app_theme.dart';
import 'package:delivery_portal/features/branches/data/branches_repository_impl.dart';
import 'package:delivery_portal/features/branches/data/demo_directory.dart';
import 'package:delivery_portal/features/branches/domain/branch.dart';
import 'package:delivery_portal/features/engagement/presentation/merchant_signup.dart';
import 'package:delivery_portal/features/engagement/presentation/shipment_actions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Directory filters intersect and changing region clears the town', () {
    final filter = BranchFilter();
    List<Branch> matches() => filter.matches(demoDirectory, (s) => s);
    expect(matches(), hasLength(38));
    filter.company = 'Genakom';
    expect(matches(), hasLength(11));
    filter.wilayat = 'Bawshar';
    expect(matches(), hasLength(2));
    filter.setRegion('Dhofar');
    expect(matches().single.wilayat, 'Salalah');
    filter.query = '  SAADA ';
    expect(matches().single.company, 'Genakom');
    filter.setRegion('Muscat');
    expect(matches(), isEmpty);
  });
  test('Name-only branches have no fake map pins', () {
    expect(parseBranch('Hub').point, isNull);
    expect(
        parseBranch({'name': 'Depot', 'city': 'Sur', 'lat': 95, 'lng': 54})
            .point,
        isNull);
    expect(
        parseBranch({'name': 'Depot', 'lat': '23.4', 'lng': 58})
            .point!
            .latitude,
        23.4);
  });

  for (final locale in ['ar', 'en']) {
    testWidgets('Rating needs a score and remembers it in $locale',
        (tester) async {
      final loc = await setup(tester, locale);
      await tester.tap(find.text(loc.tr('rate_now')));
      await tester.pumpAndSettle();
      final submit = find.widgetWithText(FilledButton, loc.tr('send_rating'));
      expect(tester.widget<FilledButton>(submit).onPressed, isNull);
      await tester.tap(find.byKey(const ValueKey('star-4')));
      await tester.pumpAndSettle();
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(
          find.text(loc.tr('star_score', params: {'n': '4'})), findsOneWidget);
    });
    testWidgets(
        'Merchant form rejects empty values and accepts a sample in $locale',
        (tester) async {
      final loc = await setup(tester, locale);
      await tester.tap(find.text(loc.tr('sign_up')));
      await tester.pumpAndSettle();
      Future<void> submit() async {
        final btn = find.text(loc.tr('submit'));
        await tester.ensureVisible(btn);
        await tester.pumpAndSettle();
        await tester.tap(btn);
        await tester.pumpAndSettle();
      }

      await submit();
      expect(find.text(loc.tr('eight_digits')), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).first, 'Sample');
      await tester.enterText(find.byType(TextFormField).last, '90000000');
      await tester.pumpAndSettle();
      await submit();
      expect(find.byType(MerchantSignup), findsNothing);
      expect(find.text(loc.tr('merchant_done')), findsOneWidget);
    });
  }
}

Future<AppLocaleController> setup(WidgetTester tester, String code) async {
  tester.view.physicalSize = const Size(320, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final loc = AppLocaleController();
  await tester.runAsync(() => loc.load(Locale(code)));
  await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) =>
          Directionality(textDirection: loc.textDirection, child: child!),
      home: Scaffold(body: ListView(children: [ShipmentActions(loc)]))));
  return loc;
}
