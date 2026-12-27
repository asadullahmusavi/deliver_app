import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';

Future<LatLng> readPosition() async {
  final coords = await const MethodChannel('masar/location')
      .invokeListMethod<double>('current');
  if (coords == null || coords.length != 2) {
    throw PlatformException(code: 'unavailable');
  }
  return LatLng(coords[0], coords[1]);
}
