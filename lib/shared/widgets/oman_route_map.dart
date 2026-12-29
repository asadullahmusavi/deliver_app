import 'dart:async';
import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../core/location/current_location.dart';
import '../../core/location/location_fix.dart';
import '../../core/theme/app_colors.dart';
import 'portal_tiles.dart';
import 'planner_basemap.dart'
    if (dart.library.js_interop) 'planner_basemap_web.dart';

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

  static const Distance _haversine = Distance();

  static Future<OmanRouteResult> fetchRoute(
    LatLng origin,
    LatLng destination, {
    http.Client? client,
    bool allowNetwork = false,
  }) async {
    // Pin changes and hover previews never make a third-party route request.
    if (!allowNetwork) return estimate(origin, destination);
    String approximate(LatLng p) =>
        '${p.longitude.toStringAsFixed(3)},${p.latitude.toStringAsFixed(3)}';
    final Uri uri = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/'
      '${approximate(origin)};${approximate(destination)}'
      '?overview=full&geometries=geojson',
    );

    final http.Client httpClient = client ?? http.Client();
    final bool ownsClient = client == null;
    try {
      final http.Response res = await httpClient.get(uri,
          headers: const <String, String>{
            'Accept': 'application/json'
          }).timeout(const Duration(seconds: 6));

      if (res.statusCode == 200) {
        final Map<String, dynamic> body =
            jsonDecode(res.body) as Map<String, dynamic>;
        final List<dynamic>? routes = body['routes'] as List<dynamic>?;
        if (routes != null && routes.isNotEmpty) {
          final Map<String, dynamic> route =
              routes.first as Map<String, dynamic>;
          final Map<String, dynamic> geometry =
              route['geometry'] as Map<String, dynamic>;
          final List<dynamic> coords = geometry['coordinates'] as List<dynamic>;

          final List<LatLng> pts = coords.map((dynamic c) {
            final List<dynamic> pair = c as List<dynamic>;
            return LatLng(
              (pair[1] as num).toDouble(),
              (pair[0] as num).toDouble(),
            );
          }).toList(growable: false);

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
            return result;
          }
        }
      }
    } catch (_) {
      // Fall back to straight-line estimate when offline or rate-limited.
    } finally {
      if (ownsClient) httpClient.close();
    }

    return estimate(origin, destination);
  }

  static OmanRouteResult estimate(LatLng origin, LatLng destination) {
    final double directKm =
        _haversine.as(LengthUnit.Kilometer, origin, destination);
    return OmanRouteResult(
      points: <LatLng>[origin, destination],
      distanceKm: directKm,
      durationMinutes: (directKm / 45.0) * 60.0,
      isEstimated: true,
    );
  }
}

class OmanRouteMap extends StatefulWidget {
  const OmanRouteMap({
    required this.fromPoint,
    required this.tr,
    this.hasPickup = true,
    this.hasDestination = true,
    this.routeToBranch = false,
    this.insets = EdgeInsets.zero,
    required this.toPoint,
    this.branches = const <OmanBranchPin>[],
    this.fromLabel = 'From',
    this.toLabel = '1',
    this.selectionMode = 'to',
    this.onSelectionModeChanged,
    this.selectedPinId,
    this.onSelectPin,
    this.onFromChanged,
    this.onToChanged,
    this.onBranchMoved,
    this.onMapTap,
    this.onSelectBranch,
    this.onRouteComputed,
    super.key,
  });

  // Pixels covered by floating controls. Fit pins to the usable map viewport.
  final EdgeInsets insets;
  // The planner supplies an initial map center even before pickup is chosen.
  final bool hasPickup;
  final bool hasDestination;
  final bool routeToBranch;
  bool get _hasBothStops => hasPickup && hasDestination;
  LatLng get _singleCenter =>
      !hasPickup && hasDestination ? toPoint : fromPoint;

  LatLng? get routeDestination {
    if (!_hasBothStops) return null;
    return routeToBranch
        ? branches.where((pin) => pin.isSelected).firstOrNull?.point
        : toPoint;
  }

  final String Function(String) tr;
  final LatLng fromPoint;
  final LatLng toPoint;
  final List<OmanBranchPin> branches;
  final String fromLabel;
  final String toLabel;
  final String selectionMode;
  final ValueChanged<String>? onSelectionModeChanged;
  final String? selectedPinId;
  final ValueChanged<String>? onSelectPin;
  final ValueChanged<LatLng>? onFromChanged;
  final ValueChanged<LatLng>? onToChanged;
  final void Function(String branchId, LatLng newPoint)? onBranchMoved;
  final ValueChanged<LatLng>? onMapTap;
  final ValueChanged<String>? onSelectBranch;
  final ValueChanged<OmanRouteResult>? onRouteComputed;

  @override
  State<OmanRouteMap> createState() => _OmanRouteMapState();
}

class _OmanRouteMapState extends State<OmanRouteMap> {
  bool _google = googleEnabled;
  final MapController _mapController = MapController();
  OmanRouteResult? _route;
  int _requestToken = 0;
  bool _ready = false;
  bool _locating = false;
  LocationFix? _deviceFix;
  Timer? _clearFix;

  String? _draggingPinId;
  LatLng? _dragAnchorPoint;
  Offset _dragScreenOffset = Offset.zero;
  LatLng? _dragLivePoint;

  bool _isDrawingRoute = false;
  LatLng? _rubberBandEnd;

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
    final bool coordsChanged = oldWidget.hasPickup != widget.hasPickup ||
        oldWidget.hasDestination != widget.hasDestination ||
        oldWidget.fromPoint != widget.fromPoint ||
        oldWidget.toPoint != widget.toPoint ||
        oldWidget.routeDestination != widget.routeDestination;
    if (coordsChanged) {
      _route = null;
      if (!widget._hasBothStops || oldWidget.toPoint != widget.toPoint) {
        _isDrawingRoute = false;
        _rubberBandEnd = null;
      }
      _loadRoute();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _draggingPinId == null) _fitRouteCamera();
      });
    } else if (oldWidget.branches.length != widget.branches.length ||
        oldWidget.insets != widget.insets ||
        oldWidget.branches.where((pin) => pin.isSelected).firstOrNull?.id !=
            widget.branches.where((pin) => pin.isSelected).firstOrNull?.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _draggingPinId == null) _fitRouteCamera();
      });
    }
  }

  @override
  void dispose() {
    _clearFix?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _confirmRoadRoute() async {
    final token = _requestToken;
    final tr = widget.tr;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: Text(tr('show_road_route')),
        content: Text(tr('share_road_route')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(tr('close'))),
          FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(tr('share_once'))),
        ],
      ),
    );
    if (confirmed == true && mounted && _requestToken == token) {
      await _loadRoute(allowNetwork: true);
    }
  }

  Future<void> _loadRoute({bool allowNetwork = false}) async {
    final int token = ++_requestToken;
    final destination = widget.routeDestination;
    if (destination == null) return;
    final OmanRouteResult result = await OsrmRouteClient.fetchRoute(
      widget.fromPoint,
      destination,
      allowNetwork: allowNetwork,
    );
    if (!mounted || token != _requestToken) return;
    setState(() => _route = result);
    widget.onRouteComputed?.call(result);
    if (mounted && allowNetwork && result.isEstimated) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(content: Text(widget.tr('road_route_offline'))));
    }
  }

  void _fitRouteCamera() {
    if (!_ready) return;
    final inset = widget.insets;
    if (!widget._hasBothStops ||
        (widget.fromPoint == widget.toPoint &&
            (widget.routeDestination ?? widget.fromPoint) ==
                widget.fromPoint)) {
      _mapController.move(widget._singleCenter, widget.hasPickup ? 12.7 : 11,
          offset: Offset(
            (inset.left - inset.right) / 2,
            (inset.top - inset.bottom) / 2,
          ));
      return;
    }
    final List<LatLng> points = <LatLng>[widget.fromPoint, widget.toPoint];
    for (final OmanBranchPin b in widget.branches) {
      if (b.isSelected) points.add(b.point);
    }
    final LatLngBounds bounds = LatLngBounds.fromPoints(points);
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: bounds,
        padding: inset + const EdgeInsets.fromLTRB(62, 46, 34, 32),
      ),
    );
  }

  Future<void> _showMyLocation() async {
    if (!_ready || _locating) return;
    final token = _requestToken;
    setState(() {
      _locating = true;
      _clearFix?.cancel();
      _deviceFix = null;
    });
    bool canShow() =>
        token == _requestToken &&
        ModalRoute.of(context)?.isCurrent != false &&
        TickerMode.of(context);
    try {
      final fix = await currentLocation();
      final point = fix.point;
      if (!mounted || !canShow()) return;
      if (!inPlannerRegion(point)) {
        throw const LocationFailure('map_location_outside');
      }
      // A camera control must not silently change a stop, rate or pickup.
      final inset = widget.insets;
      setState(() => _deviceFix = fix);
      _clearFix = Timer(
          fix.time.add(const Duration(minutes: 2)).difference(DateTime.now()),
          () {
        if (mounted) setState(() => _deviceFix = null);
      });
      _mapController.move(point, 15,
          offset: Offset(
              (inset.left - inset.right) / 2, (inset.top - inset.bottom) / 2));
    } on LocationFailure catch (e) {
      if (!mounted || !canShow()) return;
      final tr = widget.tr;
      unawaited(showDialog<void>(
          context: context,
          builder: (dialog) => AlertDialog(
                scrollable: true,
                title: Text(tr('map_my_location')),
                content: Text(tr(e.messageKey)),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialog),
                    child: Text(tr('close')),
                  ),
                ],
              )));
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  String _fixLabel(LocationFix fix) {
    final time = TimeOfDay.fromDateTime(fix.time).format(context);
    final accuracy = fix.accuracy;
    final label = widget.tr('map_last_fix').replaceAll('{time}', time);
    if (accuracy == null || !accuracy.isFinite || accuracy <= 0) return label;
    return '$label · ${widget.tr('map_fix_accuracy').replaceAll('{meters}', accuracy.ceil().toString())}';
  }

  bool _acceptPin(LatLng point) {
    if (inPlannerRegion(point)) return true;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(widget.tr('outside_booking_area'))));
    return false;
  }

  void _zoomBy(double delta) {
    if (!_ready) return;
    final MapCamera cam = _mapController.camera;
    final double nextZoom = (cam.zoom + delta).clamp(5.5, 17.5).toDouble();
    _mapController.move(cam.center, nextZoom);
  }

  LatLng _effectivePoint(String id, LatLng fallback) {
    if (_draggingPinId == id && _dragLivePoint != null) {
      return _dragLivePoint!;
    }
    return fallback;
  }

  void _startDrag(String id, LatLng basePoint) {
    widget.onSelectPin?.call(id);
    setState(() {
      _draggingPinId = id;
      _dragAnchorPoint = basePoint;
      _dragScreenOffset = Offset.zero;
      _dragLivePoint = basePoint;
    });
  }

  void _updateDrag(DragUpdateDetails details) {
    if (!_ready || _draggingPinId == null || _dragAnchorPoint == null) return;
    final Offset nextOffset = _dragScreenOffset + details.delta;
    final MapCamera cam = _mapController.camera;
    final Offset anchorScreen = cam.latLngToScreenOffset(_dragAnchorPoint!);
    final Offset targetScreen = anchorScreen + nextOffset;
    final LatLng nextLatLng = cam.screenOffsetToLatLng(targetScreen);

    setState(() {
      _dragScreenOffset = nextOffset;
      _dragLivePoint = nextLatLng;
    });
  }

  void _cancelDrag() {
    if (_draggingPinId == null) return;
    setState(() {
      _draggingPinId = null;
      _dragAnchorPoint = null;
      _dragScreenOffset = Offset.zero;
      _dragLivePoint = null;
    });
  }

  void _endDrag() {
    final id = _draggingPinId;
    final finalPoint = _dragLivePoint;
    final anchor = _dragAnchorPoint;
    _cancelDrag();
    if (id == null ||
        finalPoint == null ||
        finalPoint == anchor ||
        !_acceptPin(finalPoint)) {
      return;
    }
    if (id == 'from') {
      widget.onFromChanged?.call(finalPoint);
    } else if (id == 'to') {
      widget.onToChanged?.call(finalPoint);
    } else if (id.startsWith('branch:')) {
      widget.onBranchMoved?.call(id.substring('branch:'.length), finalPoint);
    }
  }

  void _onPointerHover(PointerHoverEvent event) {
    if (!_ready || !_isDrawingRoute) return;
    final LatLng target =
        _mapController.camera.screenOffsetToLatLng(event.localPosition);
    setState(() => _rubberBandEnd = target);
  }

  @override
  Widget build(BuildContext context) {
    final LatLng effectiveFrom = _effectivePoint('from', widget.fromPoint);
    final LatLng effectiveTo = _effectivePoint('to', widget.toPoint);
    final OmanRouteResult? route = _route;
    final List<LatLng> polyPoints = route?.points ??
        [
          effectiveFrom,
          widget.routeToBranch
              ? widget.routeDestination ?? effectiveFrom
              : effectiveTo
        ];
    final bool isFallback = route == null || route.isEstimated;
    final bool isDragging = _draggingPinId != null;

    final bool fromSelected =
        widget.selectedPinId == 'from' || _draggingPinId == 'from';
    final bool toSelected =
        widget.selectedPinId == 'to' || _draggingPinId == 'to';

    return Stack(
      children: <Widget>[
        MouseRegion(
          onHover: _onPointerHover,
          child: FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              backgroundColor: const Color(0xFFE8EFF8),
              initialCenter: widget._hasBothStops
                  ? LatLng(
                      (widget.fromPoint.latitude + widget.toPoint.latitude) / 2,
                      (widget.fromPoint.longitude + widget.toPoint.longitude) /
                          2,
                    )
                  : widget._singleCenter,
              initialZoom: widget._hasBothStops ? 12.2 : 12.7,
              minZoom: 5.5,
              maxZoom: 17.5,
              cameraConstraint: CameraConstraint.contain(bounds: _omanBounds),
              interactionOptions: InteractionOptions(
                flags: isDragging
                    ? InteractiveFlag.none
                    : InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
              onMapReady: () {
                _ready = true;
                _fitRouteCamera();
              },
              onTap: (TapPosition _, LatLng latLng) {
                if (!_acceptPin(latLng)) return;
                if (_isDrawingRoute && widget.selectionMode != 'from') {
                  setState(() {
                    _isDrawingRoute = false;
                    _rubberBandEnd = null;
                  });
                  widget.onToChanged?.call(latLng);
                  widget.onSelectPin?.call('to');
                  widget.onMapTap?.call(latLng);
                  return;
                }
                if (widget.selectionMode == 'from') {
                  widget.onFromChanged?.call(latLng);
                  widget.onSelectionModeChanged?.call('to');
                  widget.onSelectPin?.call('from');
                  setState(() {
                    _isDrawingRoute = !widget.hasDestination && widget.onToChanged != null;
                    _rubberBandEnd = _isDrawingRoute ? latLng : null;
                  });
                } else {
                  widget.onToChanged?.call(latLng);
                  widget.onSelectPin?.call('to');
                }
                widget.onMapTap?.call(latLng);
              },
            ),
            children: <Widget>[
              if (_google)
                PlannerBasemap(onFailure: () => setState(() => _google = false))
              else
                const PortalTiles(calm: true),
              if (widget.routeDestination != null ||
                  (widget.hasPickup && _isDrawingRoute))
                PolylineLayer(
                  polylines: <Polyline>[
                    Polyline(
                      points: polyPoints,
                      strokeWidth: isFallback ? 5.0 : 6.5,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                    Polyline(
                      points: polyPoints,
                      strokeWidth: isFallback ? 3.2 : 4.5,
                      color: isFallback ? AppColors.navy : AppColors.royalBlue,
                      // ignore: prefer_const_constructors
                      pattern: isFallback
                          ? StrokePattern.dashed(segments: <double>[8, 7])
                          : const StrokePattern.solid(),
                    ),
                    if (_isDrawingRoute &&
                        _rubberBandEnd != null) ...<Polyline>[
                      Polyline(
                        points: <LatLng>[effectiveFrom, _rubberBandEnd!],
                        strokeWidth: 6.0,
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                      Polyline(
                        points: <LatLng>[effectiveFrom, _rubberBandEnd!],
                        strokeWidth: 3.6,
                        color: const Color(0xFFF59E0B),
                        // ignore: prefer_const_constructors
                        pattern:
                            StrokePattern.dashed(segments: <double>[10, 6]),
                      ),
                    ],
                  ],
                ),
              MarkerLayer(
                markers: <Marker>[
                  if (_deviceFix case final fix?)
                    Marker(
                      point: fix.point,
                      width: 24,
                      height: 24,
                      child: IgnorePointer(
                        child: Semantics(
                          label: _fixLabel(fix),
                          liveRegion: true,
                          child: Container(
                            key: const ValueKey('device-position'),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.royalBlue,
                              border: Border.all(color: Colors.white, width: 3),
                              boxShadow: const [
                                BoxShadow(
                                    color: Color(0x331B55DD), spreadRadius: 5),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ...widget.branches.map((OmanBranchPin branch) {
                    final String pinId = 'branch:${branch.id}';
                    final LatLng point = _effectivePoint(pinId, branch.point);
                    final bool selected = branch.isSelected ||
                        widget.selectedPinId == pinId ||
                        _draggingPinId == pinId;
                    return Marker(
                      point: point,
                      width: 72,
                      height: 54,
                      child: GestureDetector(
                        onTap: () {
                          widget.onSelectPin?.call(pinId);
                          widget.onSelectBranch?.call(branch.id);
                        },
                        onPanStart: widget.onBranchMoved == null
                            ? null
                            : (_) => _startDrag(pinId, branch.point),
                        onPanUpdate:
                            widget.onBranchMoved == null ? null : _updateDrag,
                        onPanEnd: widget.onBranchMoved == null
                            ? null
                            : (_) => _endDrag(),
                        onPanCancel:
                            widget.onBranchMoved == null ? null : _cancelDrag,
                        child: AnimatedScale(
                          scale: selected ? 1.1 : 1.0,
                          duration: const Duration(milliseconds: 140),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Container(
                                width: selected ? 30 : 26,
                                height: selected ? 30 : 26,
                                decoration: BoxDecoration(
                                  color: branch.color,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: selected
                                        ? const Color(0xFFF59E0B)
                                        : Colors.white,
                                    width: selected ? 2.6 : 1.6,
                                  ),
                                  boxShadow: const <BoxShadow>[
                                    BoxShadow(
                                      color: Color(0x3D0A1434),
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
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.navy
                                        : const Color(0xFFCBD5E1),
                                  ),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    '${branch.distanceKm.toStringAsFixed(1)} km',
                                    maxLines: 1,
                                    style: const TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.navy,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  if (widget.hasPickup)
                    Marker(
                      point: effectiveFrom,
                      width: 56,
                      height: 38,
                      child: GestureDetector(
                        onTap: () {
                          widget.onSelectionModeChanged?.call('from');
                          widget.onSelectPin?.call('from');
                        },
                        onPanStart: (_) => _startDrag('from', widget.fromPoint),
                        onPanUpdate: _updateDrag,
                        onPanEnd: (_) => _endDrag(),
                        onPanCancel: _cancelDrag,
                        child: AnimatedScale(
                          scale: fromSelected ? 1.1 : 1.0,
                          duration: const Duration(milliseconds: 140),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.navy,
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(
                                color: fromSelected
                                    ? const Color(0xFFF59E0B)
                                    : Colors.white,
                                width: fromSelected ? 2.6 : 2.0,
                              ),
                              boxShadow: const <BoxShadow>[
                                BoxShadow(
                                  color: Color(0x400A1434),
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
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
                      ),
                    ),
                  if (widget.hasDestination)
                    Marker(
                      point: effectiveTo,
                      width: 44,
                      height: 44,
                      child: GestureDetector(
                        onTap: () {
                          widget.onSelectionModeChanged?.call('to');
                          widget.onSelectPin?.call('to');
                        },
                        onPanStart: (_) => _startDrag('to', widget.toPoint),
                        onPanUpdate: _updateDrag,
                        onPanEnd: (_) => _endDrag(),
                        onPanCancel: _cancelDrag,
                        child: AnimatedScale(
                          scale: toSelected ? 1.12 : 1.0,
                          duration: const Duration(milliseconds: 140),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.royalBlue,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: toSelected
                                    ? const Color(0xFFF59E0B)
                                    : Colors.white,
                                width: toSelected ? 3.0 : 2.5,
                              ),
                              boxShadow: const <BoxShadow>[
                                BoxShadow(
                                  color: Color(0x441E63E9),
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
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (widget.routeDestination != null)
          Positioned(
            right: widget.insets.right + 8,
            top: widget.insets.top + 8,
            child: _control(
                'show_road_route', Icons.route_outlined, _confirmRoadRoute),
          ),
        if (_deviceFix case final fix?)
          Positioned(
            left: widget.insets.left + 118,
            right: widget.insets.right + 8,
            bottom: widget.insets.bottom + 38,
            child: IgnorePointer(
              child: ColoredBox(
                color: Colors.white,
                child: Text(_fixLabel(fix),
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style:
                        const TextStyle(fontSize: 12, color: AppColors.navy)),
              ),
            ),
          ),
        if (!_google)
          // Place the credit outside the dock's hit area, including in RTL.
          Positioned(
            left:
                widget.insets.bottom > 0 && widget.insets.left == 0 ? 8 : null,
            right:
                widget.insets.bottom > 0 && widget.insets.left == 0 ? null : 8,
            bottom: widget.insets.bottom > 0
                ? 6
                : widget.insets.top > 0
                    ? 22
                    : 2,
            child: const ColoredBox(
              color: Colors.white70,
              child: Text('© OpenStreetMap contributors · OSRM',
                  style: TextStyle(fontSize: 10)),
            ),
          ),
        Positioned(
          left: widget.insets.left + 10,
          top: widget.insets.top + 8,
          bottom: widget.insets.bottom + 38,
          child: LayoutBuilder(builder: (_, area) {
            // Use two columns on short maps so no controls sit under the header.
            return Align(
              widthFactor: 1,
              alignment: widget.insets.top >= 140
                  ? Alignment.topLeft
                  : Alignment.bottomLeft,
              child: SizedBox(
                width: area.maxHeight >= 162 ? 36 : 78,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    _control('zoom_in', Icons.add, () => _zoomBy(1)),
                    _control('zoom_out', Icons.remove, () => _zoomBy(-1)),
                    _control(
                        'map_fit_route', Icons.fullscreen, _fitRouteCamera),
                    _control(_locating ? 'map_locating' : 'map_my_location',
                        Icons.my_location, _locating ? null : _showMyLocation),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _control(String label, IconData icon, VoidCallback? action) {
    return Material(
      color: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      child: IconButton(
        constraints: const BoxConstraints.tightFor(width: 36, height: 36),
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap),
        tooltip: widget.tr(label),
        onPressed: action,
        color: AppColors.navy,
        icon: action == null
            ? const SizedBox.square(
                dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : Icon(icon, size: 20),
      ),
    );
  }
}
