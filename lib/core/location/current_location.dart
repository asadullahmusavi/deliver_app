import 'dart:async';

import 'package:flutter/services.dart';

import 'location_android.dart' if (dart.library.js_interop) 'location_web.dart'
    as platform;
import 'location_fix.dart';

/// One foreground fix requested by the user. No location is retained here.
Future<LocationFix> currentLocation() async {
  try {
    // Also bound a browser permission prompt that was left unanswered.
    final fix =
        await platform.readPosition().timeout(const Duration(seconds: 45));
    final point = fix.point;
    if (!point.latitude.isFinite || !point.longitude.isFinite) {
      throw const LocationFailure('map_location_unavailable');
    }
    if (DateTime.now().difference(fix.time).abs() >= const Duration(minutes: 2)) {
      throw const LocationFailure('map_stale_fix');
    }
    return fix;
  } on TimeoutException {
    throw const LocationFailure('map_location_timeout');
  } on PlatformException catch (e) {
    throw LocationFailure(switch (e.code) {
      'denied' => 'map_location_denied',
      'timeout' => 'map_location_timeout',
      'insecure' => 'map_location_secure',
      _ => 'map_location_unavailable',
    });
  } on MissingPluginException {
    throw const LocationFailure('map_location_unavailable');
  }
}

class LocationFailure implements Exception {
  const LocationFailure(this.messageKey);
  final String messageKey;
}
