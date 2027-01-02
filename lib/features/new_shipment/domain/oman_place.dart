import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

import '../../../core/location/location_fix.dart';
import '../../../core/utils/local_digits.dart';
import 'oman_localities.dart';

part 'oman_search.dart';
part 'oman_directory.dart';

/// A chosen location has a localized label and the same coordinates in both
/// languages. The optional subtitle lets users recognize a cross-script match.
class Place {
  const Place(this.name, this.point,
      {this.alternative,
      this.wilayat,
      this.governorateKey,
      this.cityId,
      this.areaId,
      this.cityName,
      this.areaName,
      this.parentName,
      this.needsPin = false,
      this.explicitPin = false});
  final String name;
  final LatLng point;
  final String? alternative;
  final String? wilayat, governorateKey;
  // Display labels follow the locale. Shipment names use the server's spelling.
  final int? cityId, areaId;
  final String? cityName, areaName, parentName;
  final bool needsPin, explicitPin;

  Place withPin(LatLng selected) => Place(name, selected,
      alternative: alternative,
      wilayat: wilayat,
      governorateKey: governorateKey,
      cityId: cityId,
      areaId: areaId,
      cityName: cityName,
      areaName: areaName,
      parentName: parentName,
      explicitPin: true);

  static bool inRegion(LatLng point) => inPlannerRegion(point);

  static final _comma = RegExp('[,،]');
  static final _pair = RegExp(r'(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)');
  static final _selectedPin =
      RegExp(r'!3d(-?\d+(?:\.\d+)?)!4d(-?\d+(?:\.\d+)?)');
  static final _placePath = RegExp(r'/(?:place|search)/([^/?#]*)');

  /// A route contains more than one point. Never silently use an origin,
  /// a waypoint or a viewport instead of an explicitly selected destination.
  static List<Place> coordinates(String value) =>
      _candidates(value).where((place) => inRegion(place.point)).toList();

  static bool outsideRegion(String value) =>
      _candidates(value).any((place) => !inRegion(place.point));

  static List<Place> _candidates(String value) {
    final text = LocalDigits.decimal(value.trim()).replaceAll('،', ',');
    if (text.isEmpty || text.length > 8192) return const [];
    final uri = Uri.tryParse(text);
    var raw = text;
    try {
      if (text.contains('%')) raw = Uri.decodeComponent(text);
      if (uri != null && uri.hasQuery) {
        final query = uri.queryParametersAll;
        for (final key in ['destination', 'daddr', 'q', 'query']) {
          if (query.containsKey(key)) {
            final matches = _points(_pair.allMatches(query[key]!.join(' ')));
            if (matches.isEmpty && _selectedPin.hasMatch(raw)) {
              return _points(_selectedPin.allMatches(raw));
            }
            return matches;
          }
        }
        if (query.containsKey('origin') || query.containsKey('saddr')) {
          return const [];
        }
      }
    } on FormatException {
      return const [];
    } on ArgumentError {
      return const [];
    }
    final directions = raw.contains('/dir/');
    if (directions) {
      final steps = raw
          .split('/dir/')
          .last
          .split(RegExp(r'/@|/data=|\?'))
          .first
          .split('/')
          .where((step) => step.isNotEmpty)
          .toList();
      if (steps.length >= 2 && _pair.hasMatch(steps.last)) {
        return _points(_pair.allMatches(steps.last));
      }
    }
    if (_selectedPin.hasMatch(raw)) {
      return _points(_selectedPin.allMatches(raw));
    }
    if (directions) return const [];
    // In /place/Salalah/@lat,lng,zoom the @ pair is only the camera.
    // Accept an explicit coordinate target or let MapLink resolve the name.
    final target = _placePath.firstMatch(raw)?[1]?.replaceAll('+', ' ').trim();
    if (target != null) {
      return _points(_pair.allMatches(target).where((m) => m[0] == target));
    }
    return _points(_pair.allMatches(raw));
  }

  static List<Place> _points(Iterable<RegExpMatch> matches) {
    final places = <String, Place>{};
    for (final match in matches) {
      final lat = double.parse(match[1]!);
      final lng = double.parse(match[2]!);
      if (lat.abs() > 90 || lng.abs() > 180) continue;
      final point = LatLng(lat, lng);
      final label = '$lat, $lng';
      places[label] = Place(label, point);
    }
    return places.values.toList();
  }

  static Place? parse(String value) => coordinates(value).singleOrNull;

  // Include the other spelling or script when matching a live directory row.
  static Set<String> aliasesFor(String value) {
    final term = _normalize(value);
    if (term.isEmpty) return const {};
    return {
      for (final area in _areas)
        if (area.searchNames.any((name) => name.contains(term)))
          ...area.labels.map((s) => s.toLowerCase()),
    };
  }

  // A shared area name is approximate. Require an exact label or alias
  // rather than selecting the first partial match (e.g. a shop in Sohar).
  static List<Place> namedArea(String label, {required bool arabic}) {
    final full = _normalize(label);
    final first = _normalize(label.split(_comma).first);
    if (first.isEmpty) return const [];
    return [
      for (final area in _areas)
        if (area.searchNames.contains(full) || area.searchNames.contains(first))
          area.localized(arabic),
    ];
  }

  /// Match a directory selection exactly. For dropped pins, suggest the nearest
  /// locality for staff review without changing the customer's coordinates.
  static ({String? city, String? area, bool mapPin}) shipmentLocation(
      LatLng point, String label) {
    final longitudeScale = math.cos(point.latitude * math.pi / 180);
    final name = _normalize(label.split(' — ').last);
    final pinLabel = _pair.hasMatch(label.replaceAll('،', ','));
    _Area? closest;
    // Don't assign a distant settlement to a remote address. The reviewer
    // can fill missing names from the pin and the original delivery notes.
    var best = (10 / 111.32) * (10 / 111.32);
    for (final area in _allAreas) {
      final dy = area.point.latitude - point.latitude;
      if (dy * dy > best) continue;
      final dx = (area.point.longitude - point.longitude) * longitudeScale;
      final score = dx * dx + dy * dy;
      if (score > best) continue;
      if (score < best || closest == null) {
        best = score;
        closest = area;
      }
      if (score == 0 && area.searchNames.contains(name)) {
        closest = area;
        break;
      }
    }
    return (
      city: closest?.wilayatEn,
      area: closest?.en.split(_comma).first.trim(),
      mapPin: pinLabel || best != 0,
    );
  }

  // A map pin remains authoritative. The nearest catalog entry is a display hint.
  static String nearestName(LatLng pin, {required bool arabic}) {
    const distance = Distance();
    var best = _areas.first;
    var minimum = double.infinity;
    for (final area in _areas) {
      final meters = distance(pin, area.point);
      if (meters < minimum) {
        best = area;
        minimum = meters;
      }
    }
    return best.localized(arabic).name;
  }

  // Keep empty searches small for popular places and map hints. A typed name
  // can match a locality itself, its wilayat or its governorate.
  static List<Place> search(String query, {required bool arabic}) {
    if (query.trim().isEmpty) {
      return [for (final area in _areas) area.localized(arabic)];
    }
    return suggestions(query, arabic: arabic).matches;
  }

  static ({List<Place> matches, List<Place> nearby}) suggestions(String query,
          {required bool arabic}) =>
      _offlineDirectory.suggestions(query, arabic: arabic);

  // Preserve word boundaries for exact matches in free-form addresses.
  static String addressWords(String text) => _searchText(text);

  static String? governorateFor(String label) =>
      _governorateKeys[_withoutArticle(_searchText(label)).replaceAll(' ', '')];

  // Excel needs complete, exact names, not the picker's partial matches.
  // Every spelling of one locality shares one Place for deduplication.
  static Iterable<(String, Place)> localityLabels() sync* {
    for (final area in _allAreas) {
      final place = area.localized(false);
      for (final label in area.labels) {
        yield (label.split(_comma).first, place);
      }
    }
  }
}

String _normalize(String input) => input
    .toLowerCase()
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll(RegExp('[ىی]'), 'ي')
    .replaceAll('ة', 'ه')
    .replaceAll(RegExp(r'[\s،,ـ\u064B-\u065F\u0670’\-]'), '');

class _Area {
  _Area(this.en, this.ar, double lat, double lng, this.region,
      [List<String> aliases = const [], (String, String)? wilayat])
      : wilayatEn = wilayat?.$1 ?? en,
        wilayatAr = wilayat?.$2 ?? ar,
        point = LatLng(lat, lng),
        labels = [en, ar, ...aliases],
        cityId = null,
        areaId = null,
        shipmentArea = null,
        isCity = false,
        needsPin = false;

  _Area.directory({
    required this.en,
    required this.ar,
    required this.region,
    required this.point,
    required this.wilayatEn,
    required this.wilayatAr,
    required this.cityId,
    required this.areaId,
    required this.isCity,
    this.shipmentArea,
    required this.needsPin,
    required List<String> aliases,
  }) : labels = [en, ar, ...aliases];

  _Area? parent;
  final int? cityId, areaId;
  final bool needsPin, isCity;
  final String? shipmentArea;

  Place localized(bool arabic, {bool crossScript = false}) =>
      Place(arabic ? ar : en, point,
          wilayat: arabic ? wilayatAr : wilayatEn,
          governorateKey: 'pickup_$region',
          cityId: cityId,
          areaId: areaId,
          cityName: cityId != null ? wilayatEn : null,
          areaName: areaId != null ? (shipmentArea ?? en) : null,
          parentName: arabic ? parent?.ar : parent?.en,
          needsPin: needsPin,
          alternative: crossScript ? (arabic ? en : ar) : null);

  final String en, ar, region, wilayatEn, wilayatAr;
  final LatLng point;
  final List<String> labels;
  late final searchNames = labels.map(_normalize).toList();
}

// Offline area suggestions only. The map allows a precise doorstep pin.
// Additional wilayat coordinates converted to decimal degrees and rounded from
// O. A. Marzouk (2021), Table A1, https://doi.org/10.3390/su132313209
// https://creativecommons.org/licenses/by/4.0/
final _areas = [
  // Approximate neighborhood center, © OpenStreetMap contributors (ODbL).
  // https://mapcarta.com/27609010
  _Area('Madinat Al Ilam', 'مدينة الإعلام', 23.60703, 58.48419, 'muscat',
      ['Madinat Al Alam'], ('Bawshar', 'بوشر')),
  _Area('Al Qurum, Bawshar', 'القرم، بوشر', 23.613, 58.484, 'muscat',
      ['Qurm', 'Qurum', 'Al Qurm', 'القرم'], ('Bawshar', 'بوشر')),
  _Area('Bawshar', 'بوشر', 23.556, 58.405, 'muscat',
      ['Bousher', 'Bosher', 'Bowshar', 'Bausher']),
  _Area('Al Amerat', 'العامرات', 23.515, 58.498, 'muscat',
      ['Al Amrat', 'Al Amirat', 'Al Amarat']),
  // © OpenStreetMap contributors (ODbL), https://mapcarta.com/N218115218
  _Area('Al Khuwair', 'الخوير', 23.58630, 58.42974, 'muscat',
      ['Al Khwair', 'Al Khuwayr'], ('Bawshar', 'بوشر')),
  _Area('Ruwi', 'روي', 23.597, 58.55, 'muscat', [], ('Muttrah', 'مطرح')),
  _Area('Sohar', 'صحار', 24.347, 56.708, 'batinah', ['Suhar']),
  _Area('Nizwa', 'نزوى', 22.933, 57.533, 'dakhiliyah'),
  _Area('Salalah', 'صلالة', 17.019, 54.089, 'dhofar', ['Salala']),
  _Area('Sur', 'صور', 22.567, 59.529, 'sharqiyah'),
  _Area('Muscat', 'مسقط', 23.584, 58.408, 'muscat', ['Masqat']),
  _Area('Seeb', 'السيب', 23.670, 58.189, 'muscat',
      ['Al Seeb', 'As Seeb', 'As Sib', 'Al Sib']),
  _Area('Qurayyat', 'قريات', 23.263, 58.920, 'muscat', ['Quriyat', 'Qurayat']),
  _Area('Al Suwaiq', 'السويق', 23.849, 57.439, 'batinah',
      ['As Suwayq', 'Al Suwayq', 'As Suwaiq']),
  _Area('Shinas', 'شناص', 24.742, 56.467, 'batinah'),
  _Area('Barka', 'بركاء', 23.679, 57.886, 'south_batinah'),
  _Area('Al Rustaq', 'الرستاق', 23.391, 57.424, 'south_batinah', ['Ar Rustaq']),
  _Area('Adam', 'أدم', 22.379, 57.527, 'dakhiliyah'),
  _Area('Samail', 'سمائل', 23.298, 57.953, 'dakhiliyah', ['Sumail', 'سمايل']),
  _Area('Al Hamra', 'الحمراء', 23.115, 57.291, 'dakhiliyah'),
  _Area(
      'Thumrait', 'ثمريت', 17.670, 54.033, 'dhofar', ['Thumrayt', 'Thamarit']),
  _Area('Sadah', 'سدح', 17.050, 55.067, 'dhofar'),
  _Area('Masirah', 'مصيرة', 20.651, 58.873, 'sharqiyah'),
  _Area('Ibra', 'إبراء', 22.691, 58.533, 'north_sharqiyah'),
  _Area('Al Mudhaibi', 'المضيبي', 22.570, 58.121, 'north_sharqiyah',
      ['Al Mudhaybi']),
  _Area('Wadi Bani Khalid', 'وادي بني خالد', 22.580, 59.093, 'north_sharqiyah'),
  _Area('Bidiyah', 'بدية', 22.440, 58.799, 'north_sharqiyah', ['Bidiya']),
  _Area('Ibri', 'عبري', 23.226, 56.516, 'dhahirah'),
  _Area('Yanqul', 'ينقل', 23.586, 56.539, 'dhahirah', ['Yankul']),
  _Area('Dhank', 'ضنك', 23.550, 56.257, 'dhahirah', ['Dank']),
  _Area('Al Buraimi', 'البريمي', 24.251, 55.793, 'buraimi', ['Al Buraymi']),
  _Area('Mahdah', 'محضة', 24.400, 55.967, 'buraimi'),
  _Area('Haima', 'هيماء', 19.959, 56.276, 'wusta', ['Hayma', 'هيما']),
  _Area('Duqm', 'الدقم', 19.662, 57.704, 'wusta', ['Ad Duqm']),
  _Area('Mahout', 'محوت', 20.700, 57.922, 'wusta', ['Mahawt', 'Mahut']),
  _Area('Dibba', 'دبا', 25.636, 56.266, 'musandam'),
  _Area('Madha', 'مدحاء', 25.281, 56.316, 'musandam'),
  _Area('Khasab', 'خصب', 26.180, 56.248, 'musandam'),
];
