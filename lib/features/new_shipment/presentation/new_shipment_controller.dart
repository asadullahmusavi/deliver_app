import 'package:flutter/foundation.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

enum QuoteSortMode { cheapest, fastest }

class QuoteOption {
  const QuoteOption({
    required this.carrier,
    required this.priceOmr,
    required this.etaLabel,
  });

  final String carrier;
  final double priceOmr;
  final String etaLabel;
}

class NewShipmentController extends ChangeNotifier {
  NewShipmentController(this._apiClient);

  final ApiClient _apiClient;

  static const List<String> omanBranches = <String>[
    'Al Khuwair Flagship Hub · Muscat',
    'Sohar Main Hub · Sohar',
    'Salalah Al Saadah Branch · Salalah',
    'Nizwa Firq Hub · Nizwa',
    'Sur Center · Sur',
  ];

  String pickupAddress = 'Muscat - Al Khuwair';
  String destinationAddress = 'Sohar - Falaj Al Qabail';
  String selectedBranch = omanBranches.first;
  String recipientName = 'Tariq Al Hinai';
  String contentsSummary = 'Parcel box';
  bool branchPickup = true;
  int orderCount = 1;
  QuoteSortMode sortMode = QuoteSortMode.cheapest;
  bool isLoading = false;
  String? lastConfirmedMessage;

  List<QuoteOption> get quotes {
    final double base = branchPickup ? 1.85 : 2.45;
    final double perOrder = 0.65 * orderCount;
    final List<QuoteOption> list = <QuoteOption>[
      QuoteOption(
        carrier: 'Genakom',
        priceOmr: base + perOrder,
        etaLabel: '1–2 days',
      ),
      QuoteOption(
        carrier: 'Asyad',
        priceOmr: base + perOrder + 0.55,
        etaLabel: 'Same/Next day',
      ),
      QuoteOption(
        carrier: 'Wasalli',
        priceOmr: base + perOrder + 0.25,
        etaLabel: '1–2 days',
      ),
    ];
    if (sortMode == QuoteSortMode.cheapest) {
      list.sort((QuoteOption a, QuoteOption b) => a.priceOmr.compareTo(b.priceOmr));
    } else {
      list.sort((QuoteOption a, QuoteOption b) => a.etaLabel.compareTo(b.etaLabel));
    }
    return list;
  }

  void setPickupAddress(String value) {
    pickupAddress = value.trim().isEmpty ? 'Muscat - Al Khuwair' : value.trim();
    notifyListeners();
  }

  void setDestinationAddress(String value) {
    destinationAddress = value.trim().isEmpty ? 'Sohar - Falaj Al Qabail' : value.trim();
    notifyListeners();
  }

  void setSelectedBranch(String branch) {
    selectedBranch = branch;
    notifyListeners();
  }

  void setRecipientName(String value) {
    recipientName = value.trim().isEmpty ? 'Customer' : value.trim();
    notifyListeners();
  }

  void setContentsSummary(String value) {
    contentsSummary = value.trim().isEmpty ? 'Parcel box' : value.trim();
    notifyListeners();
  }

  void setSortMode(QuoteSortMode mode) {
    sortMode = mode;
    notifyListeners();
  }

  void setBranchPickup(bool value) {
    branchPickup = value;
    notifyListeners();
  }

  void addOrder() {
    orderCount += 1;
    notifyListeners();
  }

  void removeOrder() {
    if (orderCount > 1) {
      orderCount -= 1;
      notifyListeners();
    }
  }

  Future<void> refreshQuotes() async {
    isLoading = true;
    notifyListeners();
    try {
      await _apiClient.postJson(
        ApiEndpoints.quotes,
        data: <String, dynamic>{
          'from': pickupAddress,
          'to': destinationAddress,
          'branch': selectedBranch,
          'branch_pickup': branchPickup,
          'orders': orderCount,
          'sort': sortMode.name,
        },
      );
    } catch (_) {
      // Keep local quote calculation in demo/offline mode.
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String confirmShipment() {
    final QuoteOption top = quotes.first;
    final int suffix = DateTime.now().millisecondsSinceEpoch % 9000 + 1000;
    final String tracking = 'MSR-2612-$suffix';
    lastConfirmedMessage =
        '$tracking queued ($orderCount order${orderCount == 1 ? '' : 's'} · ${top.carrier} · ${top.priceOmr.toStringAsFixed(3)} OMR)';
    notifyListeners();
    return tracking;
  }
}