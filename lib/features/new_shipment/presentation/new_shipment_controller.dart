import 'package:latlong2/latlong.dart';
import '../../../core/config/env.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/response_list.dart';
import '../../../core/utils/load_state.dart';
import '../domain/carrier_quote.dart';

class NewShipmentController extends LoadState<List<CarrierQuote>> {
  NewShipmentController(this._client);
  final ApiClient _client;
  LatLng from = const LatLng(23.5880, 58.3829);
  LatLng to = const LatLng(24.3470, 56.7085);
  int orders = 1;
  String? branch;
  bool fastest = false;

  static String coordinates(LatLng point) =>
      '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';

  void update({LatLng? origin, LatLng? destination, int? count}) {
    if (busy) return;
    from = origin ?? from;
    to = destination ?? to;
    orders = count == null || count < 1 ? orders : count;
    data = null;
    failed = false;
    notifyListeners();
  }

  void chooseBranch(String? value) {
    if (busy) return;
    branch = value;
    update();
  }

  void sort(bool byTime) {
    fastest = byTime;
    data?.sort(fastest ? CarrierQuote.byTime : CarrierQuote.byPrice);
    notifyListeners();
  }

  Future<void> compare() => run(() async {
    final List<CarrierQuote> quotes;
    if (AppEnv.demo) {
      final base = (branch == null ? 2.45 : 1.85) + 0.65 * orders;
      quotes = [
        CarrierQuote('Genakom', base, 48),
        CarrierQuote('Asyad', base + 0.55, 18),
        CarrierQuote('Wasalli', base + 0.25, 36),
      ];
    } else {
      final json = await _client.postJson(ApiEndpoints.quotes, data: {
        'from': coordinates(from),
        'to': coordinates(to),
        'branch': branch,
        'branch_pickup': branch != null,
        'orders': orders,
        'sort': fastest ? 'fastest' : 'cheapest',
      });
      quotes = responseList(json, 'quotes').map(CarrierQuote.fromJson).toList();
    }
    return quotes..sort(fastest ? CarrierQuote.byTime : CarrierQuote.byPrice);
  });
}
