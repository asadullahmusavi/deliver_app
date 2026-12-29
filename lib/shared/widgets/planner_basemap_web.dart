import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:web/web.dart' as web;

const _apiKey = String.fromEnvironment('GOOGLE_MAPS_WEB_KEY');
const googleEnabled = _apiKey != '';

@JS('google.maps.Map')
extension type _GoogleMap._(JSObject _) implements JSObject {
  external _GoogleMap(web.HTMLElement element, JSObject options);
  external void moveCamera(JSObject camera);
}

@JS('gm_authFailure')
external set _authFailure(JSFunction callback);

@JS('masarGoogleReady')
external set _onReady(JSFunction callback);

/// Load once per page. Authentication and network failures return the planner
/// to the bundled tile renderer without changing the selected stops.
class _Loader {
  static final failed = ValueNotifier(false);
  static final ready = _load();
  static Future<void> _load() {
    final completer = Completer<void>();
    void finish({bool error = false}) {
      if (error) failed.value = true;
      if (!completer.isCompleted) completer.complete();
    }

    _authFailure = (() => finish(error: true)).toJS;
    _onReady = (() => finish()).toJS;
    final script = web.HTMLScriptElement()
      ..async = true
      ..src = Uri.https('maps.googleapis.com', '/maps/api/js', {
        'key': _apiKey,
        'loading': 'async',
        'callback': 'masarGoogleReady',
        'v': 'quarterly',
      }).toString();
    script.onError.first.then((_) => finish(error: true));
    web.document.head!.appendChild(script);
    return completer.future.timeout(const Duration(seconds: 12),
        onTimeout: () => finish(error: true));
  }
}

/// FlutterMap owns hit testing, camera constraints, routing and draggable pins.
/// The Google map is a north-up, fractional-zoom background in the same projection.
class PlannerBasemap extends StatefulWidget {
  const PlannerBasemap({required this.onFailure, super.key});
  final VoidCallback onFailure;
  @override
  State<PlannerBasemap> createState() => _PlannerBasemapState();
}

class _PlannerBasemapState extends State<PlannerBasemap> {
  _GoogleMap? _map;
  late MapCamera _camera;

  @override
  void initState() {
    super.initState();
    _Loader.failed.addListener(_fallback);
  }

  void _fallback() {
    if (mounted) widget.onFailure();
  }

  @override
  void dispose() {
    _Loader.failed.removeListener(_fallback);
    _map = null;
    super.dispose();
  }

  Map<String, Object> get _position => {
        'center': {
          'lat': _camera.center.latitude,
          'lng': _camera.center.longitude
        },
        'zoom': _camera.zoom,
      };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _camera = MapCamera.of(context);
    _map?.moveCamera(_position.jsify() as JSObject);
  }

  Future<void> _attach(Object node) async {
    final element = node as web.HTMLDivElement;
    element.style
      ..width = '100%'
      ..height = '100%'
      ..pointerEvents = 'none';
    await _Loader.ready;
    if (!mounted) return;
    if (_Loader.failed.value) {
      _fallback();
      return;
    }
    try {
      _map = _GoogleMap(
          element,
          {
            ..._position,
            'disableDefaultUI': true,
            'keyboardShortcuts': false,
            'gestureHandling': 'none',
            'clickableIcons': false,
            'isFractionalZoomEnabled': true,
            'styles': [
              {
                'featureType': 'all',
                'elementType': 'geometry',
                'stylers': [
                  {'color': '#eceff6'}
                ]
              },
              {
                'featureType': 'water',
                'elementType': 'geometry',
                'stylers': [
                  {'color': '#dae6fc'}
                ]
              },
              {
                'featureType': 'road',
                'elementType': 'geometry',
                'stylers': [
                  {'color': '#ffffff'}
                ]
              },
              {
                'featureType': 'road.local',
                'elementType': 'geometry',
                'stylers': [
                  {'visibility': 'simplified'}
                ]
              },
              {
                'elementType': 'labels.text.fill',
                'stylers': [
                  {'color': '#475069'}
                ]
              },
              for (final feature in [
                'poi',
                'transit',
                'road.local',
                'administrative.land_parcel'
              ])
                {
                  'featureType': feature,
                  'elementType': 'labels',
                  'stylers': [
                    {'visibility': 'off'}
                  ]
                },
            ]
          }.jsify() as JSObject);
    } catch (_) {
      _fallback();
    }
  }

  @override
  Widget build(BuildContext context) =>
      HtmlElementView.fromTagName(tagName: 'div', onElementCreated: _attach);
}
