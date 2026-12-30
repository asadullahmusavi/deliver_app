import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/features/engagement/presentation/merchant_access.dart';
import 'package:delivery_portal/features/engagement/presentation/merchant_signup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Only an explicit null response confirms there is no application', () {
    expect(MerchantAccess.parse({'status': null}), MerchantAccess.none);
    expect(MerchantAccess.parse({}), MerchantAccess.unavailable);
    expect(MerchantAccess.parse({'status': 'unknown'}),
        MerchantAccess.unavailable);
    for (final status in [
      MerchantAccess.approved,
      MerchantAccess.pending,
      MerchantAccess.rejected
    ]) {
      expect(MerchantAccess.parse({'status': status.name}), status);
    }
  });
  for (final language in ['en', 'ar']) {
    testWidgets('Merchant action follows status at 320px in $language',
        (tester) async {
      final loc = AppLocaleController();
      addTearDown(loc.dispose);
      await tester.runAsync(() => loc.load(Locale(language)));
      expect(loc.tr('home_open_ai'), 'Masar AI');
      for (final state in MerchantAccess.values) {
        await tester.pumpWidget(MaterialApp(
            home: Scaffold(
                body: Directionality(
                    textDirection: loc.textDirection,
                    child: SizedBox(
                        width: 320, child: MerchantAction(loc, state))))));
        expect(find.text(loc.tr(state.label)), findsOneWidget);
        expect(find.text(loc.tr('merchant_create')),
            state == MerchantAccess.none ? findsOneWidget : findsNothing);
        expect(find.text(loc.tr('merchant_edit')),
            state == MerchantAccess.pending ? findsOneWidget : findsNothing);
        if (state == MerchantAccess.approved) {
          expect(find.byType(TextButton), findsNothing);
        }
        expect(tester.takeException(), isNull);
      }
    });
  }
}
