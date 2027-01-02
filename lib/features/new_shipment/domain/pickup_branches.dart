import 'package:latlong2/latlong.dart';

import '../../branches/domain/branch.dart';
import 'oman_place.dart';

/// Rank one receiver's pickup options without changing the shared directory.
/// Compare full-precision Vincenty distances. Round only the displayed km.
class PickupBranches {
  PickupBranches(this.directory, this.receiver, this.place) {
    final assigned =
        directory.any((b) => b.hasCarrierList || b.carrierIds.isNotEmpty);
    for (final branch in directory) {
      if (assigned && branch.carrierIds.isEmpty) continue;
      final pin = branch.point;
      if (pin != null && !Place.inRegion(pin)) continue;
      _byKey[branch.choiceKey] = branch;
    }
  }

  final List<Branch> directory;
  final LatLng receiver;
  final Place? place;
  final _byKey = <String, Branch>{};
  Branch? current(Branch branch) => _byKey[branch.choiceKey];

  static const distance = Distance(roundResult: false);
  late final _meters = {
    for (final b in _byKey.values)
      if (b.point case final pin?) b.choiceKey: distance(receiver, pin),
  };
  double? km(Branch branch) {
    final meters = _meters[branch.choiceKey];
    return meters == null ? null : meters / 1000;
  }

  // A city center can order branches without pins. Never show its distance
  // as a branch distance, put it on the map or send it to checkout.
  late final _city = place?.cityName ?? place?.wilayat ?? '';
  late final _receiverCenter = _center(_city);
  static LatLng? _center(String name) => name.isEmpty
      ? null
      : OmanDirectory.offline.cityCenter(name, arabic: false)?.point;

  double _fallback(Branch branch) {
    final name = branch.wilayat;
    if (name.isEmpty) return double.infinity;
    final center = _center(name);
    if ((center != null && center == _receiverCenter) ||
        (_city.isNotEmpty &&
            Place.addressWords(name) == Place.addressWords(_city))) {
      return 0;
    }
    return center == null ? double.infinity : distance(receiver, center);
  }

  late final List<Branch> options = _rank();
  List<Branch> _rank() {
    final fallback = {
      for (final b in _byKey.values)
        if (b.point == null) b.choiceKey: _fallback(b),
    };
    final rows = _byKey.values.toList()
      ..sort((a, b) {
        final left = _meters[a.choiceKey], right = _meters[b.choiceKey];
        if (left == null && right != null) return 1;
        if (right == null && left != null) return -1;
        final result = (left ?? fallback[a.choiceKey]!)
            .compareTo(right ?? fallback[b.choiceKey]!);
        if (result != 0) return result;
        final id = (a.numericId ?? 0).compareTo(b.numericId ?? 0);
        return id != 0 ? id : a.choiceKey.compareTo(b.choiceKey);
      });
    return List.unmodifiable(rows);
  }
}
