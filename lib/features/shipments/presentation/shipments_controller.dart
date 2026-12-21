import '../../../core/utils/load_state.dart';
import '../domain/shipment_entity.dart';
import '../domain/shipments_repository.dart';

enum ShipmentTabFilter { all, sent, received, inProgress }

class ShipmentsController extends LoadState<List<ShipmentEntity>> {
  ShipmentsController(this._repository);

  final ShipmentsRepository _repository;
  final tracking = LoadState<ShipmentEntity?>();
  ShipmentTabFilter activeTab = ShipmentTabFilter.all;

  Future<void> loadShipments() => run(_repository.fetchShipments);

  Future<void> track(String code) =>
      tracking.run(() => _repository.trackShipment(code.trim()));

  List<ShipmentEntity> get filteredItems {
    final items = data ?? const <ShipmentEntity>[];
    switch (activeTab) {
      case ShipmentTabFilter.all:
        return items;
      case ShipmentTabFilter.sent:
        return items.where((e) => e.direction == ShipmentDirection.sent).toList();
      case ShipmentTabFilter.received:
        return items.where((e) => e.direction == ShipmentDirection.received).toList();
      case ShipmentTabFilter.inProgress:
        return items.where((e) => e.isInProgress).toList();
    }
  }

  void setTab(ShipmentTabFilter tab) {
    activeTab = tab;
    notifyListeners();
  }

  @override
  void dispose() {
    tracking.dispose();
    super.dispose();
  }
}
