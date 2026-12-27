import 'package:latlong2/latlong.dart';

class LocationFix {
  const LocationFix(this.point, this.time, {this.accuracy});

  final LatLng point;
  final DateTime time;
  final double? accuracy;
}

/// Early rejection of clearly external pins. Actual serviceability is
/// determined by the server, including border, coastal and enclave areas.
bool inPlannerRegion(LatLng point) =>
    point.latitude >= 16.3 &&
    point.latitude <= 26.4 &&
    point.longitude >= 51.8 &&
    point.longitude <= 59.9 &&
    !(point.latitude > 24.5 && point.longitude < 55.7);
