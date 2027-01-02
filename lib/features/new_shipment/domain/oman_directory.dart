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

  // Bulk uploads can repeat the same district hundreds of times. Index the
  // exact names and aliases once. Picker prefixes and nearby points are never
  // evidence that two places are the same.
  late final _importNames = _indexImportNames();
  Map<String, List<_SearchEntry>> _indexImportNames() {
    final index = <String, List<_SearchEntry>>{};
    for (final entry in _entries) {
      for (final key in entry.names) {
        (index[key] ??= []).add(entry);
      }
    }
    return index;
  }

  static final _parts = RegExp(r'[,،;؛|\n\r]+');
  static final _detail = RegExp(
      r'^(?:house|building|gate|villa|street|road|way|block|apt|flat|apartment|floor|shop|unit|near|behind|opposite|بيت|منزل|بنايه|عماره|مبني|بوابه|فيلا|شارع|طريق|سكه|شقه|طابق|محل|قرب|بجانب|خلف|مقابل|[0-9]+)(?: |$)');

  /// An exact wilayat or parent neighborhood disambiguates a repeated label.
  /// Keep address details in the original row and use the most specific ID.
  Place? matchImport(String address,
      {String? governorate, bool arabic = false}) {
    if (address.isEmpty || address.length > 512) return null;
    final region =
        governorate == null ? null : Place.governorateFor(governorate);
    if (governorate != null && region == null) return null;
    final keys = <String>{};
    for (final raw in address.split(_parts)) {
      final words = _withoutArticle(_searchText(raw)).replaceFirst(
          RegExp('^(wilayat|city|ولايه|مدينه|governorate|محافظه) '), '');
      final key = words.replaceAll(' ', '');
      if (const {'', 'oman', 'عمان', 'سلطنهعمان'}.contains(key)) continue;
      if (_importNames.containsKey(key) || _governorateKeys.containsKey(key)) {
        keys.add(key);
        continue;
      }
      // For a combined cell like "Seeb Al Khoudh", require two complete
      // labels, one of them a wilayat, and only one possible split.
      final parts = words.split(' ');
      final pairs = <(String, String)>[];
      for (var i = 1; i < parts.length; i++) {
        final left = parts.take(i).join();
        final right = parts.skip(i).join();
        if ((_centers.containsKey(left) && _importNames.containsKey(right)) ||
            (_centers.containsKey(right) && _importNames.containsKey(left))) {
          pairs.add((left, right));
        }
      }
      if (pairs.length == 1) {
        keys.addAll([pairs.single.$1, pairs.single.$2]);
      } else if (!_detail.hasMatch(words)) {
        return null;
      }
    }
    final candidates = <_SearchEntry>{
      for (final key in keys) ...?_importNames[key],
    };
    final result = candidates.where((entry) =>
        (region == null || region == 'pickup_${entry.area.region}') &&
        keys.every((key) =>
            entry.names.contains(key) ||
            entry.district.contains(key) ||
            entry.inArea(key) ||
            (entry.region.contains(key) && !_centers.containsKey(key))));
    // An alias can point at several children and their parent. Prefer a
    // single literal directory name, but never choose between duplicates.
    final unique = result.singleOrNull;
    if (unique != null) return unique.area.localized(arabic);
    final exact = result.where(
        (entry) => _keys([entry.area.en, entry.area.ar]).any(keys.contains));
    return exact.singleOrNull?.area.localized(arabic);
  }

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

  // Older payloads have no located city-center row for these wilayats.
  // These are wilayat reference points for estimates only.
  static const _legacyCenters = {
    55: LatLng(22.994830, 58.644777), // Dima Wa Al Tayeen
    63: LatLng(18.519526, 56.220064), // Al Jazir
  };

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
    final records = <int, _Row>{};
    final points = <int, LatLng>{};
    final parentIds = <int, int>{};
    final cityRows = <int>{};
    for (final row in rows.whereType<_Row>()) {
      final id = row['id'];
      final name = _name(row['name_en']);
      if (id is! int || id <= 0 || name == null || records.containsKey(id)) {
        continue;
      }
      records[id] = row;
      if (_point(row) case final point?) points[id] = point;
      if (row['parent_id'] case final int parentId) parentIds[id] = parentId;
      if (_keys([name, _name(row['name_ar']) ?? name]).any(district.contains)) {
        cityRows.add(id);
      }
    }

    // Older servers can leave the point empty. Prefer the closest ancestor
    // in the same wilayat, then its city center. Keep the selected row's ID.
    final cityPoint =
        cityRows.map((id) => points[id]).whereType<LatLng>().firstOrNull ??
            center?.point ??
            _legacyCenters[cityId];
    LatLng? referencePoint(int id) {
      final seen = <int>{id};
      var parent = parentIds[id];
      while (parent != null && seen.add(parent)) {
        if (points[parent] case final point?) return point;
        parent = parentIds[parent];
      }
      return cityPoint;
    }

    final byId = <int, _Area>{};
    for (final entry in records.entries) {
      final areaId = entry.key;
      final row = entry.value;
      final name = _name(row['name_en'])!;
      final arabic = _name(row['name_ar']) ?? name;
      final aliases = row['aliases'];
      final point = points[areaId] ?? referencePoint(areaId);
      if (point == null) continue;
      final isCity = cityRows.contains(areaId);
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
        point: point,
        approximate: row['approximate'] == true || !points.containsKey(areaId),
        aliases: [
          if (aliases is List) ...aliases.whereType<String>(),
          if (isCity && center != null) ...center.labels,
        ],
      );
      byId[areaId] = area;
    }
    // The API is authoritative for the areas. Keep a searchable wilayat
    // center if it is not itself one of the returned area records.
    if (cityRows.isEmpty && center != null) {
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
        approximate: true,
      );
    }
    for (final entry in parentIds.entries) {
      if (entry.key != entry.value) {
        byId[entry.key]?.parent = byId[entry.value];
      }
    }
    yield* byId.values;
  }
}
