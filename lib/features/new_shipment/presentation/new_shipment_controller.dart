import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/response_list.dart';
import '../domain/carrier_quote.dart';
import '../domain/rate_query.dart';

enum RateSort { cheapest, fastest, nearest }

/// One query compares parcels travelling between the same two stops.
/// Sample recipients and checkout prices never enter this request.
class NewShipmentController extends ChangeNotifier {
  NewShipmentController(this._client,
      {required this.from, required this.to, this.distinctAreas = false});

  static const maxOrders = 100;
  final ApiClient _client;
  final LatLng from, to;
  final bool distinctAreas;
  bool get sameStop => from == to && !distinctAreas;
  int orders = 1;
  String? branch;
  int? branchId;
  bool outsideArea = false;
  RateSort sortBy = RateSort.cheapest;
  List<CarrierQuote>? data;
  bool failed = false;
  RateQuery? lastQuery;

  Timer? _debounce;
  Future<void>? _pending;
  int _revision = 0;
  bool _disposed = false;
  bool get scheduled => _debounce?.isActive ?? false;
  bool get busy => _pending != null;

  static String coordinates(LatLng point, {int decimals = 5}) =>
      '${point.latitude.toStringAsFixed(decimals)}, ${point.longitude.toStringAsFixed(decimals)}';

  void change({required int count, required String? pickup, int? pickupId}) {
    if (_disposed || count < 1 || count > maxOrders) return;
    if (count == orders && pickup == branch && pickupId == branchId) return;
    _invalidate();
    orders = count;
    branch = pickup;
    if (pickup == null && sortBy == RateSort.nearest) {
      sortBy = RateSort.cheapest;
    }
    branchId = pickup == null ? null : pickupId;
    notifyListeners();
  }

  void sort(RateSort order) {
    if (_disposed || sortBy == order) return;
    if (order == RateSort.nearest && branch == null) return;
    sortBy = order;
    _sortRates();
    notifyListeners();
  }

  void _sortRates() {
    final quotes = data;
    if (quotes == null) return;
    mergeSort(quotes, compare: (a, b) {
      final price = CarrierQuote.byPrice(a, b);
      final eta = a.hours.compareTo(b.hours);
      if (sortBy == RateSort.fastest && eta != 0) return eta;
      if (price != 0) return price;
      return eta != 0 ? eta : a.carrier.compareTo(b.carrier);
    });
  }

  void scheduleComparison() {
    if (_disposed || busy || sameStop) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 260), compare);
    lastQuery = null;
    failed = false;
    notifyListeners();
  }

  Future<void> compare() {
    if (_disposed || sameStop) return Future.value();
    _debounce?.cancel();
    final pending = _pending;
    if (pending != null) return pending;
    // Only an input change invalidates prices. A same-route refresh replaces
    // the previous cards once a complete, valid response has arrived.
    if (data?.isEmpty == true) data = null;
    lastQuery = null;
    failed = false;
    final request = _pending = _fetch(_revision);
    notifyListeners();
    return request;
  }

  Future<void> _fetch(int revision) async {
    final payload = {
      // Directory reference points use six decimals, including coastal areas.
      'from': coordinates(from, decimals: 6),
      'to': coordinates(to, decimals: 6),
      if (branchId != null) 'branch_id': branchId else 'branch': branch,
      'branch_pickup': branch != null,
      'orders': orders,
      // Each query is for one branch. Nearest orders the branches locally,
      // then shows the lowest price first within the chosen branch.
      'sort': sortBy == RateSort.fastest ? 'fastest' : 'cheapest',
      if (kDebugMode) 'rate_check': true,
    };
    var receivedResponse = false;
    try {
      final json = await Future.sync(
          () => _client.postJson(ApiEndpoints.quotes, data: payload));
      if (revision != _revision) return;
      outsideArea = false;
      receivedResponse = true;
      final rows = responseList(json, 'quotes');
      data = rows.map(CarrierQuote.fromJson).toList();
      if (kDebugMode) {
        lastQuery = RateQuery.result(payload, rows, json['rate_check']);
      }
      _sortRates();
    } catch (error) {
      if (revision != _revision) return;
      if (error is! Exception) rethrow;
      outsideArea =
          error is AppException && error.code == 'outside_service_area';
      if (kDebugMode) {
        lastQuery = RateQuery.failure(payload, error,
            receivedResponse: receivedResponse);
      }
      if (outsideArea) data = null;
      failed = true;
    } finally {
      if (revision == _revision) {
        _pending = null;
        notifyListeners();
      }
    }
  }

  // Even a change back to an earlier branch must ignore its original response.
  void _invalidate() {
    _revision++;
    outsideArea = false;
    _debounce?.cancel();
    _pending = null;
    lastQuery = null;
    failed = false;
    data = null;
  }

  @override
  void dispose() {
    _disposed = true;
    _invalidate();
    super.dispose();
  }
}
