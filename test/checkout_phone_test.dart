import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/features/new_shipment/domain/checkout_input.dart';
import 'package:delivery_portal/features/new_shipment/domain/order_draft.dart';
import 'package:delivery_portal/features/new_shipment/presentation/order_review.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TextEditingValue format(String text) => CheckoutInput.phoneFormatter
      .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: text));

  test('Local and international recipient numbers keep all eight digits', () {
    for (final input in [
      '91234567',
      '٩١٢٣٤٥٦٧',
      '۹۱۲۳۴۵۶۷',
      '+968 9123 4567',
      '00968 91234567',
      '96891234567',
      '+٩٦٨ ٩١٢٣ ٤٥٦٧',
      '۰۰۹۶۸ ۹۱۲۳ ۴۵۶۷',
    ]) {
      expect(format(input).text, '91234567', reason: input);
      expect(CheckoutInput.validPhone(input), isTrue, reason: input);
      expect(CheckoutInput.phone(input), '+96891234567', reason: input);
    }
    expect(CheckoutInput.phone('96812345'), '+96896812345');
  });

  test('Invalid and extra digits stay visible and cannot be submitted', () {
    for (final input in [
      '',
      '9123456',
      '912345678',
      '+968 9123 45678',
      '00968 9123456',
      '+971 91234567',
      '9x1234567',
    ]) {
      expect(format(input).text, input, reason: input);
      expect(CheckoutInput.validPhone(input), isFalse, reason: input);
      expect(() => CheckoutInput.phone(input), throwsFormatException);
    }
  });

  testWidgets('Preview shows errors for excess digits and normalizes a paste',
      (tester) async {
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('en')));
    final basket = DemoBasket();
    basket.current
      ..recipient = 'Saeed'
      ..contents = 'Books';
    await tester
        .pumpWidget(MaterialApp(home: OrderReview(loc, basket, 'Muscat')));
    final field = find.byType(TextFormField).at(1);
    await tester.enterText(field, '+968 9123 45678');
    await tester.tap(find.textContaining(loc.tr('finish_demo')));
    await tester.pumpAndSettle();
    expect(find.text(loc.tr('eight_digits')), findsOneWidget);
    expect(basket.current.phone, '+968 9123 45678');
    await tester.enterText(field, '+968 9123 4567');
    expect(basket.current.phone, '91234567');
    expect(tester.state<FormState>(find.byType(Form)).validate(), isTrue);
  });
}
