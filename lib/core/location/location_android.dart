import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';

import 'location_fix.dart';

Future<LocationFix> readPosition() async {
  final coords = await const MethodChannel('masar/location')
      .invokeListMethod<double>('current');
  if (coords == null || (coords.length != 2 && coords.length != 4)) {
    throw PlatformException(code: 'unavailable');
  }
  return LocationFix(
    LatLng(coords[0], coords[1]),
    coords.length == 4
        ? DateTime.fromMillisecondsSinceEpoch(coords[3].round())
        : DateTime.now(),
    accuracy: coords.length == 4 && coords[2] > 0 ? coords[2] : null,
  );
}
