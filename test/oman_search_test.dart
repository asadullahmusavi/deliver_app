import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/features/new_shipment/data/pickup_book.dart';
import 'package:delivery_portal/features/new_shipment/domain/oman_place.dart';
import 'package:delivery_portal/features/new_shipment/presentation/pickup_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  test('Muscat shows the city, its wilayats, then localities', () {
    final places = Place.search('Muscat', arabic: false);
    expect(places.first.name, 'Muscat');
    expect(places.length, greaterThan(300));
    expect(places.take(6).map((p) => p.name),
        containsAll(['Seeb', 'Bawshar', 'Muttrah']));
    expect(places.map((p) => p.name),
        containsAll(['Al Hail North', 'Al Khuwair South', 'Ruwi']));
    expect(places.every((p) => p.governorateKey == 'pickup_muscat'), isTrue);
    expect(Place.search('مَسْقَط', arabic: true).map((p) => p.point),
        orderedEquals(places.map((p) => p.point)));
    expect(Place.search('Masqat', arabic: false).length, places.length);
    expect(
        Place.search('ولاية مسقط', arabic: false)
            .every((p) => p.wilayat == 'Muscat'),
        isTrue);
  });

  test('district aliases expand to villages, mixed terms narrow the list', () {
    final places = Place.search('Bousher', arabic: false);
    expect(places.first.name, 'Bawshar');
    expect(places.length, greaterThan(30));
    expect(places.every((p) => p.wilayat == 'Bawshar'), isTrue);
    expect(
        Place.search('Wilayat As Seeb', arabic: false).length, greaterThan(20));
    expect(
        Place.search('ولاية السيب', arabic: false)
            .every((p) => p.wilayat == 'Seeb'),
        isTrue);
    final result =
        Place.search('مسقط، السيب، North Al Hail', arabic: true).single;
    expect(result.name, 'الحيل الشمالية');
    expect(result.wilayat, 'السيب');
    expect(result.alternative, 'Al Hail North');
    expect(result.point, const LatLng(23.64933, 58.22373));
    expect(Place.search('North Al Hail, Sohar', arabic: false), isEmpty);
    expect(Place.search('Kabul', arabic: false), isEmpty);
  });

  test('other governorates and cities also include their localities', () {
    for (final (name, key) in [
      ('شمال الباطنة', 'pickup_batinah'),
      ('Dhofar', 'pickup_dhofar'),
      ('Suhar', 'pickup_batinah'),
      ('Nizwa', 'pickup_dakhiliyah'),
    ]) {
      final results = Place.search(name, arabic: false);
      expect(results.length, greaterThan(20), reason: name);
      expect(results.every((p) => p.governorateKey == key), isTrue,
          reason: name);
    }
    // Popular cards and map links still look up a single exact center.
    expect(Place.search('', arabic: false).length, lessThan(100));
    expect(Place.namedArea('Seeb', arabic: false).single.point,
        const LatLng(23.670, 58.189));
  });

  test('nearby suggestions stay separate and never mix up homonyms', () {
    final results = Place.suggestions('Al Khuwair', arabic: false);
    expect(
        results.matches.map((p) => p.name),
        containsAllInOrder(
            ['Al Khuwair', 'Al Khuwair North', 'Al Khuwair South']));
    final center = results.matches.first;
    const distance = Distance();
    expect(results.nearby, isNotEmpty);
    for (final place in results.nearby) {
      expect(place.wilayat, center.wilayat);
      expect(distance(center.point, place.point), lessThanOrEqualTo(5000));
      expect(results.matches.map((p) => p.point), isNot(contains(place.point)));
    }
    final ambiguous = Place.suggestions('Al Khoud', arabic: false);
    final pins = ambiguous.matches
        .where((p) => p.name == 'Al Khoud')
        .map((p) => p.point);
    expect(pins.toSet().length, greaterThanOrEqualTo(2));
    expect(ambiguous.nearby, isEmpty);
    expect(Place.suggestions('الخوير', arabic: true).nearby, isEmpty);
    expect(Place.suggestions('Ruw', arabic: false).nearby, isEmpty);
  });

  for (final destination in [false, true]) {
    testWidgets(
        'lazily renders name search and returns the chosen pin, destination=$destination',
        (tester) async {
      final loc = AppLocaleController();
      final book = PickupBook(demo: false);
      addTearDown(loc.dispose);
      addTearDown(book.dispose);
      await tester.runAsync(() => loc.load(const Locale('en')));
      Place? selected;
      await tester.pumpWidget(MaterialApp(
          home: Builder(
        builder: (context) => Scaffold(
            body: TextButton(
          onPressed: () async {
            selected = await Navigator.push<Place>(
                context,
                MaterialPageRoute(
                  builder: (_) => PickupPage(
                    loc: loc,
                    book: book,
                    destination: destination,
                    center: const LatLng(23.584, 58.408),
                  ),
                ));
          },
          child: const Text('open'),
        )),
      )));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final field = find.byType(TextField);
      await tester.enterText(field, 'Muscat');
      await tester.pumpAndSettle();
      expect(find.text('Muscat'), findsWidgets);
      expect(find.byType(ListTile).evaluate().length, lessThan(30));
      await tester.enterText(field, 'Al Khoud');
      await tester.pumpAndSettle();
      expect(find.textContaining('23.56444, 58.11622'), findsOneWidget);
      expect(find.textContaining('23.62804, 58.19841'), findsOneWidget);
      await tester.tap(find.textContaining('23.56444, 58.11622'));
      await tester.pumpAndSettle();
      expect(selected?.name, 'Al Khoud');
      expect(selected?.point, const LatLng(23.56444, 58.11622));
    });
  }
}
