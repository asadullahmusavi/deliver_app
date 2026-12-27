import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';
import 'package:web/web.dart' as web;

Future<LatLng> readPosition() {
  if (!web.window.isSecureContext) {
    throw PlatformException(code: 'insecure');
  }
  final result = Completer<LatLng>();
  try {
    web.window.navigator.geolocation.getCurrentPosition(
      ((web.GeolocationPosition position) {
        final coords = position.coords;
        result.complete(LatLng(coords.latitude, coords.longitude));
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
