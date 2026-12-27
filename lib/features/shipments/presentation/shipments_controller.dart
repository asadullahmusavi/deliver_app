import '../../../core/utils/load_state.dart';
import '../domain/shipment_entity.dart';
import '../data/shipments_repository_impl.dart';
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
  int? _cursor;
  DateTime? lastUpdated;
  Map<String, int>? totals;
  bool get hasMore => _cursor != null;

  Future<List<ShipmentEntity>> _fetch([int? before]) async {
    final repository = _repository;
    if (repository is! ShipmentsRepositoryImpl) {
      final items = await repository.fetchShipments();
      lastUpdated = DateTime.now();
      return items;
    }
    final batch = await repository.page(before);
    _cursor = batch.cursor;
    totals = batch.totals;
    if (before == null) {
      lastUpdated = DateTime.now();
      return batch.items;
    }
    final rows = <String, ShipmentEntity>{
      for (final row in data ?? const <ShipmentEntity>[]) row.trackingNumber: row,
      for (final row in batch.items) row.trackingNumber: row,
    };
    return rows.values.toList();
  }

  Future<void> loadMore() async {
    if (busy || !hasMore || _disposed) return;
    await run(() => _fetch(_cursor), keepData: true);
    if (_reload && !_disposed) await loadShipments();
  }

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
      await run(() => _fetch(), keepData: true);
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
