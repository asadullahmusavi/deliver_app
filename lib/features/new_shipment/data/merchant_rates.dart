import 'package:latlong2/latlong.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/carrier_quote.dart';
import '../domain/oman_place.dart';
import 'bulk_excel.dart';

// Reuse the offline place directory, including its cross-script aliases.
// The first label in e.g. "Al Qurum, Bawshar" is a neighborhood in its own right.
String _words(String text) => text
    .toLowerCase()
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll(RegExp('[ىی]'), 'ي')
    .replaceAll('ة', 'ه')
    .replaceAll(RegExp(r'[ـ\u064B-\u065F\u0670]'), '')
    .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
    .trim();

final _labels = _areaLabels();

Map<String, Set<Place>> _areaLabels() {
  final labels = <String, Set<Place>>{};
  for (final place in Place.search('', arabic: false)) {
    // aliasesFor also returns substring matches. Keep only this place's names.
    for (final label in Place.aliasesFor(place.name)) {
      if (!Place.namedArea(label, arabic: false)
          .any((p) => p.point == place.point)) {
        continue;
      }
      final name = _words(label.split(RegExp('[,،]')).first);
      (labels[name] ??= {}).add(place);
    }
  }
  return labels;
}

final _details = RegExp(
    r'^(?:(?:house|building|villa|street|road|way|block|apt|flat|apartment|floor|shop|unit|بيت|منزل|فيلا|بنايه|عماره|مبني|شارع|طريق|سكه|شقه|طابق|محل) |[0-9٠-٩۰-۹]+$)');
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
  final matches = <Place>{};
  var unknown = false;
  for (final part in order.address.split(_separators)) {
    final text = _words(part);
    if (text.isEmpty || const {'oman', 'عمان', 'سلطنه عمان'}.contains(text)) {
      continue;
    }
    final words = text.split(' ');
    var recognized = false;
    for (var start = 0; start < words.length; start++) {
      // The longest place name in the local catalog has four words.
      for (var end = (start + 4).clamp(0, words.length); end > start; end--) {
        final found = _labels[words.sublist(start, end).join(' ')];
        if (found == null) continue;
        final other = [...words.take(start), ...words.skip(end)].join(' ');
        if (other.isNotEmpty &&
            !_details.hasMatch(other) &&
            !const {'ولايه', 'مدينه', 'city', 'wilayat'}.contains(other)) {
          // A shop or an unknown district may include a familiar place name.
          return null;
        }
        matches.addAll(found);
        recognized = true;
        // Match a multiword alias such as Al Seeb just once.
        start = end - 1;
        break;
      }
    }
    if (!recognized && !_details.hasMatch(text)) unknown = true;
  }
  // A named neighborhood can include its wilayat and governorate.
  // Two distinct cities (Seeb and Muscat) still need a manual pin.
  bool governorate(Place p) {
    final name = p.name.toLowerCase().replaceFirst(RegExp('^al '), '');
    return p.governorateKey == 'pickup_$name';
  }

  final neighborhoods = matches.where((p) => p.wilayat != p.name);
  final area = matches
      .where((p) => !neighborhoods.any((n) =>
          n.wilayat == p.name ||
          (governorate(p) && p.governorateKey == n.governorateKey)))
      .singleOrNull;
  if (area == null || (unknown && governorate(area))) return null;
  return area.point;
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
