import 'package:latlong2/latlong.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/response_list.dart';
import '../../../core/utils/load_state.dart';
import '../domain/carrier_quote.dart';

/// One query compares parcels travelling between the same two stops.
/// Sample recipients and checkout prices never enter this request.
class NewShipmentController extends LoadState<List<CarrierQuote>> {
  NewShipmentController(this._client, {required this.from, required this.to});

  static const maxOrders = 100;
  final ApiClient _client;
  final LatLng from, to;
  int orders = 1;
  String? branch;
  bool fastest = false;

  static String coordinates(LatLng point) =>
      '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';

  void change({required int count, required String? pickup}) {
    if (busy || count < 1 || count > maxOrders) return;
    orders = count;
    branch = pickup;
    data = null;
    failed = false;
    notifyListeners();
  }

  void sort(bool byTime) {
    fastest = byTime;
    data?.sort(fastest ? CarrierQuote.byTime : CarrierQuote.byPrice);
    notifyListeners();
  }

  Future<void> compare() => run(() async {
        final json = await _client.postJson(ApiEndpoints.quotes, data: {
          'from': coordinates(from),
          'to': coordinates(to),
          'branch': branch,
          'branch_pickup': branch != null,
          'orders': orders,
          'sort': fastest ? 'fastest' : 'cheapest',
        });
        final quotes = responseList(json, 'quotes')
            .map(CarrierQuote.fromJson)
            .toList();
        return quotes..sort(fastest ? CarrierQuote.byTime : CarrierQuote.byPrice);
      });
}
