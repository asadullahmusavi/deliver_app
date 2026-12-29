import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_maps_flutter_android/google_maps_flutter_android.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart'
    as maps;

import 'masar_map_style.dart';

bool get googleEnabled => Platform.isAndroid;

/// Only Android gets a platform view. The Flutter map remains the single owner
/// of gestures, stop validation, route overlays and the camera.
class PlannerBasemap extends StatefulWidget {
  const PlannerBasemap({required this.onFailure, this.renderer, super.key});
  final VoidCallback onFailure;
  @visibleForTesting
  final maps.GoogleMapsFlutterPlatform? renderer;

  @override
  State<PlannerBasemap> createState() => _PlannerBasemapState();
}

class _PlannerBasemapState extends State<PlannerBasemap> {
  static const channel = MethodChannel('masar/maps');
  static final style = jsonEncode(masarMapStyle);
  static int nextView = 0;
  final creationId = nextView++;
  late final renderer = widget.renderer ?? GoogleMapsFlutterAndroid();
  late maps.CameraPosition target;
  maps.CameraPosition? sent;
  Widget? view;
  int? mapId;
  bool updating = false;
  bool failed = false;
  Timer? deadline;

  @override
  void initState() {
    super.initState();
    // Keep SDK initialization and platform view construction off the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) initialize();
    });
  }

  Future<void> initialize() async {
    deadline = Timer(const Duration(seconds: 12), fallback);
    try {
      final available = await channel.invokeMethod<bool>('initialize');
      if (!mounted || failed) return;
      if (available != true) {
        fallback();
        return;
      }
      final native = renderer.buildViewWithConfiguration(
        creationId,
        onCreated,
        widgetConfiguration: maps.MapWidgetConfiguration(
          initialCameraPosition: target,
          textDirection: Directionality.of(context),
        ),
        mapConfiguration: maps.MapConfiguration(
          style: style,
          mapType: maps.MapType.normal,
          compassEnabled: false,
          buildingsEnabled: false,
          indoorViewEnabled: false,
          trafficEnabled: false,
          myLocationButtonEnabled: false,
          myLocationEnabled: false,
          mapToolbarEnabled: false,
          zoomControlsEnabled: false,
          zoomGesturesEnabled: false,
          rotateGesturesEnabled: false,
          tiltGesturesEnabled: false,
          scrollGesturesEnabled: false,
        ),
      );
      setState(() => view = native);
    } on Exception {
      fallback();
    }
  }

  Future<void> onCreated(int id) async {
    if (!mounted || failed) return;
    mapId = id;
    try {
      await renderer.init(id);
      if (!mounted || failed) return;
      deadline?.cancel();
      ready = true;
      syncCamera();
    } on Exception {
      fallback();
    }
  }

  bool ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final camera = MapCamera.of(context);
    target = maps.CameraPosition(
      target: maps.LatLng(camera.center.latitude, camera.center.longitude),
      zoom: camera.zoom,
    );
    syncCamera();
  }

  // Coalesce fast drags while the platform channel is busy. Always apply the
  // latest position, including a move made while the native view was loading.
  Future<void> syncCamera() async {
    final id = mapId;
    if (!ready || id == null || updating || failed) return;
    updating = true;
    try {
      while (mounted && sent != target) {
        sent = target;
        await renderer.moveCamera(
          maps.CameraUpdate.newCameraPosition(target),
          mapId: id,
        );
      }
    } on Exception {
      fallback();
    } finally {
      updating = false;
    }
  }

  void fallback() {
    if (!mounted || failed) return;
    failed = true;
    deadline?.cancel();
    widget.onFailure();
  }

  @override
  void dispose() {
    deadline?.cancel();
    if (mapId case final id?) renderer.dispose(mapId: id);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      IgnorePointer(child: view ?? const ColoredBox(color: Color(0xffeceff6)));
}
