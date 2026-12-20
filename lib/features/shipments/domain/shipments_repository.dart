import '../domain/shipment_entity.dart';

abstract class ShipmentsRepository {
  Future<List<ShipmentEntity>> fetchShipments();
  Future<ShipmentEntity?> trackShipment(String trackingNumber);
}