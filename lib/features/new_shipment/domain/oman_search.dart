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
  final Set<String> names, district, region;
  bool get center => area.en == area.wilayatEn || area.ar == area.wilayatAr;

  late final _words = {
    for (final label in area.labels)
      ..._withoutArticle(_searchText(label)).split(' '),
  };

  // A token may start a word while the user types. Do not match a fragment
  // inside another name, e.g. Hail inside Suhailah in a different wilayat.
  bool matchesWord(String word) =>
      district.any((name) => name.startsWith(word)) ||
      region.any((name) => name.startsWith(word)) ||
      names.any((name) => name.startsWith(word)) ||
      (names.any((name) => name.contains(word)) &&
          _words.any((value) => value.startsWith(word)));
}

// All children share the same parent keys, including aliases such as Bousher.
// Construct them once rather than transliterating each village on every key.
final _directory = _indexPlaces();
List<_SearchEntry> _indexPlaces() {
  final districts = <(String, String), Set<String>>{};
  final regions =
      _governorates.map((key, labels) => MapEntry(key, _keys(labels)));
  final rows = <_SearchEntry>[];
  for (final area in _allAreas) {
    final district = districts.putIfAbsent(
      (area.region, area.wilayatEn),
      () => _keys([area.wilayatEn, area.wilayatAr]),
    );
    final row = _SearchEntry(area, district, regions[area.region]!);
    if (row.center) district.addAll(row.names);
    rows.add(row);
  }
  return rows;
}

final _parentKeys = {
  for (final row in _directory) ...row.district,
  for (final row in _directory) ...row.region,
};

({List<Place> matches, List<Place> nearby}) _searchOman(
    String query, bool arabic) {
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
  if (parts.isEmpty) return (matches: const [], nearby: const []);
  final term = parts.join();
  final parent = _parentKeys.contains(term);
  final crossScript =
      arabic ? RegExp('[a-z]').hasMatch(term) : RegExp('[ء-ي]').hasMatch(term);
  // Keep the order of towns and villages within each group. Once a parent
  // name matches exactly, avoid unrelated substrings (e.g. Sur in Surur).
  final results = List.generate(7, (_) => <_Area>[]);
  for (final entry in _directory) {
    if (parent) {
      if ((!regionOnly && entry.district.contains(term)) ||
          (!districtOnly && entry.region.contains(term))) {
        results[entry.names.contains(term)
                ? 0
                : entry.center
                    ? 1
                    : 2]
            .add(entry.area);
      } else if (!regionOnly && !districtOnly && entry.names.contains(term)) {
        results[3].add(entry.area);
      }
    } else if (entry.names.contains(term)) {
      results[0].add(entry.area);
    } else if (entry.names.any((name) => name.startsWith(term))) {
      results[3].add(entry.area);
    } else if (parts.length > 1 && parts.every(entry.matchesWord)) {
      results[entry.center ? 3 : 4].add(entry.area);
    } else if (entry.names.any((name) => name.contains(term))) {
      results[5].add(entry.area);
    } else if (term.length >= 3 &&
        (entry.district.any((name) => name.contains(term)) ||
            entry.region.any((name) => name.contains(term)))) {
      results[6].add(entry.area);
    }
  }
  // When a full name is known, keep related names (e.g. West Ruwi) and
  // discard accidental substrings (e.g. As Saruwi) and unrelated parents.
  if (!parent && results.first.isNotEmpty) {
    final phrase = ' ${parts.join(' ')} ';
    for (final bucket in results.skip(1)) {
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
  if (parent || exact == null) return (matches: matches, nearby: const []);
  final exclude = matches.map((p) => p.point).toSet();
  const distance = Distance();
  final nearby = <(_Area, double)>[];
  for (final area in _allAreas) {
    if (area.region != exact.region ||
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
