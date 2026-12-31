import 'package:latlong2/latlong.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/carrier_quote.dart';
import '../domain/oman_place.dart';
import 'bulk_excel.dart';

// Build one index of whole names in both languages for the entire worksheet.
final _labels = _areaLabels();
final _longestName = _labels.keys
    .map((name) => name.split(' ').length)
    .reduce((a, b) => a > b ? a : b);

Map<String, Set<Place>> _areaLabels() {
  final labels = <String, Set<Place>>{};
  for (final (label, place) in Place.localityLabels()) {
    final name = Place.addressWords(label);
    if (name.isNotEmpty && !_details.hasMatch(name)) {
      (labels[name] ??= {}).add(place);
    }
  }
  return labels;
}

final _details = RegExp(
    r'^(?:(?:house|building|villa|street|road|way|block|apt|flat|apartment|floor|shop|unit|بيت|منزل|فيلا|بنايه|عماره|مبني|شارع|طريق|سكه|شقه|طابق|محل)(?: |$)|[0-9٠-٩۰-۹]+$)');
final _separators = RegExp(r'[,،;؛|/\n\r–—]+|\s+-|-\s+');

/// Infer an approximate pin only from whole place names. Preserve the
/// customer's original text, and leave ambiguous destinations for review.
LatLng? importPoint(BulkOrder order) {
  final lat = order.latitude, lng = order.longitude;
  if (lat != null || lng != null) {
    if (lat == null || lng == null) return null;
    final point = LatLng(lat, lng);
    return Place.inRegion(point) ? point : null;
  }
  return importAddressPoint(order.address);
}

LatLng? importAddressPoint(String address, {String? governorate}) {
  if (address.length > 512) return null;
  final matches = <Set<Place>>[];
  String? region =
      governorate == null ? null : Place.governorateFor(governorate);
  if (governorate != null && region == null) return null;
  for (final part in address.split(_separators)) {
    final text = Place.addressWords(part);
    if (text.isEmpty || const {'oman', 'عمان', 'سلطنه عمان'}.contains(text)) {
      continue;
    }
    // A governorate can narrow the results but cannot provide a pin.
    // Muscat also names a city, so keep it in the list of candidates.
    if (!_labels.containsKey(text)) {
      final key = Place.governorateFor(
          text.replaceFirst(RegExp('^(governorate|محافظه) '), ''));
      if (key != null) {
        if (region != null && region != key) return null;
        region = key;
        continue;
      }
    }
    final words = text.split(' ');
    var recognized = false;
    for (var start = 0; start < words.length; start++) {
      for (var end = (start + _longestName).clamp(0, words.length);
          end > start;
          end--) {
        final found = _labels[words.sublist(start, end).join(' ')];
        if (found == null) continue;
        final other = [...words.take(start), ...words.skip(end)].join(' ');
        if (other.isNotEmpty &&
            !_details.hasMatch(other) &&
            !const {'ولايه', 'مدينه', 'city', 'wilayat'}.contains(other)) {
          // A shop or an unknown district may include a familiar place name.
          return null;
        }
        matches.add(found);
        recognized = true;
        // Match a multiword alias such as Al Seeb just once.
        start = end - 1;
        break;
      }
    }
    if (!recognized && !_details.hasMatch(text)) return null;
  }
  // A named neighborhood can include its wilayat and governorate.
  // Two distinct cities (Seeb and Muscat) still need a manual pin.
  bool isGovernorate(Place p) {
    final name = p.name.toLowerCase().replaceFirst(RegExp('^al '), '');
    return p.governorateKey == 'pickup_$name';
  }

  // Resolve repeated names only if all supplied place labels agree with
  // one pin. A matching wilayat or governorate can disambiguate a village.
  bool agrees(Place candidate, Place label) =>
      candidate == label ||
      (candidate.name != candidate.wilayat &&
          candidate.governorateKey == label.governorateKey &&
          (candidate.wilayat == label.name || isGovernorate(label)));

  final area = matches
      .expand((group) => group)
      .toSet()
      .where((candidate) =>
          (region == null || candidate.governorateKey == region) &&
          matches
              .every((group) => group.any((label) => agrees(candidate, label))))
      .singleOrNull;
  return area?.point;
}

/// Masar's flat tariffs vary by branch and service. The checkout endpoint
/// still validates every address and computes the authoritative combined fee.
class MerchantRates {
  MerchantRates(this.client, this.from);
  final ApiClient client;
  final LatLng from;
  final _rates = <int?, List<CarrierQuote>>{};

  Future<CarrierQuote?> select(BulkOrder order, LatLng to,
      {bool preferVip = false}) async {
    String pin(LatLng point) =>
        '${point.latitude.toStringAsFixed(6)},${point.longitude.toStringAsFixed(6)}';
    final branch = order.branchId;
    if (!_rates.containsKey(branch)) {
      final result = await client.postJson(ApiEndpoints.quotes, data: {
        'from': pin(from),
        'to': pin(to),
        'orders': 1,
        'sort': 'cheapest',
        'branch_pickup': branch != null,
        if (branch != null) 'branch_id': branch,
      });
      final rows = result['quotes'];
      if (rows is! List) throw const FormatException('Missing quotes');
      _rates[branch] = rows.map(CarrierQuote.fromJson).toList()
        ..sort(CarrierQuote.byPrice);
    }
    return _rates[branch]!
        .where((q) =>
            q.canCheckout(pickup: branch != null) &&
            q.branchId == branch &&
            q.service == (preferVip ? 'vip' : order.service) &&
            q.supportsPrecision(1) &&
            (order.carrierId == null || q.carrierId == order.carrierId) &&
            (order.codAmount == null || q.codEnabled))
        .firstOrNull;
  }
}
