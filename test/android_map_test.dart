import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart'
    as maps;
import 'package:latlong2/latlong.dart';

import 'package:delivery_portal/shared/widgets/planner_basemap.dart';

class _Renderer extends Fake implements maps.GoogleMapsFlutterPlatform {
  maps.MapConfiguration? configuration;
  final moves = <Object>[];
  final firstMove = Completer<void>();
  bool disposed = false;
  bool hang = false;

  @override
  Widget buildViewWithConfiguration(
    int creationId,
    PlatformViewCreatedCallback created, {
    required maps.MapWidgetConfiguration widgetConfiguration,
    maps.MapConfiguration mapConfiguration = const maps.MapConfiguration(),
    maps.MapObjects mapObjects = const maps.MapObjects(),
  }) {
    configuration = mapConfiguration;
    WidgetsBinding.instance.addPostFrameCallback((_) => created(17));
    return const SizedBox.expand();
  }

  @override
  Future<void> init(int id) async {
    if (hang) await Completer<void>().future;
  }

  @override
  Future<void> moveCamera(maps.CameraUpdate update,
      {required int mapId}) async {
    expect(mapId, 17);
    moves.add(update.toJson());
    await firstMove.future;
  }

  @override
  void dispose({required int mapId}) {
    disposed = true;
  }
}

void main() {
  late _Renderer renderer;
  late MapController controller;
  int failures = 0;

  Future<void> mount(WidgetTester tester, {bool available = true}) async {
    renderer = _Renderer();
    controller = MapController();
    failures = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('masar/maps'),
      (call) async {
        expect(call.method, 'initialize');
        return available;
      },
    );
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: FlutterMap(
        mapController: controller,
        options: const MapOptions(
            initialCenter: LatLng(23.5, 58.4), initialZoom: 11),
        children: [
          PlannerBasemap(renderer: renderer, onFailure: () => failures++)
        ],
      ),
    ));
  }

  testWidgets('unconfigured SDK falls back once without creating a view',
      (tester) async {
    await mount(tester, available: false);
    await tester.pump(const Duration(seconds: 15));
    expect(failures, 1);
    expect(renderer.configuration, isNull);
  });

  testWidgets('unresponsive native view falls back after timeout',
      (tester) async {
    await mount(tester);
    renderer.hang = true;
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 13));
    expect(failures, 1);
  });

  testWidgets(
      'styled map follows the latest Flutter camera and releases the view',
      (tester) async {
    await mount(tester);
    await tester.pumpAndSettle();
    expect(renderer.configuration!.style, contains('#eceff6'));
    expect(renderer.configuration!.scrollGesturesEnabled, isFalse);
    controller.move(const LatLng(23.6, 58.5), 12);
    await tester.pump();
    controller.move(const LatLng(23.7, 58.6), 13);
    await tester.pump();
    expect(renderer.moves, hasLength(1));
    renderer.firstMove.complete();
    await tester.pumpAndSettle();
    expect(renderer.moves, hasLength(2));
    expect((renderer.moves.last as List).last, containsPair('zoom', 13));
    expect(failures, 0);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(renderer.disposed, isTrue);
  });
}
