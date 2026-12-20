import 'package:flutter/foundation.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/error/app_exception.dart';
import '../domain/shipment_entity.dart';
import '../domain/shipments_repository.dart';

enum ShipmentTabFilter {
  all,
  sent,
  received,
  inProgress,
}

class ShipmentsController extends ChangeNotifier {
  ShipmentsController(this._repository);

  final ShipmentsRepository _repository;

  List<ShipmentEntity> _items = const <ShipmentEntity>[];
  ShipmentTabFilter _activeTab = ShipmentTabFilter.all;
  ShipmentEntity? _trackedResult;
  bool _isLoading = false;
  bool _isTracking = false;
  int _points = 70;
  String? _errorMessage;

  List<ShipmentEntity> get items => _items;
  ShipmentTabFilter get activeTab => _activeTab;
  ShipmentEntity? get trackedResult => _trackedResult;
  bool get isLoading => _isLoading;
  bool get isTracking => _isTracking;
  int get points => _points;
  String? get errorMessage => _errorMessage;

  int get shipmentsUntilFree {
    final int remaining = AppConstants.rewardsGoalShipments - (_items.length % AppConstants.rewardsGoalShipments);
    return remaining == 0 ? AppConstants.rewardsGoalShipments : remaining;
  }

  List<ShipmentEntity> get filteredItems {
    switch (_activeTab) {
      case ShipmentTabFilter.all:
        return _items;
      case ShipmentTabFilter.sent:
        return _items
            .where((ShipmentEntity e) => e.direction == ShipmentDirection.sent)
            .toList();
      case ShipmentTabFilter.received:
        return _items
            .where((ShipmentEntity e) => e.direction == ShipmentDirection.received)
            .toList();
      case ShipmentTabFilter.inProgress:
        return _items.where((ShipmentEntity e) => e.isInProgress).toList();
    }
  }

  void setTab(ShipmentTabFilter tab) {
    _activeTab = tab;
    notifyListeners();
  }

  void addInviteBonus() {
    _points += AppConstants.pointsPerInvite;
    notifyListeners();
  }

  Future<void> loadShipments() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _items = await _repository.fetchShipments();
    } on AppException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> track(String trackingNumber) async {
    _isTracking = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _trackedResult = await _repository.trackShipment(trackingNumber);
    } on AppException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isTracking = false;
      notifyListeners();
    }
  }
}