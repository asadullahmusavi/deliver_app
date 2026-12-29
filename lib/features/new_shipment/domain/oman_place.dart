import 'package:latlong2/latlong.dart';

import '../../../core/location/location_fix.dart';
import '../../../core/utils/local_digits.dart';

/// A chosen location has a localized label and the same coordinates in both
/// languages. The optional subtitle lets users recognize a cross-script match.
class Place {
  const Place(this.name, this.point, {this.alternative});
  final String name;
  final LatLng point;
  final String? alternative;

  static bool inRegion(LatLng point) => inPlannerRegion(point);

  static final _pair = RegExp(
      r'(-?\d+(?:\.\d+)?)\s*,\s*(-?\d+(?:\.\d+)?)');
  static final _selectedPin =
      RegExp(r'!3d(-?\d+(?:\.\d+)?)!4d(-?\d+(?:\.\d+)?)');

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
            return _points(_pair.allMatches(query[key]!.join(' ')));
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

  static List<Place> search(String query, {required bool arabic}) {
    final term = _normalize(query);
    final crossScript = arabic
        ? RegExp('[a-z]').hasMatch(term)
        : RegExp('[ء-ي]').hasMatch(term);
    return [
      for (final area in _areas)
        if (term.isEmpty || area.searchNames.any((name) => name.contains(term)))
          Place(arabic ? area.ar : area.en, area.point,
              alternative: crossScript ? (arabic ? area.en : area.ar) : null),
    ];
  }
}

String _normalize(String input) => input
    .toLowerCase()
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll(RegExp('[ىی]'), 'ي')
    .replaceAll('ة', 'ه')
    .replaceAll(RegExp(r'[\s،,ـ\u064B-\u065F\u0670’\-]'), '');

class _Area {
  _Area(this.en, this.ar, double lat, double lng,
      [List<String> aliases = const []])
      : point = LatLng(lat, lng),
        labels = [en, ar, ...aliases],
        searchNames = [en, ar, ...aliases].map(_normalize).toList();

  final String en, ar;
  final LatLng point;
  final List<String> labels, searchNames;
}

// Offline area suggestions only. The map allows a precise doorstep pin.
// Additional wilayat coordinates converted to decimal degrees and rounded from
// O. A. Marzouk (2021), Table A1, https://doi.org/10.3390/su132313209
// https://creativecommons.org/licenses/by/4.0/
final _areas = [
  _Area('Al Qurum, Bawshar', 'القرم، بوشر', 23.613, 58.484, ['Qurm']),
  _Area('Bawshar', 'بوشر', 23.556, 58.405, ['Bousher', 'Bosher']),
  _Area('Al Amerat', 'العامرات', 23.515, 58.498, ['Al Amrat']),
  _Area('Al Khuwair', 'الخوير', 23.588, 58.383, ['Al Khwair']),
  _Area('Ruwi', 'روي', 23.597, 58.55),
  _Area('Sohar', 'صحار', 24.347, 56.708, ['Suhar']),
  _Area('Nizwa', 'نزوى', 22.933, 57.533),
  _Area('Salalah', 'صلالة', 17.019, 54.089),
  _Area('Sur', 'صور', 22.567, 59.529),
  _Area('Muscat', 'مسقط', 23.584, 58.408, ['Masqat']),
  _Area('Seeb', 'السيب', 23.670, 58.189, ['Al Seeb', 'As Seeb']),
  _Area('Qurayyat', 'قريات', 23.263, 58.920, ['Quriyat', 'Qurayat']),
  _Area('Al Suwaiq', 'السويق', 23.849, 57.439, ['As Suwayq']),
  _Area('Shinas', 'شناص', 24.742, 56.467),
  _Area('Barka', 'بركاء', 23.679, 57.886),
  _Area('Al Rustaq', 'الرستاق', 23.391, 57.424, ['Ar Rustaq']),
  _Area('Adam', 'أدم', 22.379, 57.527),
  _Area('Samail', 'سمائل', 23.298, 57.953, ['Sumail', 'سمايل']),
  _Area('Al Hamra', 'الحمراء', 23.115, 57.291),
  _Area('Thumrait', 'ثمريت', 17.670, 54.033),
  _Area('Sadah', 'سدح', 17.050, 55.067),
  _Area('Masirah', 'مصيرة', 20.651, 58.873),
  _Area('Ibra', 'إبراء', 22.691, 58.533),
  _Area('Al Mudhaibi', 'المضيبي', 22.570, 58.121, ['Al Mudhaybi']),
  _Area('Wadi Bani Khalid', 'وادي بني خالد', 22.580, 59.093),
  _Area('Bidiyah', 'بدية', 22.440, 58.799, ['Bidiya']),
  _Area('Ibri', 'عبري', 23.226, 56.516),
  _Area('Yanqul', 'ينقل', 23.586, 56.539, ['Yankul']),
  _Area('Dhank', 'ضنك', 23.550, 56.257),
  _Area('Al Buraimi', 'البريمي', 24.251, 55.793, ['Al Buraymi']),
  _Area('Mahdah', 'محضة', 24.400, 55.967),
  _Area('Haima', 'هيماء', 19.959, 56.276),
  _Area('Duqm', 'الدقم', 19.662, 57.704, ['Ad Duqm']),
  _Area('Mahout', 'محوت', 20.700, 57.922),
  _Area('Dibba', 'دبا', 25.636, 56.266),
  _Area('Madha', 'مدحاء', 25.281, 56.316),
  _Area('Khasab', 'خصب', 26.180, 56.248),
];
