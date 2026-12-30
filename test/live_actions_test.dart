import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/core/network/live_scope.dart';
import 'package:delivery_portal/core/theme/app_theme.dart';
import 'package:delivery_portal/features/engagement/presentation/merchant_access.dart';
import 'package:delivery_portal/features/engagement/presentation/merchant_signup.dart';
import 'package:delivery_portal/features/engagement/presentation/shipment_actions.dart';
import 'package:delivery_portal/features/new_shipment/domain/order_draft.dart';
import 'package:delivery_portal/features/new_shipment/presentation/order_review.dart';
import 'package:delivery_portal/shared/widgets/portal_brand.dart';
import 'package:delivery_portal/shared/widgets/preview_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Api extends Fake implements ApiClient {
  final posts = <(String, Object?)>[];
  final gets = <String>[];
  String? failure;
  Map<String, dynamic>? rewards;

  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    gets.add(path);
    if (path == ApiEndpoints.ratings) return {'id': 0, 'score': null};
    if (failure == path) throw const FormatException();
    if (path == ApiEndpoints.merchantApplications) return {'status': null};
    if (path == ApiEndpoints.locations) {
      return {
        'governorates': [
          {'id': 8, 'name_en': 'South Ash Sharqiyah', 'name_ar': 'جنوب الشرقية'}
        ]
      };
    }
    expect(path, ApiEndpoints.rewards);
    return rewards ??
        {
          'points': 26,
          'free_shipments': 2,
          'points_per_shipment': 2,
          'free_shipment_threshold': 40,
          'referral_bonus': 0,
        };
  }

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    posts.add((path, data));
    if (failure == path) throw const FormatException();
    return switch (path) {
      ApiEndpoints.ratings => {'id': 51, 'score': 4},
      ApiEndpoints.merchantApplications => {'id': 52, 'status': 'pending'},
      '${ApiEndpoints.referrals}/claim' => {'accepted': true},
      ApiEndpoints.referrals => {'code': 'REAL-CODE', 'share_url': null},
      _ => throw StateError('Unexpected endpoint $path'),
    };
  }
}

Future<AppLocaleController> _setup(WidgetTester tester, _Api api,
    {String language = 'en'}) async {
  tester.view.physicalSize = const Size(360, 1160);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final loc = AppLocaleController();
  addTearDown(loc.dispose);
  await tester.runAsync(() => loc.load(Locale(language)));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    builder: (context, child) => LiveScope(
      client: api,
      child: Directionality(textDirection: loc.textDirection, child: child!),
    ),
    home: Scaffold(
      body: ListView(children: [
        RewardsCard(loc),
        ShipmentActions(loc),
        Builder(
          builder: (context) => TextButton(
            onPressed: () =>
                showMerchantSignup(context, loc, previewOnly: true),
            child: const Text('Preview'),
          ),
        ),
      ]),
    ),
  ));
  await tester.pumpAndSettle();
  expect(find.byType(PreviewBadge), findsNothing);
  return loc;
}

void main() {
  for (final language in ['en', 'ar']) {
    testWidgets('Friend can claim one code before first shipment in $language',
        (tester) async {
      final api = _Api()
        ..rewards = {
          'active': true,
          'invitations_enabled': true,
          'can_claim_invite': true,
          'points': 0,
          'free_shipments': 0,
          'points_per_shipment': 10,
          'free_shipment_threshold': 100,
          'referral_bonus': 30,
          'friend_bonus': 20,
          'completed_shipments': 0,
        };
      final loc = await _setup(tester, api, language: language);
      await tester.tap(find.text(loc.tr('invite_friend_bonus')));
      await tester.pumpAndSettle();
      expect(find.text(loc.tr('reward_demo_terms')), findsOneWidget);
      await tester.tap(find.text(loc.tr('claim_code')));
      await tester.pumpAndSettle();
      final field = find.descendant(
          of: find.byType(ExpansionTile), matching: find.byType(TextField));
      await tester.enterText(field, '  ABC123  ');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(loc.tr('confirm')));
      await tester.tap(find.text(loc.tr('confirm')));
      await tester.pumpAndSettle();
      expect(api.posts.last.$1, '${ApiEndpoints.referrals}/claim');
      expect(api.posts.last.$2, {'code': 'ABC123'});
      expect(find.text(loc.tr('claim_done')), findsOneWidget);
    });

    testWidgets(
        'Paused rewards keep both actions and never issue codes in $language',
        (tester) async {
      final api = _Api()
        ..rewards = {
          'points': 45,
          'free_shipments': 0,
          'active': false,
          'invitations_enabled': false,
          'points_per_shipment': 0,
          'free_shipment_threshold': 0,
          'referral_bonus': 0,
        };
      final loc = await _setup(tester, api, language: language);
      expect(find.text('45 ${loc.tr("points_suffix")}'), findsOneWidget);
      for (final key in ['reward_each', 'referral_invite']) {
        await tester.tap(find.text(loc.tr(key)));
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsOneWidget);
        expect(find.text(loc.tr('reward_invites_off')), findsOneWidget);
        expect(find.text(loc.tr('reward_share')), findsNothing);
        expect(find.text('TREENDS30'), findsNothing);
        await tester.tap(find.text(loc.tr('reward_ok')));
        await tester.pumpAndSettle();
      }
      expect(api.posts, isEmpty);
    });

    testWidgets(
        'Live rewards use account bonuses and reuse the invitation in $language',
        (tester) async {
      final api = _Api()
        ..rewards = {
          'points': 70,
          'free_shipments': 0,
          'active': true,
          'invitations_enabled': true,
          'points_per_shipment': 10,
          'free_shipment_threshold': 100,
          'referral_bonus': 30,
        };
      final loc = await _setup(tester, api, language: language);
      expect(find.text(loc.tr('each_shipment_bonus')), findsOneWidget);
      expect(find.text(loc.tr('invite_friend_bonus')), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsNWidgets(7));
      await tester.tap(find.text(loc.tr('each_shipment_bonus')));
      await tester.pumpAndSettle();
      expect(find.text(loc.tr('reward_first')), findsOneWidget);
      expect(api.posts, isEmpty);
      await tester.tap(find.text(loc.tr('invite_friend_bonus')).last);
      await tester.pumpAndSettle();
      expect(find.text('REAL-CODE'), findsOneWidget);
      await tester.tap(find.text(loc.tr('reward_ok')));
      await tester.pumpAndSettle();
      for (final key in ['invite_friend_bonus', 'each_shipment_bonus']) {
        await tester.tap(find.text(loc.tr(key)));
        await tester.pumpAndSettle();
        expect(find.text('REAL-CODE'), findsOneWidget);
        expect(find.text(loc.tr('reward_share')), findsOneWidget);
        await tester.tap(find.text(loc.tr('reward_ok')));
        await tester.pumpAndSettle();
      }
      expect(api.posts, [(ApiEndpoints.referrals, null)]);
    });

    testWidgets(
        'Unavailable rewards keep the card and recover on tap in $language',
        (tester) async {
      final api = _Api()..failure = ApiEndpoints.rewards;
      final loc = await _setup(tester, api, language: language);
      expect(find.text(loc.tr('rewards_title')), findsOneWidget);
      expect(find.text(loc.tr('referral_invite')), findsOneWidget);
      expect(find.text('0 ${loc.tr("points_suffix")}'), findsNothing);
      api.failure = null;
      await tester.tap(find.text(loc.tr('reward_each')));
      await tester.pumpAndSettle();
      expect(find.text(loc.tr('reward_completed')), findsOneWidget);
      expect(api.posts, isEmpty);
    });
  }

  testWidgets('A failed balance never shows sample points, referral is opt-in',
      (tester) async {
    final api = _Api()..failure = ApiEndpoints.rewards;
    final loc = await _setup(tester, api);
    expect(find.text(loc.tr('request_failed')), findsOneWidget);
    expect(find.text('70 '), findsNothing);
    api.failure = null;
    await tester.tap(find.byTooltip(loc.tr('retry')));
    await tester.pumpAndSettle();
    expect(find.text('26 points'), findsOneWidget);
    expect(find.text(loc.tr('rewards_available', params: {'n': '2'})),
        findsOneWidget);
    expect(api.posts, isEmpty);
    await tester.tap(find.text(loc.tr('reward_ship', params: {'n': '2'})));
    await tester.pumpAndSettle();
    expect(find.text(loc.tr('reward_completed')), findsOneWidget);
    expect(find.text('TREENDS30'), findsNothing);
    expect(api.posts, isEmpty);
    await tester.tap(find.text(loc.tr('reward_ok')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(loc.tr('referral_invite')));
    await tester.pumpAndSettle();
    expect(api.posts, [(ApiEndpoints.referrals, null)]);
    expect(find.text('REAL-CODE'), findsOneWidget);
    expect(find.text(loc.tr('reward_share')), findsOneWidget);
    expect(find.text(loc.tr('copy_referral_link')), findsNothing);
  });

  testWidgets(
      'A failed rating stays editable and only success updates the score',
      (tester) async {
    final api = _Api()..failure = ApiEndpoints.ratings;
    final loc = await _setup(tester, api);
    await tester.tap(find.text(loc.tr('rate_now')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('star-4')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(loc.tr('send_rating')));
    await tester.pumpAndSettle();
    expect(find.text(loc.tr('action_unconfirmed')), findsOneWidget);
    expect(find.text(loc.tr('rating_saved')), findsNothing);
    expect(api.posts.single.$1, ApiEndpoints.ratings);
    expect(api.posts.single.$2, {'score': 4, 'previous_id': 0});
    api.failure = null;
    await tester.tap(find.text(loc.tr('send_rating')));
    await tester.pumpAndSettle();
    expect(api.gets.where((p) => p == ApiEndpoints.ratings), hasLength(1));
    expect(api.posts.last.$2, api.posts.first.$2);
    expect(find.text(loc.tr('rating_saved')), findsOneWidget);
    expect(find.text(loc.tr('star_score', params: {'n': '4'})), findsOneWidget);
  });

  testWidgets(
      'Arabic application uses API governorate ID and Omani phone format',
      (tester) async {
    final api = _Api()..failure = ApiEndpoints.locations;
    final loc = await _setup(tester, api, language: 'ar');
    await tester.tap(find.text(loc.tr('sign_up')));
    await tester.pumpAndSettle();
    expect(find.byType(TextFormField), findsNothing);
    expect(find.text(loc.tr('local_preview')), findsNothing);
    api.failure = null;
    await tester.tap(find.text(loc.tr('retry')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, ' متجر ');
    await tester.enterText(find.byType(TextFormField).last, '٩٠٠٠٠٠٠٠');
    expect(tester.widget<Text>(find.text('1–20')).textDirection,
        TextDirection.ltr);
    // No implicit region if the authenticated directory lacks Muscat.
    final region = find.byType(DropdownButtonFormField<int>);
    expect(tester.state<FormFieldState<int>>(region).value, isNull);
    expect(tester.getCenter(find.text('+968')).dx,
        lessThan(tester.getCenter(find.byType(EditableText).last).dx));
    await tester.tap(region);
    await tester.pumpAndSettle();
    await tester.tap(find.text('جنوب الشرقية').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(loc.tr('submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(loc.tr('submit')));
    await tester.pumpAndSettle();
    expect(api.posts.single.$1, ApiEndpoints.merchantApplications);
    expect(api.posts.single.$2, {
      'name': 'متجر',
      'phone': '+96890000000',
      'governorate_id': 8,
      'channel': 'social',
      'monthly': '1–20',
      'callback': 'afternoon',
    });
    expect(find.text(loc.tr('merchant_pending')), findsOneWidget);
  });

  testWidgets('COD preview cannot edit a signed-in merchant application',
      (tester) async {
    final api = _Api();
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('en')));
    await tester.pumpWidget(LiveScope(
      client: api,
      child: MerchantScope(
        access: MerchantAccess.pending,
        refresh: () => fail('Unexpected merchant refresh'),
        submitted: (_) => fail('Preview changed the merchant account'),
        child: MaterialApp(home: OrderReview(loc, DemoBasket(), 'Muscat')),
      ),
    ));
    final cod = find.text(loc.tr('cod'));
    await tester.ensureVisible(cod);
    await tester.tap(cod);
    await tester.pumpAndSettle();
    await tester.tap(find.text(loc.tr('merchant_edit')));
    await tester.pumpAndSettle();
    expect(find.text(loc.tr('local_preview')), findsOneWidget);
    final fields = find.descendant(
        of: find.byType(MerchantSignup), matching: find.byType(TextFormField));
    await tester.enterText(fields.first, 'Preview');
    await tester.enterText(fields.last, '90000000');
    final submit = find.text(loc.tr('submit'));
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text(loc.tr('merchant_done')), findsOneWidget);
    expect(api.gets, isEmpty);
    expect(api.posts, isEmpty);
  });

  testWidgets('A preview signup inside the live session stays local',
      (tester) async {
    final api = _Api();
    final loc = await _setup(tester, api);
    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();
    expect(find.text(loc.tr('local_preview')), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Preview');
    await tester.enterText(find.byType(TextFormField).last, '90000000');
    await tester.ensureVisible(find.text(loc.tr('submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(loc.tr('submit')));
    await tester.pumpAndSettle();
    expect(find.text(loc.tr('merchant_done')), findsOneWidget);
    expect(api.gets, [ApiEndpoints.rewards]);
    expect(api.posts, isEmpty);
  });
}
