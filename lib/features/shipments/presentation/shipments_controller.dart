import '../../../core/utils/load_state.dart';
import '../domain/shipment_entity.dart';
import '../domain/shipments_repository.dart';

enum ShipmentTabFilter {
  all,
  sent,
  received,
  inProgress;

  List<ShipmentEntity> apply(List<ShipmentEntity> items) => switch (this) {
        ShipmentTabFilter.all => items,
        ShipmentTabFilter.sent =>
          items.where((e) => e.direction == ShipmentDirection.sent).toList(),
        ShipmentTabFilter.received => items
            .where((e) => e.direction == ShipmentDirection.received)
            .toList(),
        ShipmentTabFilter.inProgress =>
          items.where((e) => e.isInProgress).toList(),
      };
}

class ShipmentsController extends LoadState<List<ShipmentEntity>> {
  ShipmentsController(this._repository);

  final ShipmentsRepository _repository;
  final tracking = LoadState<ShipmentEntity?>();
  ShipmentTabFilter activeTab = ShipmentTabFilter.all;

  ObservableShipmentsRepository? _updates;
  bool _reload = false;
  bool _disposed = false;

  Future<void> loadShipments() async {
    if (_disposed) return;
    // Tracking-only controllers never load a list and need no subscription.
    if (_updates == null && _repository is ObservableShipmentsRepository) {
      _updates = _repository;
      _updates!.addListener(loadShipments);
    }
    if (busy) {
      // A cancellation may have completed after the current request started.
      _reload = true;
      return;
    }
    do {
      _reload = false;
      await run(_repository.fetchShipments);
    } while (_reload && !_disposed);
  }

  Future<void> track(String code) =>
      tracking.run(() => _repository.trackShipment(code.trim()));

  List<ShipmentEntity> get filteredItems =>
      activeTab.apply(data ?? const <ShipmentEntity>[]);

  void setTab(ShipmentTabFilter tab) {
    activeTab = tab;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _updates?.removeListener(loadShipments);
    tracking.dispose();
    super.dispose();
  }
}
