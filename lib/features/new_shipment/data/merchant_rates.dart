import 'package:latlong2/latlong.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/carrier_quote.dart';
import '../domain/oman_place.dart';
import 'bulk_excel.dart';

/// Only exact, unambiguous matches can supply an approximate area pin.
/// Keep the complete address as entered, even when a pin is adjusted.
LatLng? importPoint(BulkOrder order) {
  if (order.latitude != null && order.longitude != null) {
    final point = LatLng(order.latitude!, order.longitude!);
    return Place.inRegion(point) ? point : null;
  }
  final points = {
    for (final segment in order.address.split(RegExp('[,،]')))
      for (final area in Place.namedArea(segment.trim(), arabic: false))
        area.point,
  };
  return points.singleOrNull;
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
