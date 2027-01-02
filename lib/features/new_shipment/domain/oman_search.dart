part of 'oman_place.dart';

// Parsed once, on the first name search or worksheet with addresses. Never
// substitute a wilayat center for a locality missing its own coordinates.
final _allAreas = <_Area>[
  ..._areas,
  for (final line in omanLocalities.trim().split('\n'))
    if (_readLocality(line) case final area?) area,
];

_Area? _readLocality(String line) {
  final fields = line.split('|');
  if (fields.length != 8) return null;
  final [region, districtEn, districtAr, en, ar, lat, lon, aliases] = fields;
  final point = LatLng(double.parse(lat), double.parse(lon));
  if (!Place.inRegion(point) || (en.isEmpty && ar.isEmpty)) return null;
  return _Area(
    en.isEmpty ? ar : en,
    ar.isEmpty ? en : ar,
    point.latitude,
    point.longitude,
    region.replaceFirst('pickup_', ''),
    aliases.isEmpty ? const [] : aliases.split(';'),
    (districtEn, districtAr),
  );
}

const _governorates = {
  'muscat': ['Muscat', 'Masqat', 'مسقط'],
  'batinah': ['North Al Batinah', 'Al Batinah North', 'شمال الباطنة'],
  'south_batinah': ['South Al Batinah', 'Al Batinah South', 'جنوب الباطنة'],
  'sharqiyah': ['South Ash Sharqiyah', 'Ash Sharqiyah South', 'جنوب الشرقية'],
  'north_sharqiyah': [
    'North Ash Sharqiyah',
    'Ash Sharqiyah North',
    'شمال الشرقية'
  ],
  'dhofar': ['Dhofar', 'Zufar', 'ظفار'],
  'dakhiliyah': ['Ad Dakhiliyah', 'Dakhiliya', 'الداخلية'],
  'dhahirah': ['Ad Dhahirah', 'Dhahira', 'الظاهرة'],
  'buraimi': ['Al Buraimi', 'Al Buraymi', 'البريمي'],
  'wusta': ['Al Wusta', 'الوسطى'],
  'musandam': ['Musandam', 'مسندم'],
};

final _governorateKeys = {
  for (final entry in _governorates.entries)
    for (final key in _keys(entry.value)) key: 'pickup_${entry.key}',
};

final _separators = RegExp(r'[^\p{L}\p{N}]+', unicode: true);
final _articles = RegExp(r'\b(?:al|as|ad|ar|ash|az|an|at) +');
final _arabicArticle = RegExp(r'(^| )ال(?=[ء-ي]{2})');
final _diacritics = RegExp(r'[ـ\u064B-\u065F\u0670]');
final _alef = RegExp('[أإآٱ]');
final _ya = RegExp('[ىی]');

String _searchText(String text) => LocalDigits.digits(text.toLowerCase())
    .replaceAll(_diacritics, '')
    .replaceAll(_alef, 'ا')
    .replaceAll(_ya, 'ي')
    .replaceAll('ة', 'ه')
    .replaceAll(_separators, ' ')
    .trim();

String _withoutArticle(String text) =>
    text.replaceAll(_articles, '').replaceAll(_arabicArticle, ' ').trim();

Set<String> _keys(Iterable<String> labels) {
  final keys = <String>{};
  for (final label in labels) {
    final text = _searchText(label);
    keys.add(text.replaceAll(' ', ''));
    keys.add(_withoutArticle(text).replaceAll(' ', ''));
  }
  return keys..remove('');
}

class _SearchEntry {
  _SearchEntry(this.area, this.district, this.region)
      : names = _keys(area.labels);
  final _Area area;
  _SearchEntry? parent;
  final Set<String> names, district, region;
  bool get center =>
      area.en == area.wilayatEn || area.ar == area.wilayatAr || area.isCity;

  bool inArea(String term) {
    for (var p = parent; p != null; p = p.parent) {
      if (p.names.contains(term)) return true;
    }
    return false;
  }

  late final _words = {
    for (final label in area.labels)
      ..._withoutArticle(_searchText(label)).split(' '),
  };

  // A token may start a word while the user types. Do not match a fragment
  // inside another name, e.g. Hail inside Suhailah in a different wilayat.
  int? addressDepth(List<String> parts) {
    if (parts.length < 2) return null;
    var depth = 0;
    for (final word in parts) {
      if (district.any((name) => name.startsWith(word)) ||
          region.any((name) => name.startsWith(word))) {
        continue;
      }
      var distance = 0;
      _SearchEntry? p = this;
      while (p != null && !p.matchesNameWord(word)) {
        p = p.parent;
        distance++;
      }
      if (p == null) return null;
      depth = math.max(depth, distance);
    }
    return depth;
  }

  bool matchesNameWord(String word) =>
      names.any((name) => name.startsWith(word)) ||
      (names.any((name) => name.contains(word)) &&
          _words.any((value) => value.startsWith(word)));
}

// All children share the same parent keys, including aliases such as Bousher.
// Construct them once rather than transliterating each village on every key.
final _offlineDirectory = OmanDirectory._(_allAreas);
List<_SearchEntry> _indexPlaces(List<_Area> areas) {
  final districts = <(String, String), Set<String>>{};
  final regions =
      _governorates.map((key, labels) => MapEntry(key, _keys(labels)));
  final rows = <_SearchEntry>[];
  for (final area in areas) {
    final district = districts.putIfAbsent(
      (area.region, area.wilayatEn),
      () => _keys([area.wilayatEn, area.wilayatAr]),
    );
    final row = _SearchEntry(area, district, regions[area.region]!);
    if (row.center) district.addAll(row.names);
    rows.add(row);
  }
  final lookup = {for (final row in rows) row.area: row};
  for (final row in rows) {
    if (row.area.parent == null) continue;
    final candidate = lookup[row.area.parent];
    // A malformed parent cycle must not trap the search loop.
    var ancestor = candidate;
    while (ancestor != null && ancestor != row) {
      ancestor = ancestor.parent;
    }
    if (ancestor == null) row.parent = candidate;
  }
  return rows;
}

({List<Place> matches, List<Place> nearby}) _searchOman(
    String query, bool arabic, OmanDirectory directory) {
  final parts = _withoutArticle(_searchText(query)).split(' ');
  final districtOnly = parts.contains('wilayat') || parts.contains('ولايه');
  final regionOnly = parts.contains('governorate') || parts.contains('محافظه');
  parts.removeWhere(const {
    '',
    'wilayat',
    'governorate',
    'ولايه',
    'محافظه',
    'oman',
    'عمان'
  }.contains);
  // Accept "Muscat City" while retaining "City" in names of landmarks.
  const qualifiers = {'city', 'مدينه'};
  if (parts.length > 1 && parts.any(qualifiers.contains)) {
    final city = parts.where((p) => !qualifiers.contains(p)).join();
    if (directory._parents.contains(city)) {
      parts.removeWhere(qualifiers.contains);
    }
  }
  if (parts.isEmpty) return (matches: const [], nearby: const []);
  final full = parts.join();
  final parent = directory._parents.contains(full);
  final scoped = parent || directory._neighborhoods.contains(full)
      ? null
      : directory._scopedNeighborhood(parts);
  final term = scoped?.$2 ?? full;
  final neighborhood = directory._neighborhoods.contains(term);
  final crossScript =
      arabic ? RegExp('[a-z]').hasMatch(term) : RegExp('[ء-ي]').hasMatch(term);
  // Keep the order of towns and villages within each group. Once a parent
  // name matches exactly, avoid unrelated substrings (e.g. Sur in Surur).
  final results = List.generate(9, (_) => <_Area>[]);
  for (final entry in directory._entries) {
    if (scoped != null &&
        !entry.district.contains(scoped.$1) &&
        !entry.region.contains(scoped.$1)) {
      continue;
    }
    if (parent) {
      if ((!regionOnly && entry.district.contains(term)) ||
          (!districtOnly && entry.region.contains(term))) {
        // A whole city's neighborhoods should be easy to scan before
        // individual streets, even when the API sends a street after its parent.
        final rank = switch (entry) {
          _SearchEntry(center: true) => entry.names.contains(term) ? 0 : 1,
          _SearchEntry(parent: null) => 2,
          _SearchEntry(area: _Area(shipmentArea: null)) => 3,
          _ => 4,
        };
        results[rank].add(entry.area);
      } else if (entry.area.cityId == null &&
          !regionOnly &&
          !districtOnly &&
          entry.names.contains(term)) {
        results[5].add(entry.area);
      }
    } else if (entry.names.contains(term)) {
      results[0].add(entry.area);
    } else if (neighborhood) {
      // A street outside a neighborhood might share its name. Only link
      // explicitly assigned descendants when the full neighborhood is known.
      if (entry.inArea(term)) {
        final direct = entry.parent!.names.contains(term);
        final rank = entry.area.shipmentArea == null ? 1 : 3;
        results[direct ? rank : rank + 1].add(entry.area);
      }
    } else if (entry.names.any((name) => name.startsWith(term))) {
      results[3].add(entry.area);
    } else if (entry.addressDepth(parts) case final int depth) {
      // Show the street before its landmarks even if rows arrive out of order.
      results[entry.center ? 3 : 4 + math.min(depth, 2)].add(entry.area);
    } else if (entry.names.any((name) => name.contains(term))) {
      results[7].add(entry.area);
    } else if (term.length >= 3 &&
        (entry.district.any((name) => name.contains(term)) ||
            entry.region.any((name) => name.contains(term)))) {
      results[8].add(entry.area);
    }
  }
  // When a full name is known, keep related names (e.g. West Ruwi) and
  // discard accidental substrings (e.g. As Saruwi) and unrelated parents.
  if (!parent && !neighborhood && results.first.isNotEmpty) {
    final phrase = ' ${parts.join(' ')} ';
    for (final bucket in results.skip(3)) {
      bucket.retainWhere((area) => area.labels.any((label) =>
          ' ${_withoutArticle(_searchText(label))} '.contains(phrase)));
    }
  }
  Place localize(_Area area) =>
      area.localized(arabic, crossScript: crossScript);
  final matches = results.expand((bucket) => bucket).map(localize).toList();
  final exact = results.first.singleOrNull;
  // A unique neighborhood can suggest other nearby pins. These are a
  // separate section in the picker and never candidates for Excel matching.
  if (parent || exact == null || exact.approximate) {
    return (matches: matches, nearby: const []);
  }
  final exclude = matches.map((p) => p.point).toSet();
  const distance = Distance();
  final nearby = <(_Area, double)>[];
  for (final entry in directory._entries) {
    final area = entry.area;
    if (area.approximate ||
        area.region != exact.region ||
        area.wilayatEn != exact.wilayatEn ||
        exclude.contains(area.point)) {
      continue;
    }
    final meters = distance(exact.point, area.point);
    if (meters <= 5000) nearby.add((area, meters));
  }
  nearby.sort((a, b) => a.$2.compareTo(b.$2));
  return (
    matches: matches,
    nearby: nearby.take(20).map((e) => localize(e.$1)).toList()
  );
}
