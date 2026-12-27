import 'dart:async';

import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/core/network/live_scope.dart';
import 'package:delivery_portal/core/theme/app_theme.dart';
import 'package:delivery_portal/features/engagement/presentation/merchant_signup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _MerchantApi extends Fake implements ApiClient {
  final requests = <Object?>[];
  Completer<Map<String, dynamic>> response = Completer();

  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    if (path == ApiEndpoints.merchantApplications) return {'status': null};
    expect(path, ApiEndpoints.locations);
    return {
      'governorates': [
        {'id': 81, 'name_en': 'Dhofar', 'name_ar': 'ظفار'},
        {'id': 45, 'name_en': 'Muscat', 'name_ar': 'مسقط'},
      ]
    };
  }

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) {
    expect(path, ApiEndpoints.merchantApplications);
    requests.add(data);
    return response.future;
  }
}

void main() {
  testWidgets(
      'Merchant registration preserves input on failure and sends all six fields once',
      (tester) async {
    final api = _MerchantApi();
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('en')));
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      builder: (context, child) => LiveScope(
          client: api,
          child: MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.35)),
              child: child!)),
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
              onPressed: () => showMerchantSignup(context, loc),
              child: Text(loc.tr('sign_up'))),
        ),
      ),
    ));

    Future<void> tap(Finder finder, {bool settle = true}) async {
      await tester.pumpAndSettle();
      await tester.ensureVisible(finder);
      await tester.pumpAndSettle();
      await tester.tap(finder);
      if (settle) {
        await tester.pumpAndSettle();
      } else {
        await tester.pump();
      }
    }

    final submit = find.text(loc.tr('submit'));
    await tap(find.text(loc.tr('sign_up')));
    expect(find.text(loc.tr('merchant_title')), findsOneWidget);
    expect(find.text(loc.tr('merchant_mobile')), findsOneWidget);
    for (final key in ['free_signup', 'no_registration', 'no_fees']) {
      expect(find.text(loc.tr(key)), findsOneWidget);
    }
    await tap(submit);
    expect(api.requests, isEmpty);
    expect(find.text(loc.tr('required')).hitTestable(), findsWidgets);
    await tester.enterText(
        find.byKey(const ValueKey('merchant_name')), ' Oman Store ');
    final phone = find.byKey(const ValueKey('merchant_phone'));
    await tester.enterText(phone, '+968 9123 45678');
    // Muscat is the second API entry, with an ID distinct from the offline one.
    final region = find.byType(DropdownButtonFormField<int>);
    expect(tester.state<FormFieldState<int>>(region).value, 45);
    await tap(region);
    await tap(find.text('Dhofar').last);
    await tap(find.text(loc.tr('online_store')));
    await tap(find.text('21–100'));
    expect(
        tester
            .widget<ChoiceChip>(
                find.widgetWithText(ChoiceChip, loc.tr('afternoon')))
            .selected,
        isTrue);
    await tap(find.text(loc.tr('evening')));
    await tap(submit);
    expect(api.requests, isEmpty);
    expect(find.text(loc.tr('eight_digits')).hitTestable(), findsOneWidget);
    await tester.enterText(phone, '+968 9123 4567');
    await tap(submit, settle: false);
    expect(api.requests.single, {
      'name': 'Oman Store',
      'phone': '+96891234567',
      'governorate_id': 81,
      'channel': 'online_store',
      'monthly': '21–100',
      'callback': 'evening',
    });
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull);
    api.response.completeError(const FormatException('Unconfirmed'));
    await tester.pumpAndSettle();
    expect(find.text(loc.tr('action_unconfirmed')), findsOneWidget);
    expect(find.text('91234567'), findsOneWidget);
    expect(find.text(loc.tr('merchant_pending')), findsNothing);

    api.response = Completer();
    await tap(submit, settle: false);
    expect(api.requests, hasLength(2));
    expect(api.requests.last, api.requests.first);
    api.response.complete({'id': 819, 'status': 'pending'});
    await tester.pumpAndSettle();
    expect(find.byType(MerchantSignup), findsNothing);
    expect(find.text(loc.tr('merchant_pending')).hitTestable(), findsOneWidget);
    expect(tester.getBottomLeft(find.text(loc.tr('merchant_pending'))).dy,
        lessThanOrEqualTo(640 - 98));
    expect(tester.takeException(), isNull);
  });
}
