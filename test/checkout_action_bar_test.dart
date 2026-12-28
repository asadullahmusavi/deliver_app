import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/features/new_shipment/data/cash_checkout.dart';
import 'package:delivery_portal/features/new_shipment/presentation/checkout_action_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Price extends Fake implements CheckoutPrice {
  _Price(this.remaining);
  Duration remaining;
  @override
  DateTime get expiresAt => DateTime.now().add(remaining);
  @override
  bool get amountSupported => true;
  @override
  String get total => '3.500';
}

Widget _page(
  AppLocaleController loc,
  _Price price, {
  required VoidCallback book,
  required VoidCallback refresh,
  bool submitted = false,
  bool busy = false,
}) =>
    MaterialApp(
      home: Directionality(
        textDirection: loc.textDirection,
        child: Scaffold(
          appBar: AppBar(title: Text(loc.tr('review'))),
          body: const SizedBox.expand(key: ValueKey('form')),
          bottomNavigationBar: CheckoutActionBar(
            loc: loc,
            price: price,
            submitted: submitted,
            busy: busy,
            onExpireRefresh: refresh,
            action: FilledButton(
              onPressed: busy ? null : book,
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54)),
              child: Text(loc.tr(submitted ? 'retry' : 'checkout_submit')),
            ),
          ),
        ),
      ),
    );

void main() {
  for (final locale in ['en', 'ar']) {
    testWidgets(
        'Checkout stays above the keyboard in portrait and landscape ($locale)',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final loc = AppLocaleController();
      addTearDown(loc.dispose);
      await tester.runAsync(() => loc.load(Locale(locale)));
      final price = _Price(const Duration(seconds: 92));
      var books = 0;
      await tester.pumpWidget(_page(loc, price,
          book: () => books++, refresh: () => fail('Unexpected refresh')));
      for (final (size, keyboard) in [
        (const Size(320, 568), 280.0),
        (const Size(720, 360), 196.0)
      ]) {
        tester.view.physicalSize = size;
        tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
        await tester.pumpAndSettle();
        final button =
            find.widgetWithText(FilledButton, loc.tr('checkout_submit'));
        final status =
            find.text(loc.tr('checkout_expires_in', params: {'time': '01:32'}));
        expect(status, findsOneWidget);
        final area = tester.getRect(button);
        final form = tester.getRect(find.byKey(const ValueKey('form')));
        expect(form.height, greaterThan(0));
        expect(form.bottom, lessThanOrEqualTo(area.top));
        expect(size.height - keyboard - area.bottom, inInclusiveRange(0, 12));
        await tester.tap(button);
      }
      expect(books, 2);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
      'Countdown switches to explicit refresh and follows replacement quotes',
      (tester) async {
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('en')));
    var refreshes = 0;
    Widget page(_Price price, {bool busy = false, bool submitted = false}) =>
        _page(loc, price,
            busy: busy,
            submitted: submitted,
            book: () => fail('No booking'),
            refresh: () => refreshes++);
    final price = _Price(const Duration(seconds: 61));
    await tester.pumpWidget(page(price));
    expect(find.textContaining('01:01'), findsOneWidget);
    expect(find.text('Total · 3.500 OMR'), findsOneWidget);
    price.remaining = const Duration(milliseconds: 450);
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('00:01'), findsOneWidget);
    price.remaining = Duration.zero;
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text(loc.tr('checkout_expired')), findsOneWidget);
    expect(find.text(loc.tr('checkout_submit')), findsNothing);
    expect(refreshes, 0);
    final refresh = find.text(loc.tr('checkout_refresh_price'));
    await tester.tap(refresh);
    expect(refreshes, 1);
    await tester.pumpWidget(page(price, busy: true));
    expect(refresh, findsNothing);
    final replacement = _Price(const Duration(minutes: 10));
    await tester.pumpWidget(page(replacement));
    expect(find.textContaining('10:00'), findsOneWidget);
    expect(find.text(loc.tr('checkout_submit')), findsOneWidget);
    await tester.pumpWidget(page(replacement, submitted: true));
    replacement.remaining = Duration.zero;
    await tester.pump(const Duration(seconds: 2));
    expect(find.text(loc.tr('retry')), findsOneWidget);
    expect(find.textContaining('10:00'), findsNothing);
    expect(refresh, findsNothing);
  });

  testWidgets(
      'A quote expiring in the background requires a new price on resume',
      (tester) async {
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('ar')));
    final price = _Price(const Duration(minutes: 2));
    await tester.pumpWidget(_page(loc, price,
        book: () => fail('No booking'),
        refresh: () => fail('No auto refresh')));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    price.remaining = Duration.zero;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text(loc.tr('checkout_submit')), findsNothing);
    expect(find.text(loc.tr('checkout_refresh_price')), findsOneWidget);
    final message = find.ancestor(
        of: find.text(loc.tr('checkout_expired')),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && widget.properties.liveRegion == true,
        ));
    expect(message, findsOneWidget);
  });
}
