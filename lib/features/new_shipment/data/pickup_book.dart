import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/config/env.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/storage/device_storage.dart';
import '../domain/oman_place.dart';

enum PickupSlot {
  home(23.560, 58.408),
  work(23.599, 58.428),
  warehouse(23.635, 58.120),
  shop(23.5895, 58.546);

  const PickupSlot(this.lat, this.lng);
  final double lat, lng;
  LatLng get sample => LatLng(lat, lng);
  String get label => 'pickup_$name';
}

/// Scoped to one signed-in planner. Only explicitly saved locations persist.
class PickupBook extends ChangeNotifier {
  bool _disposed = false;
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  PickupBook({required this.demo});
  final bool demo;
  final _places = <PickupSlot, Place>{};
  static const _storage = deviceStorage;
  String? _key;
  bool get temporary => !demo && _key == null;

  Place? get(PickupSlot slot, AppLocaleController loc) =>
      demo ? Place(loc.tr('${slot.label}_detail'), slot.sample) : _places[slot];

  Future<void> load(int account) async {
    if (demo) return;
    final portal = base64Url.encode(utf8.encode(AppEnv.apiBaseUrl));
    final key = 'masar_pickups_${portal}_$account';
    try {
      final raw = await _storage.read(key: key);
      final rows = jsonDecode(raw ?? '{}') as Map<String, dynamic>;
      for (final slot in PickupSlot.values) {
        final row = rows[slot.name];
        if (row is! Map ||
            row['name'] is! String ||
            row['lat'] is! num ||
            row['lng'] is! num) {
          continue;
        }
        final point = LatLng(
            (row['lat'] as num).toDouble(), (row['lng'] as num).toDouble());
        if (Place.inRegion(point)) {
          _places.putIfAbsent(slot, () => Place(row['name'] as String, point,
              cityId: row['city_id'] is int ? row['city_id'] as int : null,
              areaId: row['area_id'] is int ? row['area_id'] as int : null,
              cityName: row['city'] is String ? row['city'] as String : null,
              areaName: row['area'] is String ? row['area'] as String : null,
              approximate: row['approximate'] == true,
              explicitPin: row['map_pin'] == true));
        }
      }
      _key = key;
      if (!_disposed) notifyListeners();
    } catch (_) {
      // Browsers on insecure LAN origins may not provide secure storage.
      _key = null;
    }
  }

  Future<void> save(PickupSlot slot, Place place) async {
    if (demo || !Place.inRegion(place.point)) return;
    _places[slot] = place;
    final key = _key;
    if (key == null) return;
    try {
      await _storage.write(
          key: key,
          value: jsonEncode({
            for (final e in _places.entries)
              e.key.name: {
                'name': e.value.name,
                'lat': e.value.point.latitude,
                'lng': e.value.point.longitude,
                if (e.value.cityId != null) 'city_id': e.value.cityId,
                if (e.value.areaId != null) 'area_id': e.value.areaId,
                if (e.value.cityName != null) 'city': e.value.cityName,
                if (e.value.areaName != null) 'area': e.value.areaName,
                if (e.value.explicitPin) 'map_pin': true,
                if (e.value.approximate) 'approximate': true,
              },
          }));
    } catch (_) {
      _key = null;
    }
  }
}
