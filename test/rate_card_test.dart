import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/theme/app_theme.dart';
import 'package:delivery_portal/core/utils/formatters.dart';
import 'package:delivery_portal/features/new_shipment/domain/carrier_quote.dart';
import 'package:delivery_portal/features/new_shipment/presentation/rate_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _rate =
    CarrierQuote('Muscat Express', 2.501, 8, carrierId: 7, service: 'standard');

Future<AppLocaleController> _locale(WidgetTester tester, String code) async {
  final loc = AppLocaleController();
  addTearDown(loc.dispose);
  await tester.runAsync(() => loc.load(Locale(code)));
  return loc;
}

Future<void> _showCard(
  WidgetTester tester,
  AppLocaleController loc, {
  required VoidCallback? onTap,
  CarrierQuote quote = _rate,
  bool selected = false,
  double width = 420,
  double scale = 1,
}) async {
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    builder: (context, child) => Directionality(
      textDirection: loc.textDirection,
      child: MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
    ),
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: width,
          child: SingleChildScrollView(
            child: RateCard(
              loc: loc,
              quote: quote,
              selected: selected,
              onTap: onTap,
              cheapest: true,
              fastest: true,
            ),
          ),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
}

void main() {
  for (final code in ['en', 'ar']) {
    testWidgets('The whole rate is one accessible choice in $code',
        (tester) async {
      final loc = await _locale(tester, code);
      var taps = 0;
      void select() => taps++;
      await _showCard(tester, loc, onTap: select);
      expect(find.byType(TextButton), findsNothing);
      expect(find.byType(FilledButton), findsNothing);
      final price = AppFormatters.formatOmr(_rate.priceOmr, localeCode: code);
      expect(find.text(price, findRichText: true), findsOneWidget);
      final choice =
          find.semantics.byLabel(RegExp(RegExp.escape(_rate.carrier)));
      final node = choice.evaluate().single;
      expect(node.hasChildren, isFalse);
      expect(node.label, contains(price));
      for (final badge in ['cheapest', 'fastest']) {
        expect(find.text(loc.tr(badge)), findsOneWidget);
        expect(node.label, contains(loc.tr(badge)));
      }
      expect(
        node,
        containsSemantics(
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: false,
          isEnabled: true,
          hasTapAction: true,
        ),
      );

      final rect = tester.getRect(find.byType(InkWell));
      for (final position in [
        rect.centerLeft + const Offset(6, 0),
        rect.centerRight - const Offset(6, 0),
        rect.bottomCenter - const Offset(0, 4),
      ]) {
        final before = taps;
        await tester.tapAt(position);
        await tester.pumpAndSettle();
        expect(taps, before + 1);
      }
      tester.semantics.tap(choice);
      await tester.pumpAndSettle();
      expect(taps, 4);
      await _showCard(tester, loc, selected: true, onTap: select);
      expect(choice.evaluate().single,
          containsSemantics(isChecked: true, isInMutuallyExclusiveGroup: true));
    });

    testWidgets('Long names and large text fit a 244px rate card in $code',
        (tester) async {
      final loc = await _locale(tester, code);
      final name = loc.isArabic
          ? 'شركة مسقط السريعة للشحن والتوصيل والخدمات اللوجستية'
          : 'Muscat Express Shipping and Logistics Services';
      final quote =
          CarrierQuote(name, 1234.567, 48, carrierId: 12, service: 'standard');
      var taps = 0;
      await _showCard(tester, loc,
          quote: quote, width: 244, scale: 1.8, onTap: () => taps++);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(RateCard)).width, 244);
      expect(find.text(name), findsOneWidget);
      final price = AppFormatters.formatOmr(quote.priceOmr, localeCode: code);
      final amount = find.text(price, findRichText: true);
      await tester.ensureVisible(amount);
      await tester.pumpAndSettle();
      await tester.tap(amount);
      await tester.pumpAndSettle();
      expect(taps, 1);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Tab then Enter or Space selects a rate once per key',
      (tester) async {
    final loc = await _locale(tester, 'en');
    var taps = 0;
    await _showCard(tester, loc, onTap: () => taps++);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(taps, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(taps, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(taps, 2);
  });

  testWidgets(
      'Disabled rates never retain an old callback or invent a selection',
      (tester) async {
    final loc = await _locale(tester, 'en');
    var taps = 0;
    await _showCard(tester, loc, onTap: () => taps++);
    for (final selected in [true, false]) {
      await _showCard(tester, loc, selected: selected, onTap: null);
      final choice =
          find.semantics.byLabel(RegExp(RegExp.escape(_rate.carrier)));
      expect(find.text(loc.tr('rate_unavailable')), findsOneWidget);
      expect(
        choice.evaluate().single,
        containsSemantics(
          hasTapAction: false,
          isEnabled: false,
          hasCheckedState: true,
          isChecked: selected,
          isInMutuallyExclusiveGroup: true,
        ),
      );
      await tester.tapAt(tester.getCenter(find.byType(RateCard)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(taps, 0);
    }
  });
}
