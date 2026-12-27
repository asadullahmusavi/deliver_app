import 'dart:async';

import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/theme/app_theme.dart';
import 'package:delivery_portal/features/new_shipment/presentation/place_picker.dart';
import 'package:delivery_portal/shared/widgets/oman_route_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

const _channel = MethodChannel('masar/location');

Future<AppLocaleController> _setup(WidgetTester tester, String language) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(320, 568);
  addTearDown(tester.view.reset);
  final loc = AppLocaleController();
  addTearDown(loc.dispose);
  await tester.runAsync(() => loc.load(Locale(language)));
  return loc;
}

Future<AppLocaleController> _showMap(
    WidgetTester tester, Future<Object?> Function(MethodCall) answer) async {
  final loc = await _setup(tester, 'en');
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(_channel, answer);
  addTearDown(() => messenger.setMockMethodCallHandler(_channel, null));
  const base = LatLng(23.556, 58.405);
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(
      body: SizedBox(
        height: 238,
        child: OmanRouteMap(
          tr: loc.tr,
          insets: const EdgeInsets.only(top: 46),
          fromPoint: base,
          toPoint: base,
          hasDestination: false,
          onFromChanged: (_) => fail('Unexpected pickup change'),
          onToChanged: (_) => fail('Unexpected destination change'),
        ),
      ),
    ),
  ));
  await tester.pumpAndSettle();
  return loc;
}

void main() {
  testWidgets('Only the location control requests a fix and both pins are safe',
      (tester) async {
    final reply = Completer<List<double>>();
    int reads = 0;
    final loc = await _showMap(tester, (call) async {
      expect(call.method, 'current');
      reads++;
      return reply.future;
    });
    MapCamera camera() => tester
        .widget<FlutterMap>(find.byType(FlutterMap))
        .mapController!
        .camera;
    final initial = camera().center;
    expect(reads, 0);
    await tester.tap(find.byTooltip(loc.tr('map_my_location')));
    await tester.pump();
    expect(reads, 1);
    expect(find.byTooltip(loc.tr('map_locating')), findsOneWidget);
    reply.complete([24.347, 56.708]);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('device-position')), findsOneWidget);
    expect(camera().center.latitude, closeTo(24.347, .002));
    expect(camera().center.longitude, closeTo(56.708, .002));
    await tester.tap(find.byTooltip(loc.tr('map_fit_route')));
    await tester.pumpAndSettle();
    expect(camera().center.latitude, closeTo(initial.latitude, .0001));
    expect(camera().center.longitude, closeTo(initial.longitude, .0001));
    expect(reads, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('A missing or out-of-area fix never moves the map',
      (tester) async {
    final replies = <Object>[
      PlatformException(code: 'denied'),
      PlatformException(code: 'timeout'),
      [0.0, 0.0],
      PlatformException(code: 'unavailable'),
    ];
    final loc = await _showMap(tester, (_) async {
      final next = replies.removeAt(0);
      if (next is PlatformException) throw next;
      return next;
    });
    for (final error in ['denied', 'timeout', 'outside', 'unavailable']) {
      await tester.tap(find.byIcon(Icons.my_location));
      await tester.pumpAndSettle();
      expect(find.text(loc.tr('map_location_$error')), findsOneWidget);
      expect(find.byKey(const ValueKey('device-position')), findsNothing);
      await tester.tap(find.text(loc.tr('close')));
      await tester.pumpAndSettle();
    }
    expect(replies, isEmpty);
  });

  test('Bilingual and alternate spellings agree on the same pin', () {
    for (final name in [' صحار ', 'صُحَار', 'صـحار', 'Suhar', 'SOHAR']) {
      final match = Place.search(name, arabic: true).single;
      expect(match.name, 'صحار');
      expect(match.point, const LatLng(24.347, 56.708));
      expect(Place.search(name, arabic: false).single.name, 'Sohar');
    }
    expect(Place.search('مسقط', arabic: false).single.name, 'Muscat');
    expect(Place.search('نزوي', arabic: true).single.name, 'نزوى');
    expect(Place.search('صلاله', arabic: true).single.name, 'صلالة');
    expect(Place.search('ابراء', arabic: false).single.name, 'Ibra');
    expect(Place.parse('٢٤٫٣٤٧، ٥٦٫٧٠٨')!.point, const LatLng(24.347, 56.708));
    expect(Place.parse('124.347,56.708'), isNull);
  });

  testWidgets('The Arabic tutorial example is selectable on a small screen',
      (tester) async {
    final loc = await _setup(tester, 'ar');
    Place? chosen;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Builder(
            builder: (context) => TextButton(
                  onPressed: () async {
                    chosen = await showDialog<Place>(
                      context: context,
                      builder: (_) => Directionality(
                        textDirection: TextDirection.rtl,
                        child: PlacePicker(loc, false),
                      ),
                    );
                  },
                  child: const Text('Search'),
                )),
      ),
    ));
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'صحار');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'صحار'));
    await tester.pumpAndSettle();
    expect(chosen?.name, 'صحار');
    expect(chosen?.point, const LatLng(24.347, 56.708));
  });
}
