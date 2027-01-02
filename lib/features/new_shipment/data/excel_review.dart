import 'package:latlong2/latlong.dart';

import '../domain/checkout_input.dart';
import '../domain/oman_place.dart';
import 'bulk_excel.dart';
import 'map_link.dart';
import 'merchant_rates.dart';

/// One selected worksheet. Review never changes the original workbook and
/// never drops a row, including when the screen only shows incomplete orders.
class ExcelReview {
  ExcelReview(this.sheet, {Place? initialPickup, this.directory})
      : rows = sheet.review() {
    if (sheet.header < 0) _readUnlabelled();
    if (multiplePickups) {
      pickup = initialPickup;
      for (final address in _shared('pickup_address')) {
        if (address.isEmpty) continue;
        final place = _resolvePickup(address, initialPickup);
        if (place != null) _pickupPlaces[address] = place;
      }
    } else {
      final address = common('pickup_address');
      pickup = _resolvePickup(address, initialPickup);
      pickupApproximate = pickup?.approximate ?? false;
    }
    for (final row in rows) {
      _locate(row);
    }
  }

  final OrderSheet sheet;
  final OmanDirectory? directory;
  final List<ExcelOrderDraft> rows;
  final pins = <int, LatLng>{};
  final selectedPlaces = <int, Place>{};
  final approximate = <int>{};
  Place? pickup;
  bool pickupApproximate = false;

  // Headerless contact lists often contain just name, phone and town.
  // Use the town only if one column consistently contains known locations.
  // More than one remaining text field needs the merchant's choice.
  void _readUnlabelled() {
    if (!sheet.mapping.containsValue('phone') || sheet.columns.length > 12) {
      return;
    }
    final other =
        sheet.columns.where((c) => !sheet.mapping.containsKey(c)).toSet();
    Iterable<String> sample(String col) =>
        sheet.data.map((r) => r.cells[col]).whereType<String>().take(12);
    final area = other
        .where((c) =>
            sample(c).isNotEmpty &&
            sample(c).every((v) =>
                v.length <= 120 &&
                (ExcelOrderDraft.mapPoint(v) != null ||
                    _matchAddress(v) != null)))
        .singleOrNull;
    if (area == null) return;
    other.remove(area);
    sheet.mapping[area] = 'address';
    final name = other.singleOrNull;
    final words =
        RegExp(r"^[\p{L}\p{M}][\p{L}\p{M} .’'-]{0,63}$", unicode: true);
    if (name != null && sample(name).every(words.hasMatch)) {
      sheet.mapping[name] = 'name';
    }
    for (final row in rows) {
      row.readValues();
    }
  }

  // Only correct known spellings in complete address components. Keep the
  // original cells for review and let the directory resolve any ambiguity.
  static const _importSpellings = {
    'muscut': 'Muscat',
    'sohor': 'Sohar',
    'nizwha': 'Nizwa',
  };
  static final _component = RegExp(r'[^,،;؛|\n\r]+');

  Place? _matchAddress(String address, {String? governorate}) {
    Place? match(String text) {
      final index = directory ?? OmanDirectory.offline;
      final place = index.matchImport(text,
          governorate: governorate, arabic: sheet.arabic);
      if (directory != null && (place == null || place.cityId != null)) {
        return place;
      }
      // Offline points have no server IDs. Keep the English city name for
      // checkout and preserve legacy matching for free-form pickup details.
      final point = directory == null
          ? importAddressPoint(text, governorate: governorate)
          : place?.point;
      if (point == null) return null;
      if (place == null || point != place.point) {
        return Place(address, point, approximate: true);
      }
      final city = sheet.arabic
          ? index.matchImport(text, governorate: governorate)?.wilayat
          : place.wilayat;
      return Place(place.name, point,
          cityName: city,
          wilayat: place.wilayat,
          governorateKey: place.governorateKey,
          approximate: true);
    }

    final exact = match(address);
    if (exact != null) return exact;
    final corrected = address.replaceAllMapped(_component, (part) {
      final raw = part[0]!;
      return _importSpellings[raw.trim().toLowerCase()] ?? raw;
    });
    return corrected == address ? null : match(corrected);
  }

  // Only a blank pickup may inherit the batch default. Repeated pickup
  // addresses share their location, even when a merchant corrects it.
  final _pickupPlaces = <String, Place>{};

  Place? _resolvePickup(String address, Place? initial) {
    if (address.isEmpty || address == initial?.name) return initial;
    if (address.runes.length > 255) return null;
    final exact = ExcelOrderDraft.mapPoint(address)?.point;
    if (exact != null) return Place(address, exact, explicitPin: true);
    final named = _matchAddress(address);
    return named == null ? null : _placeForAddress(address, named, null);
  }

  Place? pickupFor(ExcelOrderDraft row) {
    final address = row['pickup_address'];
    if (multiplePickups && address.isNotEmpty) return _pickupPlaces[address];
    return pickup;
  }

  void selectRowPickup(ExcelOrderDraft row, Place place) {
    final address = row['pickup_address'];
    if (!multiplePickups || address.isEmpty) {
      selectPickup(place);
      return;
    }
    _pickupPlaces[address] =
        _placeForAddress(address, place, _pickupPlaces[address]);
  }

  // An empty cell is a separate case, even if the other orders all have
  // the same pickup. A merchant may still choose a default for the gaps.
  final _sharedValues = <String, Set<String>>{};
  Set<String> _shared(String key) =>
      _sharedValues.putIfAbsent(key, () => rows.map((r) => r[key]).toSet());
  String common(String key) => _shared(key).singleOrNull ?? '';
  bool get multiplePickups => _shared('pickup_address').length > 1;
  late final String contactPhone =
      rows.map((r) => r.pickupPhone).toSet().singleOrNull ?? '';

  Place _placeForAddress(String address, Place place, Place? previous) {
    // When only the pin was missing, keep the merchant's full written address.
    return previous == null && address.isNotEmpty && address.runes.length <= 255
        ? Place(address, place.point,
            wilayat: place.wilayat,
            governorateKey: place.governorateKey,
            cityId: place.cityId,
            areaId: place.areaId,
            cityName: place.cityName,
            areaName: place.areaName,
            explicitPin: place.explicitPin,
            approximate: place.approximate)
        : place;
  }

  void selectPickup(Place place) {
    pickup = _placeForAddress(common('pickup_address'), place, pickup);
    pickupApproximate = place.approximate;
  }

  void _locate(ExcelOrderDraft row) {
    selectedPlaces.remove(row.row);
    pins.remove(row.row);
    approximate.remove(row.row);
    if (row['branch_id'].isNotEmpty) return; // The directory supplies this pin.
    final lat = row['latitude'], lng = row['longitude'];
    final explicit = lat.isNotEmpty || lng.isNotEmpty;
    final latitude = double.tryParse(CheckoutInput.decimal(lat));
    final longitude = double.tryParse(CheckoutInput.decimal(lng));
    LatLng? location;
    if (explicit) {
      if (latitude == null ||
          longitude == null ||
          !latitude.isFinite ||
          !longitude.isFinite ||
          latitude.abs() > 90 ||
          longitude.abs() > 180) {
        return;
      }
      final point = LatLng(latitude, longitude);
      if (Place.inRegion(point)) location = point;
    } else if (!row.checkPin &&
        row.locationText.isNotEmpty &&
        row.locationText.length <= 512) {
      final place =
          _matchAddress(row.locationText, governorate: row.governorate);
      if (place == null) return;
      selectedPlaces[row.row] = place;
      location = place.point;
    }
    if (location != null) {
      pins[row.row] = location;
      if (!explicit) approximate.add(row.row);
    }
  }

  bool needsPin(ExcelOrderDraft row) =>
      row['branch_id'].isEmpty && !pins.containsKey(row.row);
  bool incomplete(ExcelOrderDraft row) =>
      needsPin(row) || row.problems.isNotEmpty;

  void selectPin(ExcelOrderDraft row, Place place) {
    row.edit({
      if (row['address'].isEmpty) 'address': place.name,
      'latitude': place.point.latitude.toString(),
      'longitude': place.point.longitude.toString(),
    });
    _locate(row);
    if (pins[row.row] == place.point) selectedPlaces[row.row] = place;
  }

  void edit(ExcelOrderDraft row, Map<String, String> changes) {
    final updates = Map.of(changes);
    if (changes.containsKey('address') &&
        changes['address']!.trim() != row['address'] &&
        !changes.containsKey('latitude') &&
        !changes.containsKey('longitude')) {
      // A different destination must not keep the previous GPS coordinates.
      final address = changes['address']!;
      final pin = ExcelOrderDraft.mapPoint(address);
      if (row['address'].isNotEmpty || pin != null) {
        updates['latitude'] = pin?.point.latitude.toString() ?? '';
        updates['longitude'] = pin?.point.longitude.toString() ?? '';
        row.shortLink = MapLink.shortUrl(address);
        row.checkPin = row.shortLink != null;
      }
    }
    row.edit(updates);
    if (updates.keys.any(
        const {'address', 'latitude', 'longitude', 'branch_id'}.contains)) {
      _locate(row);
    }
  }

  void fillContents(String value) {
    if (value.trim().isEmpty) return;
    for (final row in rows) {
      if (row['contents'].isEmpty) row.edit({'contents': value});
    }
  }

  // A merchant can use an unfamiliar value in the first incomplete order.
  // Reuse that same source for empty fields only, never for payment or IDs.
  void fillFrom(String field, String column) {
    if (!ExcelOrderDraft.requiredKeys.contains(field)) return;
    for (final row in rows) {
      final text = row.extra[column];
      if (row[field].isEmpty &&
          row.choices(field).isEmpty &&
          text != null &&
          row.canReuse(field, column)) {
        edit(row, {field: text});
      }
    }
  }

  void applySuggestions(Map<String, String> recognized) {
    final accepted = <String, String>{};
    for (final entry in recognized.entries) {
      if (!sheet.columns.contains(entry.key) ||
          sheet.mapping.containsKey(entry.key) ||
          sheet.mapping.containsValue(entry.value) ||
          recognized.values.where((v) => v == entry.value).length != 1) {
        continue;
      }
      accepted[entry.key] = entry.value;
    }
    if (accepted.isEmpty) return;
    sheet.mapping.addAll(accepted);
    for (final row in rows) {
      row.readValues();
      _locate(row);
    }
  }

  List<BulkOrder> orders() => [for (final row in rows) row.requireOrder()];
}
