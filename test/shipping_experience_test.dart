import 'package:delivery_portal/core/config/env.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/core/network/live_scope.dart';
import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/theme/app_theme.dart';
import 'package:delivery_portal/features/new_shipment/presentation/route_editor.dart';
import 'package:delivery_portal/shell/app_shell.dart';
import 'package:delivery_portal/shell/floating_dock.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _Api extends Fake implements ApiClient {
  final ratings = <int>[];

  @override
  Future<Map<String, dynamic>> getJson(String path,
          {Map<String, dynamic>? queryParameters}) async =>
      switch (path) {
        ApiEndpoints.me => {
            'id': 7,
            'name': 'Test',
            'phone': '+96891234567',
            'cod_enabled': false,
          },
        ApiEndpoints.ratings => {
            'id': ratings.length,
            'score': ratings.isEmpty ? null : ratings.last,
          },
        ApiEndpoints.branches => {'branches': []},
        ApiEndpoints.notifications => {'items': []},
        ApiEndpoints.shipments => {'shipments': []},
        ApiEndpoints.rewards => {
            'points': 0,
            'free_shipments': 0,
            'points_per_shipment': 0,
            'free_shipment_threshold': 0,
            'referral_bonus': 0,
          },
        _ => throw StateError(path),
      };

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    expect(path, ApiEndpoints.ratings);
    final value = (data as Map)['score'] as int;
    ratings.add(value);
    return {'id': ratings.length, 'score': value};
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final font = FontLoader('Vazirmatn')
      ..addFont(rootBundle.load('assets/fonts/Vazirmatn.ttf'));
    await font.load();
  });

  test('Language preference survives restarts and can be switched back',
      () async {
    FlutterSecureStorage.setMockInitialValues({});
    final first = AppLocaleController();
    await first.restore();
    expect(first.locale.languageCode, 'en');
    await first.toggleLocale();
    expect(first.textDirection, TextDirection.rtl);
    first.dispose();
    final second = AppLocaleController();
    await second.restore();
    expect(second.locale.languageCode, 'ar');
    expect(second.tr('rate_now'), isNot('rate_now'));
    await second.toggleLocale();
    second.dispose();
    final third = AppLocaleController();
    await third.restore();
    expect(third.locale.languageCode, 'en');
    third.dispose();
  });

  for (final language in ['en', 'ar']) {
    testWidgets('Both tabs share a confirmed rating in $language at large type',
        (tester) async {
      final loc = AppLocaleController();
      addTearDown(loc.dispose);
      await tester.runAsync(() => loc.load(Locale(language)));
      final tr = loc.tr;
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.reset);

      final api = _Api();
      Widget portal(String session) => MaterialApp(
            theme: AppTheme.light(),
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                    textScaler: const TextScaler.linear(1.6),
                    disableAnimations: true),
                child: LiveScope(
                    client: AppEnv.demo ? null : api,
                    child: Directionality(
                        textDirection: loc.textDirection, child: child!))),
            home: AppShell(
                key: ValueKey(session),
                loc: loc,
                client: api,
                logout: () async => true),
          );
      await tester.pumpWidget(portal('one'));
      await tester.pumpAndSettle();
      final dock = find.byType(FloatingDock);
      Future<void> navigate(String label) async {
        final tab = find.descendant(of: dock, matching: find.text(tr(label)));
        expect(tab.hitTestable(), findsOneWidget);
        await tester.tap(tab);
        await tester.pumpAndSettle();
      }

      Future<void> press(Finder target) async {
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
      }

      final title = find.byKey(const ValueKey('planner-title'));
      final heading = tester.getRect(title);
      expect(heading.width, greaterThanOrEqualTo(275));
      final form = find.byType(RouteEditor);
      final viewport = find
          .ancestor(of: form, matching: find.byType(SingleChildScrollView))
          .first;
      expect(tester.getBottomLeft(viewport).dy,
          lessThanOrEqualTo(tester.getTopLeft(dock).dy));
      expect(find.byKey(const ValueKey('planner-tools')), findsNothing);
      await tester.ensureVisible(find.text(tr('rate_now')));
      await tester.pumpAndSettle();
      expect(find.text(tr('rate_now')).hitTestable(), findsOneWidget);

      await press(find.text(tr('rate_now')));
      await press(find.byKey(const ValueKey('star-4')));
      await press(find.text(tr('send_rating')));
      expect(find.text(tr('rating_value', params: {'n': '4'})), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      await navigate('nav_all_shipments');
      expect(find.text(tr('star_score', params: {'n': '4'})), findsOneWidget);
      expect(find.text(tr('rate_now')), findsNothing);
      expect(find.text(tr('rate_again')).hitTestable(), findsOneWidget);
      // Open from the title, away from the action label.
      await press(find.text(tr('star_score', params: {'n': '4'})));
      expect(
          tester
              .widget<IconButton>(find.byKey(const ValueKey('star-4')))
              .isSelected,
          isTrue);
      await press(find.byKey(const ValueKey('star-5')));
      await press(find.text(tr('send_rating')));
      expect(find.byType(SnackBar), findsNothing);
      await navigate('nav_new_shipment');
      expect(find.text(tr('rating_value', params: {'n': '5'})), findsOneWidget);
      expect(api.ratings, AppEnv.demo ? isEmpty : equals([4, 5]));
      if (!AppEnv.demo) {
        await tester.pumpWidget(portal('same-account-restart'));
        await tester.pumpAndSettle();
        expect(find.text(tr('rating_value', params: {'n': '5'})), findsOneWidget);
        // This fake backs the active account, just like the scoped API.
        api.ratings.clear();
      }
      await tester.pumpWidget(portal('another-account'));
      await tester.pumpAndSettle();
      expect(find.text(tr('rate_now')), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    });
  }
}
