import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/theme/app_theme.dart';
import 'package:delivery_portal/features/new_shipment/presentation/review_footer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _show(WidgetTester tester, ReviewFooter footer,
    {double width = 526, String language = 'en'}) async {
  final loc = footer.loc;
  addTearDown(loc.dispose);
  await tester.runAsync(() => loc.load(Locale(language)));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(
      body: Directionality(
        textDirection: loc.textDirection,
        child: Center(child: SizedBox(width: width, child: footer)),
      ),
    ),
  ));
  expect(tester.takeException(), isNull);
}

void main() {
  for (final language in ['en', 'ar']) {
    for (final width in [280.0, 526.0]) {
      testWidgets('Review summary in $language at width $width',
          (tester) async {
        var taps = 0;
        final footer = ReviewFooter(
          loc: AppLocaleController(),
          count: 1,
          points: 10,
          totalBaisa: 2000,
          pickupBaisa: 500,
          onReview: () => taps++,
        );
        await _show(tester, footer, width: width, language: language);

        final rtl = language == 'ar';
        final price = find.text('2.000 OMR');
        final fee = find
            .text(rtl ? 'شامل رسوم الاستلام 0.500' : 'incl. pickup fee 0.500');
        final action = find.byType(FilledButton);
        expect(
            find.text(
                rtl ? 'شحنة واحدة · +10 نقطة' : '1 shipment · +10 points'),
            findsOneWidget);
        expect(tester.widget<Text>(price).textDirection, TextDirection.ltr);
        expect(fee, findsOneWidget);
        expect(find.text(rtl ? 'مراجعة وتأكيد' : 'Review & confirm'),
            findsOneWidget);
        final button = tester.getRect(action);
        if (width == 280) {
          expect(button.top, greaterThan(tester.getRect(fee).bottom));
        } else if (rtl) {
          expect(button.right, lessThan(tester.getRect(price).left));
        } else {
          expect(button.left, greaterThan(tester.getRect(price).right));
        }
        await tester.tap(action);
        expect(taps, 1);
      });
    }
  }

  testWidgets(
      'A pending step replaces the estimate but keeps review actionable',
      (tester) async {
    var taps = 0;
    const key = ValueKey('review-action');
    await _show(
        tester,
        ReviewFooter(
          loc: AppLocaleController(),
          count: 1,
          hint: 'Choose a pickup point',
          totalBaisa: 2000,
          actionKey: key,
          onReview: () => taps++,
        ),
        width: 320);
    expect(find.text('Choose a pickup point'), findsOneWidget);
    expect(find.textContaining('OMR'), findsNothing);
    await tester.tap(find.byKey(key));
    expect(taps, 1);
  });

  testWidgets('Missing prices do not imply free shipping or invented points',
      (tester) async {
    await _show(
        tester,
        ReviewFooter(
          loc: AppLocaleController(),
          count: 2,
          pickupBaisa: 500,
          onReview: null,
        ));
    expect(find.text('2 shipments'), findsOneWidget);
    expect(find.text('Get the price at review'), findsOneWidget);
    expect(find.textContaining('OMR'), findsNothing);
    expect(find.textContaining('0.500'), findsNothing);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull);
  });
}
