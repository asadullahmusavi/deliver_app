import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../../core/theme/app_palette.dart';

class OmanBranchPin {
  const OmanBranchPin({
    required this.id,
    required this.code,
    required this.name,
    required this.point,
    required this.distanceKm,
    required this.color,
    this.isSelected = false,
  });

  final String id;
  final String code;
  final String name;
  final LatLng point;
  final double distanceKm;
  final Color color;
  final bool isSelected;
}

class OmanRouteResult {
  const OmanRouteResult({
    required this.points,
    required this.distanceKm,
    required this.durationMinutes,
    required this.isEstimated,
  });

  final List<LatLng> points;
  final double distanceKm;
  final double durationMinutes;
  final bool isEstimated;
}

class OsrmRouteClient {
  OsrmRouteClient._();

  static final Map<String, OmanRouteResult> _cache = <String, OmanRouteResult>{};
  static const Distance _haversine = Distance();

  static Future<OmanRouteResult> fetchRoute(
    LatLng origin,
    LatLng destination, {
    http.Client? client,
  }) async {
    final String key =
        '${origin.latitude.toStringAsFixed(4)},${origin.longitude.toStringAsFixed(4)}->'
        '${destination.latitude.toStringAsFixed(4)},${destination.longitude.toStringAsFixed(4)}';
    final OmanRouteResult? cached = _cache[key];
    if (cached != null) return cached;

    final Uri uri = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/'
      '${origin.longitude},${origin.latitude};${destination.longitude},${destination.latitude}'
      '?overview=full&geometries=geojson',
    );

    final http.Client httpClient = client ?? http.Client();
    final bool ownsClient = client == null;
    try {
      final http.Response res = await httpClient
          .get(uri, headers: const <String, String>{'Accept': 'application/json'})
          .timeout(const Duration(seconds: 6));

      if (res.statusCode == 200) {
        final Map<String, dynamic> body =
            jsonDecode(res.body) as Map<String, dynamic>;
        final List<dynamic>? routes = body['routes'] as List<dynamic>?;
        if (routes != null && routes.isNotEmpty) {
          final Map<String, dynamic> route =
              routes.first as Map<String, dynamic>;
          final Map<String, dynamic> geometry =
              route['geometry'] as Map<String, dynamic>;
          final List<dynamic> coords =
              geometry['coordinates'] as List<dynamic>;

          final List<LatLng> pts = coords
              .map((dynamic c) {
                final List<dynamic> pair = c as List<dynamic>;
                return LatLng(
                  (pair[1] as num).toDouble(),
                  (pair[0] as num).toDouble(),
                );
              })
              .toList(growable: false);

          if (pts.length >= 2) {
            final double distKm =
                ((route['distance'] as num?)?.toDouble() ?? 0) / 1000.0;
            final double mins =
                ((route['duration'] as num?)?.toDouble() ?? 0) / 60.0;
            final OmanRouteResult result = OmanRouteResult(
              points: pts,
              distanceKm: distKm,
              durationMinutes: mins,
              isEstimated: false,
            );
            _cache[key] = result;
            return result;
          }
        }
      }
    } catch (_) {
      // Fall back to straight-line estimate when offline or rate-limited.
    } finally {
      if (ownsClient) httpClient.close();
    }

    final double directKm = _haversine.as(LengthUnit.Kilometer, origin, destination);
    final OmanRouteResult fallback = OmanRouteResult(
      points: <LatLng>[origin, destination],
      distanceKm: directKm,
      durationMinutes: (directKm / 45.0) * 60.0,
      isEstimated: true,
    );
    _cache[key] = fallback;
    return fallback;
  }
}

class OmanRouteMap extends StatefulWidget {
  const OmanRouteMap({
    required this.fromPoint,
    required this.toPoint,
    this.branches = const <OmanBranchPin>[],
    this.fromLabel = 'From',
    this.toLabel = '1',
    this.onMapTap,
    this.onSelectBranch,
    this.onRouteComputed,
    super.key,
  });

  final LatLng fromPoint;
  final LatLng toPoint;
  final List<OmanBranchPin> branches;
  final String fromLabel;
  final String toLabel;
  final ValueChanged<LatLng>? onMapTap;
  final ValueChanged<String>? onSelectBranch;
  final ValueChanged<OmanRouteResult>? onRouteComputed;

  @override
  State<OmanRouteMap> createState() => _OmanRouteMapState();
}

class _OmanRouteMapState extends State<OmanRouteMap> {
  final MapController _mapController = MapController();
  OmanRouteResult? _route;
  int _requestToken = 0;
  bool _ready = false;

  static final LatLngBounds _omanBounds = LatLngBounds(
    const LatLng(16.3, 51.8),
    const LatLng(26.4, 59.9),
  );

  @override
  void initState() {
    super.initState();
    _loadRoute();
  }

  @override
  void didUpdateWidget(covariant OmanRouteMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool coordsChanged =
        oldWidget.fromPoint != widget.fromPoint ||
        oldWidget.toPoint != widget.toPoint;
    if (coordsChanged) {
      _loadRoute();
      _fitRouteCamera();
    } else if (oldWidget.branches.length != widget.branches.length) {
      _fitRouteCamera();
    }
  }

  Future<void> _loadRoute() async {
    final int token = ++_requestToken;
    final OmanRouteResult result = await OsrmRouteClient.fetchRoute(
      widget.fromPoint,
      widget.toPoint,
    );
    if (!mounted || token != _requestToken) return;
    setState(() => _route = result);
    widget.onRouteComputed?.call(result);
  }

  void _fitRouteCamera() {
    if (!_ready) return;
    final List<LatLng> points = <LatLng>[widget.fromPoint, widget.toPoint];
    for (final OmanBranchPin b in widget.branches) {
      if (b.isSelected) points.add(b.point);
    }
    final LatLngBounds bounds = LatLngBounds.fromPoints(points);
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: const EdgeInsets.fromLTRB(64, 96, 360, 120),
      ),
    );
  }

  void _zoomBy(double delta) {
    if (!_ready) return;
    final MapCamera cam = _mapController.camera;
    final double nextZoom = (cam.zoom + delta).clamp(5.5, 17.5);
    _mapController.move(cam.center, nextZoom);
  }

  @override
  Widget build(BuildContext context) {
    final OmanRouteResult? route = _route;
    final List<LatLng> polyPoints =
        route?.points ?? <LatLng>[widget.fromPoint, widget.toPoint];
    final bool isFallback = route == null || route.isEstimated;

    return Stack(
      children: <Widget>[
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: LatLng(
              (widget.fromPoint.latitude + widget.toPoint.latitude) / 2,
              (widget.fromPoint.longitude + widget.toPoint.longitude) / 2,
            ),
            initialZoom: 12.2,
            minZoom: 5.5,
            maxZoom: 17.5,
            cameraConstraint: CameraConstraint.contain(bounds: _omanBounds),
            onMapReady: () {
              _ready = true;
              _fitRouteCamera();
            },
            onTap: (TapPosition _, LatLng latLng) {
              widget.onMapTap?.call(latLng);
            },
          ),
          children: <Widget>[
            TileLayer(
              urlTemplate:
                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.treends.delivery_portal',
              maxNativeZoom: 19,
            ),
            PolylineLayer(polylines: <Polyline>[
                // ignore: prefer_const_constructors
                Polyline(points: polyPoints,
                  strokeWidth: isFallback ? 3.0 : 4.5,
                  color: isFallback ? AppPalette.navy : AppPalette.blue,
                  pattern: isFallback
                      ? StrokePattern.dashed(segments: <double>[8, 7])
                      // ignore: prefer_const_constructors
                      : StrokePattern.solid(),
                ),
              ],
            ),
            MarkerLayer(
              markers: <Marker>[
                ...widget.branches.map(
                  (OmanBranchPin branch) => Marker(
                    point: branch.point,
                    width: 68,
                    height: 50,
                    child: GestureDetector(
                      onTap: () => widget.onSelectBranch?.call(branch.id),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Container(
                            width: branch.isSelected ? 30 : 26,
                            height: branch.isSelected ? 30 : 26,
                            decoration: BoxDecoration(
                              color: branch.color,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.white,
                                width: branch.isSelected ? 2.5 : 1.5,
                              ),
                              boxShadow: const <BoxShadow>[
                                BoxShadow(
                                  color: Color(0x330A1434),
                                  blurRadius: 8,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              branch.code,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.94),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${branch.distanceKm.toStringAsFixed(1)} km',
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: AppPalette.navy,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Marker(
                  point: widget.fromPoint,
                  width: 72,
                  height: 36,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppPalette.navy,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      widget.fromLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                Marker(
                  point: widget.toPoint,
                  width: 40,
                  height: 40,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppPalette.blue,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2.5),
                      boxShadow: const <BoxShadow>[
                        BoxShadow(
                          color: Color(0x3D1E63E9),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      widget.toLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        Positioned(
          left: 14,
          bottom: 112,
          child: Column(
            children: <Widget>[
              _MapControlButton(
                icon: Icons.add,
                onTap: () => _zoomBy(1.0),
              ),
              const SizedBox(height: 6),
              _MapControlButton(
                icon: Icons.remove,
                onTap: () => _zoomBy(-1.0),
              ),
              const SizedBox(height: 6),
              _MapControlButton(
                icon: Icons.fit_screen_outlined,
                onTap: _fitRouteCamera,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MapControlButton extends StatelessWidget {
  const _MapControlButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppPalette.surface,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppPalette.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(icon, size: 18, color: AppPalette.navy),
        ),
      ),
    );
  }
}