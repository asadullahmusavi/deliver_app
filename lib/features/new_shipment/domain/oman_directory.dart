part of 'oman_place.dart';

// Stable IDs from MasarShipping. Matching by id avoids depending on array
// order or on alternative transliterations of a governorate.
const _regionKeys = {
  1: 'muscat',
  2: 'dhofar',
  3: 'batinah',
  4: 'south_batinah',
  5: 'dakhiliyah',
  6: 'dhahirah',
  7: 'north_sharqiyah',
  8: 'sharqiyah',
  9: 'buraimi',
  10: 'wusta',
  11: 'musandam',
};

typedef _Row = Map<String, dynamic>;

/// Index one snapshot of DeliveryAreasUtils. Legacy API responses contain only
/// wilayats; in that case the picker continues using its offline catalog.
class OmanDirectory {
  OmanDirectory._(List<_Area> areas) : _entries = _indexPlaces(areas);
  OmanDirectory._subset(this._entries);
  static OmanDirectory get offline => _offlineDirectory;
  final List<_SearchEntry> _entries;
  late final Set<String> _parents = {
    for (final row in _entries) ...row.district,
    for (final row in _entries) ...row.region,
  };

  late final _neighborhoods = {
    for (final row in _entries)
      if (row.parent != null) ...row.parent!.names,
  };

  // Keep the scope when a customer types a city with the neighborhood,
  // e.g. "Seeb Al Khoudh" or "الخوض، السيب".
  (String, String)? _scopedNeighborhood(List<String> parts) {
    for (var i = 1; i < parts.length; i++) {
      final left = parts.take(i).join();
      final right = parts.skip(i).join();
      if (_parents.contains(left) && _neighborhoods.contains(right)) {
        return (left, right);
      }
      if (_parents.contains(right) && _neighborhoods.contains(left)) {
        return (right, left);
      }
    }
    return null;
  }

  ({List<Place> matches, List<Place> nearby}) suggestions(String query,
          {required bool arabic}) =>
      _searchOman(query, arabic, this);

  // Popular city buttons use the same point and IDs as a typed city name.
  late final _centers = {
    for (final row in _entries.where((row) => row.center))
      for (final key in row.district) key: row.area,
  };

  _Area? _center(String name) =>
      _centers[_searchText(name).replaceAll(' ', '')];

  Place? cityCenter(String name, {required bool arabic}) =>
      _center(name)?.localized(arabic);

  // General city rows open their own areas. Reuse the original indexed rows
  // so their IDs, translated labels, parent areas and coordinates stay intact.
  OmanDirectory? areasForCity(Place selection) {
    if (selection.explicitPin) return null;
    final city =
        _center(selection.cityName ?? selection.wilayat ?? selection.name);
    if (city == null) return null;
    if (selection.cityId != null && city.cityId != null) {
      if (selection.cityId != city.cityId ||
          (selection.areaId != null && selection.areaId != city.areaId)) {
        return null;
      }
    } else if (_center(selection.name) != city) {
      return null;
    }
    return OmanDirectory._subset([
      for (final row in _entries)
        if (!row.center &&
            row.area.region == city.region &&
            row.area.wilayatEn == city.wilayatEn)
          row,
    ]);
  }

  static OmanDirectory? parse(Map<String, dynamic> response) {
    final regions = response['governorates'];
    if (regions is! List) return null;
    final areas = <_Area>[];
    final cities = <int>{};
    for (final group in regions.whereType<_Row>()) {
      final region = _regionKeys[group['id']];
      final rows = group['wilayats'];
      if (region == null || rows is! List) continue;
      for (final city in rows.whereType<_Row>()) {
        final id = city['id'];
        final children = city['areas'];
        if (id is! int || id <= 0 || children is! List || !cities.add(id)) {
          continue;
        }
        final en = _name(city['name_en']);
        if (en == null) continue;
        final ar = _name(city['name_ar']) ?? en;
        areas.addAll(_readCity(id, region, en, ar, children));
      }
    }
    return areas.any((area) => area.areaId != null)
        ? OmanDirectory._(areas)
        : null;
  }

  static String? _name(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;

  static LatLng? _point(_Row row) {
    final lat = row['latitude'], lng = row['longitude'];
    if (lat is! num || lng is! num || !lat.isFinite || !lng.isFinite) {
      return null;
    }
    if (lat.abs() > 90 || lng.abs() > 180) return null;
    final point = LatLng(lat.toDouble(), lng.toDouble());
    return Place.inRegion(point) ? point : null;
  }

  static Iterable<_Area> _readCity(int cityId, String region, String en,
      String ar, List<dynamic> rows) sync* {
    final district = _keys([en, ar]);
    final center = _areas
        .where((area) =>
            area.region == region &&
            area.en == area.wilayatEn &&
            _keys(area.labels).any(district.contains))
        .firstOrNull;
    if (center != null) district.addAll(_keys(center.labels));
    final records = rows.whereType<_Row>();
    // For an unlocated area this is only the initial map view. A manual
    // selection is mandatory before it can be returned or saved.
    final points = {
      for (final row in records)
        if (row['id'] case final int id) id: _point(row),
    };
    final initialView = center?.point ??
        points.values.whereType<LatLng>().firstOrNull ??
        const LatLng(21.5, 55.9);
    final byId = <int, _Area>{};
    final parentIds = <int, int>{};
    bool hasCenter = false;
    for (final row in records) {
      final areaId = row['id'];
      final name = _name(row['name_en']);
      if (areaId is! int ||
          areaId <= 0 ||
          name == null ||
          byId.containsKey(areaId)) {
        continue;
      }
      final arabic = _name(row['name_ar']) ?? name;
      final aliases = row['aliases'];
      final point = points[areaId];
      final isCity = _keys([name, arabic]).any(district.contains);
      if (isCity) hasCenter = true;
      final area = _Area.directory(
        en: name,
        ar: arabic,
        region: region,
        cityId: cityId,
        areaId: areaId,
        shipmentArea: _name(row['shipment_area']),
        isCity: isCity,
        wilayatEn: en,
        wilayatAr: ar,
        point: point ?? points[row['parent_id']] ?? initialView,
        needsPin: point == null,
        aliases: [
          if (aliases is List) ...aliases.whereType<String>(),
          if (isCity && center != null) ...center.labels,
        ],
      );
      byId[areaId] = area;
      if (row['parent_id'] case final int parentId) {
        parentIds[areaId] = parentId;
      }
    }
    // The API is authoritative for the areas. Keep a searchable wilayat
    // center if it is not itself one of the returned area records.
    if (!hasCenter && center != null) {
      yield _Area.directory(
        en: en,
        ar: ar,
        region: region,
        wilayatEn: en,
        wilayatAr: ar,
        cityId: cityId,
        areaId: null,
        isCity: true,
        aliases: center.labels,
        point: center.point,
        needsPin: false,
      );
    }
    for (final entry in parentIds.entries) {
      if (entry.key != entry.value) byId[entry.key]!.parent = byId[entry.value];
    }
    yield* byId.values;
  }
}
