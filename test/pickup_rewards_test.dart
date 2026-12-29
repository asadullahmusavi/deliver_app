import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/theme/app_theme.dart';
import 'package:delivery_portal/features/new_shipment/data/pickup_book.dart';
import 'package:delivery_portal/features/new_shipment/domain/oman_place.dart';
import 'package:delivery_portal/features/new_shipment/presentation/pickup_page.dart';
import 'package:delivery_portal/shared/widgets/oman_route_map.dart';
import 'package:delivery_portal/shared/widgets/portal_brand.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  test('Saved pickups are scoped to the signed-in account', () async {
    FlutterSecureStorage.setMockInitialValues({});
    final loc = AppLocaleController();
    final book = PickupBook(demo: false);
    await book.load(1);
    await book.save(
      PickupSlot.home,
      const Place('Home gate', LatLng(23.6, 58.4)),
    );
    final other = PickupBook(demo: false);
    await other.load(2);
    expect(other.get(PickupSlot.home, loc), isNull);
    final restored = PickupBook(demo: false);
    await restored.load(1);
    expect(restored.get(PickupSlot.home, loc)?.name, 'Home gate');
  });
  testWidgets('An empty saved slot stores only the confirmed pickup', (
    tester,
  ) async {
    final loc = AppLocaleController();
    addTearDown(loc.dispose);
    await tester.runAsync(() => loc.load(const Locale('en')));
    final book = PickupBook(demo: false);
    addTearDown(book.dispose);
    await book.load(7);
    Place? picked;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                picked = await Navigator.push<Place>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PickupPage(
                      loc: loc,
                      book: book,
                      center: const LatLng(23.55, 58.4),
                    ),
                  ),
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    Future<void> tap(String label) async {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await tap('Open');
    await tap('Warehouse');
    await tap('Location link');
    await tester.enterText(
      find.byType(TextField),
      'https://maps.google.com/?q=23.57,58.43',
    );
    await tester.pumpAndSettle();
    expect(book.get(PickupSlot.warehouse, loc), isNull);
    await tap('23.57, 58.43');
    expect(book.get(PickupSlot.warehouse, loc), isNull);
    await tap(loc.tr('confirm'));
    expect(picked?.point, const LatLng(23.57, 58.43));
    await tap('Open');
    expect(find.text('23.57, 58.43'), findsOneWidget);
    await tap('Warehouse');
    expect(picked?.point, const LatLng(23.57, 58.43));
  });
  for (final code in ['en', 'ar']) {
    testWidgets(
      'Pickup page, map, saved address and both rewards actions in $code',
      (tester) async {
        tester.view.physicalSize = const Size(360, 760);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final loc = AppLocaleController();
        addTearDown(loc.dispose);
        await tester.runAsync(() => loc.load(Locale(code)));
        final tr = loc.tr;
        final book = PickupBook(demo: true);
        Place? picked;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            builder: (context, child) =>
                Directionality(textDirection: loc.textDirection, child: child!),
            home: Scaffold(
              body: Builder(
                builder: (context) => Column(
                  children: [
                    TextButton(
                      onPressed: () async {
                        picked = await Navigator.push<Place>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PickupPage(
                              loc: loc,
                              book: book,
                              center: const LatLng(23.55, 58.4),
                            ),
                          ),
                        );
                      },
                      child: Text(tr('pickup_address')),
                    ),
                    RewardsCard(loc),
                  ],
                ),
              ),
            ),
          ),
        );
        Future<void> tap(String key) async {
          final button = find.text(tr(key));
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
          await tester.tap(button);
          await tester.pumpAndSettle();
        }

        await tap('pickup_address');
        for (final slot in PickupSlot.values) {
          expect(find.text(tr(slot.label)), findsOneWidget);
        }
        expect(find.text(code == 'en' ? 'Sohar' : 'صحار'), findsOneWidget);
        await tap('pickup_home');
        expect(picked?.point, PickupSlot.home.sample);
        await tap('pickup_address');
        await tap('from_map');
        final map = find.byType(OmanRouteMap);
        expect(map, findsOneWidget);
        await tester.tapAt(tester.getCenter(map));
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pumpAndSettle();
        final pin = tester.widget<OmanRouteMap>(map);
        expect(pin.hasPickup, isTrue);
        await tap('confirm');
        expect(picked?.point, pin.fromPoint);
        for (final key in ['each_shipment_bonus', 'invite_friend_bonus']) {
          await tap(key);
          expect(find.text('TREENDS30'), findsOneWidget);
          expect(find.text(tr('reward_completed')), findsOneWidget);
          expect(find.text(tr('reward_first')), findsOneWidget);
          expect(find.text(tr('reward_share')), findsOneWidget);
          await tap('reward_ok');
          expect(find.byType(Dialog), findsNothing);
        }
        expect(tester.takeException(), isNull);
      },
    );
  }
}
