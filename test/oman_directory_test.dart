import 'package:delivery_portal/core/error/app_exception.dart';
import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/network/api_endpoints.dart';
import 'package:delivery_portal/core/network/live_scope.dart';
import 'package:delivery_portal/features/new_shipment/data/oman_directory_repository.dart';
import 'package:delivery_portal/features/new_shipment/data/pickup_book.dart';
import 'package:delivery_portal/features/new_shipment/domain/oman_place.dart';
import 'package:delivery_portal/features/new_shipment/presentation/pickup_page.dart';
import 'package:delivery_portal/shared/widgets/oman_route_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

const _response = {
  'governorates': [
    {
      'id': 1,
      'name_en': 'Muscat',
      'name_ar': 'مسقط',
      'wilayats': [
        {
          'id': 5,
          'name_en': 'Seeb',
          'name_ar': 'السيب',
          'areas': [
            {
              'id': 1003,
              'name_en': 'Example Park',
              'parent_id': 1002,
              'shipment_area': 'Al Khoudh'
            },
            {
              'id': 1002,
              'name_en': 'Example Street',
              'name_ar': 'شارع المثال',
              'parent_id': 28,
              'shipment_area': 'Al Khoudh',
              'latitude': 23.564,
              'longitude': 58.115
            },
            {
              'id': 28,
              'name_en': 'Al Khoudh',
              'name_ar': 'الخوض',
              'aliases': ['Al Khoud'],
              'latitude': 23.56444,
              'longitude': 58.11622
            },
            {
              'id': 33,
              'name_en': 'Al Seeb',
              'name_ar': 'السيب',
              'latitude': 23.67,
              'longitude': 58.19
            },
            {
              'id': 1004,
              'name_en': 'Al Khoudh Street',
              'parent_id': 33,
              'shipment_area': 'Al Seeb',
              'latitude': 23.565,
              'longitude': 58.12
            },
          ],
        },
        {
          'id': 4,
          'name_en': 'Bawshar',
          'name_ar': 'بوشر',
          'areas': [
            {
              'id': 1005,
              'name_en': 'Example City',
              'latitude': 23.58,
              'longitude': 58.41,
              'parent_id': 28
            },
          ],
        },
        {
          'id': 6,
          'name_en': 'Qurayyat',
          'name_ar': 'قريات',
          'areas': [
            {
              'id': 37,
              'name_en': 'Qurayyat',
              'name_ar': 'قريات',
              'latitude': 23.26298,
              'longitude': 58.92014
            },
            {
              'id': 36,
              'name_en': 'Fins',
              'name_ar': 'فنس',
              'latitude': 22.922108,
              'longitude': 59.196393
            },
          ],
        },
      ],
    },
    {
      'id': 3,
      'wilayats': [
        {
          'id': 33,
          'name_en': 'Sohar',
          'name_ar': 'صحار',
          'areas': [
            {
              'id': 152,
              'name_en': 'Sohar',
              'name_ar': 'صحار',
              'latitude': 24.34745,
              'longitude': 56.70937
            },
            {
              'id': 147,
              'name_en': 'Al Hambar',
              'name_ar': 'الهمبار',
              'latitude': 24.34051,
              'longitude': 56.74208
            },
            {
              'id': 145,
              'name_en': 'Al Batinah Industrial Area',
              'name_ar': 'منطقة الباطنة الصناعية',
              'latitude': 24.34745,
              'longitude': 56.70937,
              'approximate': true,
            },
            {
              'id': 146,
              'name_en': 'Example Area',
              'latitude': null,
              'longitude': null,
            },
            {
              'id': 149,
              'name_en': 'Al Tareef',
              'name_ar': 'الطريف',
              'latitude': 24.36001,
              'longitude': 56.71766
            },
          ],
        },
      ],
    },
  ],
};

class _Client extends Fake implements ApiClient {
  bool offline = false;
  int calls = 0;
  @override
  Future<Map<String, dynamic>> getJson(String path,
      {Map<String, dynamic>? queryParameters}) async {
    calls++;
    expect(path, ApiEndpoints.locations);
    expect(queryParameters, {'areas': 1});
    if (offline) throw const AppException(message: 'offline');
    return _response;
  }
}

void main() {
  final directory = OmanDirectory.parse(_response)!;
  List<Place> search(String text, {bool arabic = false}) =>
      directory.suggestions(text, arabic: arabic).matches;

  test('a city shows all its areas in either script without offline duplicates',
      () {
    for (final term in [
      'Seeb',
      'As Sib',
      'السيب',
      'Wilayat Al Seeb',
      'Seeb city'
    ]) {
      final results = search(term);
      expect(results.take(2).map((p) => p.name), ['Al Seeb', 'Al Khoudh']);
      expect(results.map((p) => p.areaId),
          unorderedEquals([33, 28, 1002, 1003, 1004]));
      expect(
          results.every((p) => p.cityId == 5 && p.cityName == 'Seeb'), isTrue);
    }
    expect(directory.cityCenter('Seeb', arabic: false)?.areaId, 33);
    for (final term in ['Muscat city', 'مَدِينَة مَسْقَط', 'Masqat']) {
      expect(search(term).map((p) => p.areaId),
          containsAll([28, 33, 1002, 1003, 1004, 1005]));
    }
    expect(search('Bousher').map((p) => p.name), ['Bawshar', 'Example City']);
    expect(search('Example City').single.areaId, 1005);
  });

  test(
      'a neighborhood lists its streets and landmarks separately from nearby pins',
      () {
    final suggestions = directory.suggestions('Al Khoud', arabic: false);
    expect(suggestions.matches.map((p) => p.areaId), [28, 1002, 1003]);
    expect(suggestions.nearby.map((p) => p.areaId), [1004]);
    // A street sharing the name belongs to a different neighborhood.
    expect(search('Al Khoudh').map((p) => p.areaId), [28, 1002, 1003]);
    expect(search('Al Khoudh Street').first.areaName, 'Al Seeb');
    final mixed = search('Seeb، الخوض Street', arabic: true);
    expect(mixed.map((p) => p.areaId), [1002, 1003]);
    final street = mixed.first;
    expect(street.name, 'شارع المثال');
    expect(street.parentName, 'الخوض');
    expect(street.point, const LatLng(23.564, 58.115));
    expect(street.areaId, 1002);
    expect(street.areaName, 'Al Khoudh');
    expect(street.cityName, 'Seeb');
    expect(street.explicitPin, isFalse);
    expect(
        search('الخَوْض', arabic: true).map((p) => p.areaId), [28, 1002, 1003]);
    expect(search('Example Street').map((p) => p.areaId), [1002, 1003]);
    final park = search('Example Park').single;
    expect(park.approximate, isTrue);
    expect(park.point, street.point);
    expect(park.explicitPin, isFalse);
    expect(
        directory.suggestions('Example Park', arabic: false).nearby, isEmpty);
    expect(search('Seeb Al Khoud').map((p) => p.areaId), [28, 1002, 1003]);
    expect(search('Muscat, Seeb, Khoud, Example Park').single.areaId, 1003);
  });

  test(
      'legacy or unavailable API leaves the offline catalog usable and retries',
      () async {
    expect(
        OmanDirectory.parse({
          'governorates': [
            {
              'id': 1,
              'wilayats': [
                {'id': 5, 'name_en': 'Seeb'}
              ]
            }
          ]
        }),
        isNull);
    final client = _Client()..offline = true;
    expect(await OmanDirectoryRepository.load(client), isNull);
    expect(Place.search('Seeb', arabic: false), isNotEmpty);
    client.offline = false;
    final first = OmanDirectoryRepository.load(client);
    final again = OmanDirectoryRepository.load(client);
    expect(await first, isNotNull);
    expect(await again, same(await first));
    expect(client.calls, 2);
  });

  Future<Place? Function()> openPicker(
    WidgetTester tester, {
    bool destination = true,
    bool arabic = false,
    _Client? client,
  }) async {
    final loc = AppLocaleController();
    final book = PickupBook(demo: false);
    addTearDown(loc.dispose);
    addTearDown(book.dispose);
    await tester.runAsync(() async {
      await loc.load(Locale(arabic ? 'ar' : 'en'));
      if (client != null) await OmanDirectoryRepository.load(client);
    });
    Place? selected;
    await tester.pumpWidget(LiveScope(
        client: client,
        child: MaterialApp(
            home: Builder(
                builder: (context) => Scaffold(
                        body: TextButton(
                      child: const Text('open'),
                      onPressed: () async {
                        selected = await Navigator.push<Place>(
                            context,
                            MaterialPageRoute(
                                builder: (_) => PickupPage(
                                    loc: loc,
                                    book: book,
                                    destination: destination,
                                    center: const LatLng(23.584, 58.408))));
                      },
                    ))))));
    await tester.tap(find.text('open'));
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    return () => selected;
  }

  testWidgets(
      'popular destination opens its areas and waits for a filtered choice',
      (tester) async {
    final selected = await openPicker(tester, client: _Client());
    await tester.tap(find.text('Sohar'));
    await tester.pumpAndSettle();
    expect(selected(), isNull);
    expect(find.widgetWithText(ListTile, 'Sohar'), findsNothing);
    expect(find.text('Al Hambar'), findsOneWidget);
    expect(find.text('Al Tareef'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Sohar Fins');
    await tester.pump();
    expect(find.text('Fins'), findsNothing);
    await tester.enterText(find.byType(TextField), 'Sohar Tar');
    await tester.pump();
    expect(find.text('Al Hambar'), findsNothing);
    await tester.tap(find.text('Al Tareef'));
    await tester.pumpAndSettle();
    expect(selected()?.cityId, 33);
    expect(selected()?.areaId, 149);
    expect(selected()?.areaName, 'Al Tareef');
  });

  testWidgets(
      'clearing or changing the city resets the list, Arabic keeps canonical IDs',
      (tester) async {
    final selected = await openPicker(tester, arabic: true, client: _Client());
    await tester.tap(find.text('صحار'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.clear));
    await tester.pumpAndSettle();
    await tester.tap(find.text('صحار'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'قريات');
    await tester.pump();
    await tester.tap(find.widgetWithText(ListTile, 'قريات'));
    await tester.pumpAndSettle();
    expect(selected(), isNull);
    expect(find.widgetWithText(ListTile, 'قريات'), findsNothing);
    await tester.tap(find.text('فنس'));
    await tester.pumpAndSettle();
    expect(selected()?.cityId, 6);
    expect(selected()?.areaId, 36);
    expect(selected()?.cityName, 'Qurayyat');
    expect(selected()?.areaName, 'Fins');
  });

  testWidgets('offline destinations still require an area', (tester) async {
    final selected = await openPicker(tester);
    await tester.tap(find.text('Sohar'));
    await tester.pumpAndSettle();
    expect(selected(), isNull);
    await tester.enterText(find.byType(TextField), 'Sohar Hambar');
    await tester.pump();
    await tester.tap(find.text('Al Hambar'));
    await tester.pumpAndSettle();
    expect(selected()?.wilayat, 'Sohar');
    expect(selected()?.name, 'Al Hambar');
  });

  testWidgets('pickup can still select a city directly', (tester) async {
    final selected =
        await openPicker(tester, destination: false, client: _Client());
    await tester.tap(find.text('Sohar'));
    await tester.pumpAndSettle();
    expect(selected()?.cityId, 33);
    expect(selected()?.areaId, 152);
  });

  test('legacy area uses its actual wilayat center without losing the area',
      () {
    final area = search('Example Area').single;
    expect(area.cityId, 33);
    expect(area.areaId, 146);
    expect(area.point, const LatLng(24.34745, 56.70937));
    expect(area.approximate, isTrue);
    expect(area.explicitPin, isFalse);
  });

  for (final approximate in [false, true]) {
    testWidgets(
        'named destination keeps its own ID without a map prompt, approximate=$approximate',
        (tester) async {
      final client = _Client();
      final selected = await openPicker(tester, client: client);
      await tester.enterText(find.byType(TextField), 'Al Khoud');
      await tester.pump();
      expect(client.calls, 1);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      final name = approximate ? 'Example Park' : 'Example Street';
      expect(find.textContaining('Approximate location for pricing'),
          findsOneWidget);
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
      expect(find.byType(OmanRouteMap), findsNothing);
      expect(selected()?.name, name);
      expect(selected()?.cityId, 5);
      expect(selected()?.areaId, approximate ? 1003 : 1002);
      expect(selected()?.areaName, 'Al Khoudh');
      expect(selected()?.cityName, 'Seeb');
      expect(selected()?.point, const LatLng(23.564, 58.115));
      expect(selected()?.approximate, approximate);
      expect(selected()?.explicitPin, isFalse);
      expect(client.calls, 1);
    });
  }

  testWidgets(
      'server estimate stays marked on an Arabic pickup without a map prompt',
      (tester) async {
    final selected = await openPicker(tester,
        client: _Client(), arabic: true, destination: false);
    await tester.enterText(find.byType(TextField), 'منطقة الباطنة الصناعية');
    await tester.pump();
    expect(find.textContaining('موقع تقريبي'), findsOneWidget);
    await tester.tap(find.widgetWithText(ListTile, 'منطقة الباطنة الصناعية'));
    await tester.pumpAndSettle();
    expect(selected()?.areaId, 145);
    expect(selected()?.areaName, 'Al Batinah Industrial Area');
    expect(selected()?.approximate, isTrue);
    expect(selected()?.explicitPin, isFalse);
    expect(find.byType(OmanRouteMap), findsNothing);
  });

  testWidgets('coordinate links can still be entered and confirmed',
      (tester) async {
    final selected = await openPicker(tester, client: _Client());
    await tester.tap(find.byIcon(Icons.link));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byType(TextField), 'https://www.google.com/maps?q=23.57,58.11');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(selected()?.point, const LatLng(23.57, 58.11));
    expect(selected()?.approximate, isFalse);
    expect(selected()?.areaId, isNull);
  });

  testWidgets('manual map selection is still available as an explicit pin',
      (tester) async {
    final selected = await openPicker(tester, client: _Client());
    await tester.tap(find.byIcon(Icons.my_location));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull);
    final map = tester.widget<OmanRouteMap>(find.byType(OmanRouteMap));
    map.onToChanged!(const LatLng(23.57, 58.11));
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(selected()?.point, const LatLng(23.57, 58.11));
    expect(selected()?.approximate, isFalse);
    expect(selected()?.explicitPin, isTrue);
    expect(selected()?.areaId, isNull);
  });
}
