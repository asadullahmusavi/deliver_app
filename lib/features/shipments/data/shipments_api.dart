import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import 'shipment_dto.dart';
import '../domain/shipment_entity.dart';

class ShipmentsApi {
  ShipmentsApi(this._apiClient);

  final ApiClient _apiClient;

  Future<List<ShipmentEntity>> fetchShipments() async {
    final Map<String, dynamic> response =
        await _apiClient.getJson(ApiEndpoints.shipments);
    final Object? items = response['items'] ?? response['data'];
    if (items is! List<dynamic>) {
      return const <ShipmentEntity>[];
    }
    return items
        .whereType<Map<String, dynamic>>()
        .map(ShipmentDto.fromJson)
        .toList();
  }

  Future<ShipmentEntity?> trackShipment(String trackingNumber) async {
    final Map<String, dynamic> response = await _apiClient.getJson(
      ApiEndpoints.trackShipment,
      queryParameters: <String, dynamic>{'tracking_number': trackingNumber},
    );
    final Object? item = response['shipment'] ?? response['data'];
    if (item is Map<String, dynamic>) {
      return ShipmentDto.fromJson(item);
    }
    return null;
  }
}