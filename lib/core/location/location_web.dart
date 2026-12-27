import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import 'package:web/web.dart' as web;

import 'location_fix.dart';

Future<LocationFix> readPosition() {
  if (!web.window.isSecureContext) {
    throw PlatformException(code: 'insecure');
  }
  final result = Completer<LocationFix>();
  try {
    web.window.navigator.geolocation.getCurrentPosition(
      ((web.GeolocationPosition position) {
        final coords = position.coords;
        result.complete(LocationFix(
          LatLng(coords.latitude, coords.longitude),
          DateTime.fromMillisecondsSinceEpoch(position.timestamp.toInt()),
          accuracy: coords.accuracy,
        ));
      }).toJS,
      ((web.GeolocationPositionError error) {
        final code = switch (error.code) {
          web.GeolocationPositionError.PERMISSION_DENIED => 'denied',
          web.GeolocationPositionError.TIMEOUT => 'timeout',
          _ => 'unavailable',
        };
        result.completeError(PlatformException(code: code));
      }).toJS,
      web.PositionOptions(
          enableHighAccuracy: true, timeout: 15000, maximumAge: 0),
    );
  } catch (_) {
    // Some privacy modes omit navigator.geolocation or disable the method.
    throw PlatformException(code: 'unavailable');
  }
  return result.future;
}
