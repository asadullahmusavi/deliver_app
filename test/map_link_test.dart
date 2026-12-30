import 'dart:async';

import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/live_scope.dart';
import 'package:delivery_portal/features/new_shipment/data/map_link.dart';
import 'package:delivery_portal/features/new_shipment/data/pickup_book.dart';
import 'package:delivery_portal/features/new_shipment/domain/oman_place.dart';
import 'package:delivery_portal/features/new_shipment/presentation/pickup_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

const short = 'https://maps.app.goo.gl/2QmeE2WtTMGC2baD9';
const muscat = 'https://maps.google.com?q=Madinat+Al+Ilam,+Muscat&ftid=example';

class _Links extends Fake implements ApiClient {
  final pending = Completer<Map<String, dynamic>>();
  int calls = 0;
  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) {
    expect(path, '/map-link');
    expect(data, {'url': short});
    calls++;
    return pending.future;
  }
}

void main() {
  test('Short links keep only the code and require a known host', () {
    expect(MapLink.shortUrl('$short?g_st=ic'), short);
    expect(
        MapLink.shortUrl('goo.gl/maps/xyz123'), 'https://goo.gl/maps/xyz123');
    expect(
        MapLink.shortUrl('https://maps.app.goo.gl.example.org/Xy12'), isNull);
    expect(MapLink.shortUrl('https://maps.app.goo.gl/abc/another'), isNull);
  });

  test('Named places never use the camera as a delivery point', () {
    const base = 'https://www.google.com/maps';
    const camera = '@23.584,58.408,12z';
    for (final link in [
      '$base/place/Salalah/$camera',
      '$base/search/Salalah/$camera',
      '$base/place/Salalah/@25.2048,55.2708,12z',
    ]) {
      expect(Place.coordinates(link), isEmpty);
      expect(Place.outsideRegion(link), isFalse);
      final result = MapLink.results(link, arabic: true).single;
      expect(result.name, 'صلالة');
      expect(result.point, const LatLng(17.019, 54.089));
    }
    expect(MapLink.results('$base/place/Unknown+store/$camera', arabic: false),
        isEmpty);
  });

  test('Explicit pins and coordinate targets take priority over the camera',
      () {
    const base = 'https://www.google.com/maps/place';
    const camera = '@23.584,58.408,12z';
    for (final link in [
      '$base/Salalah/$camera/data=!3d17.026!4d54.091',
      '$base/17.026%2C+54.091/$camera',
    ]) {
      expect(MapLink.results(link, arabic: false).single.point,
          const LatLng(17.026, 54.091));
    }
    const outside = '$base/Salalah/$camera/data=!3d25.2048!4d55.2708';
    expect(MapLink.results(outside, arabic: false), isEmpty);
    expect(Place.outsideRegion(outside), isTrue);
  });

  test('All offline suggestions carry administrative labels in both languages',
      () {
    for (final arabic in [false, true]) {
      for (final place in Place.search('', arabic: arabic)) {
        expect(place.wilayat, isNotEmpty);
        expect(place.governorateKey, isNotEmpty);
      }
    }
    expect(Place.search('Ruwi', arabic: false).single.wilayat, 'Muttrah');
    expect(Place.search('الخوير', arabic: true).single.wilayat, 'بوشر');
    expect(MapLink.results(muscat, arabic: true).single.name, 'مدينة الإعلام');
    expect(
        MapLink.results('https://maps.google.com?q=Unknown+store,+Muscat',
            arabic: false),
        isEmpty);
    expect(
        MapLink.results('https://maps.google.com?q=Sohar&data=!3d24.30!4d56.72',
                arabic: false)
            .single
            .point,
        const LatLng(24.30, 56.72));
  });

  for (final code in ['en', 'ar']) {
    testWidgets('Search and confirm a short link on the same page in $code',
        (tester) async {
      final api = _Links();
      final loc = AppLocaleController();
      await tester.runAsync(() => loc.load(Locale(code)));
      final book = PickupBook(demo: false);
      addTearDown(book.dispose);
      addTearDown(loc.dispose);
      Place? result;
      await tester.pumpWidget(LiveScope(
          client: api,
          child: MaterialApp(
            home: Builder(
                builder: (ctx) => TextButton(
                    onPressed: () async {
                      result = await Navigator.push<Place>(
                          ctx,
                          MaterialPageRoute(
                              builder: (_) => Directionality(
                                  textDirection: loc.textDirection,
                                  child: PickupPage(
                                      loc: loc,
                                      book: book,
                                      center: const LatLng(23.56, 58.41),
                                      destination: code == 'ar'))));
                    },
                    child: const Text('open'))),
          )));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'sohar');
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(
          find.text(code == 'en'
              ? 'Wilayat Sohar · Governorate North Al Batinah'
              : 'ولاية صحار · محافظة شمال الباطنة'),
          findsOneWidget);
      await tester.tap(find.text(loc.tr('location_link')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '$short?g_st=ic');
      await tester.pump();
      expect(api.calls, 1);
      expect(
          tester
              .widget<FilledButton>(
                  find.widgetWithText(FilledButton, loc.tr('confirm')))
              .onPressed,
          isNull);
      if (code == 'ar') {
        await tester.enterText(find.byType(TextField), '23.61,58.41');
        await tester.pump();
      }
      api.pending.complete({
        'url': 'https://www.google.com/maps/place/Madinat+Al+Ilam/@17,54,12z',
      });
      await tester.pumpAndSettle();
      if (code == 'en') {
        expect(find.text('Madinat Al Ilam'), findsOneWidget);
        expect(find.text(loc.tr('link_area_hint')), findsOneWidget);
      }
      expect(result, isNull);
      await tester.tap(find.text(loc.tr('confirm')));
      await tester.pumpAndSettle();
      expect(
          result?.point,
          code == 'en'
              ? const LatLng(23.60703, 58.48419)
              : const LatLng(23.61, 58.41));
    });
  }
}
