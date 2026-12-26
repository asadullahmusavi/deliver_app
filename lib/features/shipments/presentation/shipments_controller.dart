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
        ShipmentTabFilter.sent => items
            .where((e) => e.direction == ShipmentDirection.sent)
            .toList(),
        ShipmentTabFilter.received => items
            .where((e) => e.direction == ShipmentDirection.received)
            .toList(),
        ShipmentTabFilter.inProgress => items.where((e) => e.isInProgress).toList(),
      };
}

class ShipmentsController extends LoadState<List<ShipmentEntity>> {
  ShipmentsController(this._repository);

  final ShipmentsRepository _repository;
  final tracking = LoadState<ShipmentEntity?>();
  ShipmentTabFilter activeTab = ShipmentTabFilter.all;

  Future<void> loadShipments() => run(_repository.fetchShipments);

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
    tracking.dispose();
    super.dispose();
  }
}
