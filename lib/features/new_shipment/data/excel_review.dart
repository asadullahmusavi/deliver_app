import 'package:latlong2/latlong.dart';

import '../domain/checkout_input.dart';
import '../domain/oman_place.dart';
import 'bulk_excel.dart';
import 'map_link.dart';
import 'merchant_rates.dart';

/// One selected worksheet. Review never changes the original workbook and
/// never drops a row, including when the screen only shows incomplete orders.
class ExcelReview {
  ExcelReview(this.sheet, {Place? initialPickup}) : rows = sheet.review() {
    if (sheet.header < 0) _readUnlabelled();
    final address = common('pickup_address');
    if (address.isEmpty) {
      if (!multiplePickups) pickup = initialPickup;
    } else if (address == initialPickup?.name) {
      pickup = initialPickup;
    } else {
      final exact = ExcelOrderDraft.mapPoint(address)?.point;
      final point = exact ?? importAddressPoint(address);
      if (point != null && address.runes.length <= 255) {
        pickup = Place(address, point);
        pickupApproximate = exact == null;
      }
    }
    for (final row in rows) {
      _locate(row);
    }
  }

  final OrderSheet sheet;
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
                    importAddressPoint(v) != null)))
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

  // Pickup values are common to the worksheet and never modified by edits
  // to one recipient. Cache them for scrolling through large imports.
  final _sharedValues = <String, Set<String>>{};
  Set<String> _shared(String key) => _sharedValues.putIfAbsent(
      key, () => rows.map((r) => r[key]).where((s) => s.isNotEmpty).toSet());
  String common(String key) => _shared(key).singleOrNull ?? '';
  bool get multiplePickups => _shared('pickup_address').length > 1;
  late final String contactPhone = rows
          .map((r) => r.pickupPhone)
          .where((s) => s.isNotEmpty)
          .toSet()
          .singleOrNull ??
      '';

  void selectPickup(Place place) {
    final address = common('pickup_address');
    // When only the pin was missing, keep the merchant's full written address.
    pickup = pickup == null && address.isNotEmpty && address.runes.length <= 255
        ? Place(address, place.point,
            cityId: place.cityId, areaId: place.areaId, cityName: place.cityName,
            areaName: place.areaName, explicitPin: place.explicitPin,
            approximate: place.approximate)
        : place;
    pickupApproximate = false;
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
      location =
          importAddressPoint(row.locationText, governorate: row.governorate);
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
