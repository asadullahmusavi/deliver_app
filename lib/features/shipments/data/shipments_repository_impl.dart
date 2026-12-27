import '../domain/shipment_entity.dart';
import '../domain/shipments_repository.dart';
import 'shipments_api.dart';

class ShipmentsRepositoryImpl extends ObservableShipmentsRepository {
  ShipmentsRepositoryImpl(this._api);

  final ShipmentsApi _api;

  @override
  Future<List<ShipmentEntity>> fetchShipments() => _api.fetchShipments();

  @override
  Future<ShipmentEntity?> trackShipment(String trackingNumber) async {
    final code = trackingNumber.trim().toUpperCase();
    if (code.isEmpty) return null;
    return _api.trackShipment(code);
  }
}
