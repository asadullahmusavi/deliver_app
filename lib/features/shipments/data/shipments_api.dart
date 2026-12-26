import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/response_list.dart';
import '../domain/shipment_entity.dart';
import 'shipment_dto.dart';

class ShipmentsApi {
  ShipmentsApi(this._apiClient);
  final ApiClient _apiClient;

  ShipmentEntity _parse(dynamic item) {
    if (item is Map<String, dynamic>) {
      final entity = ShipmentDto.fromJson(item);
      if (entity.trackingNumber.trim().isNotEmpty) return entity;
    }
    throw const AppException(message: 'Invalid shipment');
  }

  Future<List<ShipmentEntity>> fetchShipments() async {
    final json = await _apiClient.getJson(ApiEndpoints.shipments);
    return responseList(json, 'shipments').map(_parse).toList();
  }

  Future<void> cancelShipment(String trackingNumber) async {
    final result =
        await _apiClient.postJson(ApiEndpoints.cancelShipment(trackingNumber));
    if (result['status'] != 'cancelled') {
      throw const FormatException('Unrecognized cancellation receipt');
    }
  }

  Future<ShipmentEntity?> trackShipment(String trackingNumber) async {
    try {
      final json = await _apiClient.getJson(
        ApiEndpoints.trackShipment,
        queryParameters: {'tracking_number': trackingNumber, 'history': 1},
      );
      if (json.containsKey('tracking_number')) return _parse(json);
      if (!json.containsKey('shipment') && !json.containsKey('data')) {
        throw const AppException(message: 'Invalid tracking response');
      }
      final item = json['shipment'] ?? json['data'];
      return item == null ? null : _parse(item);
    } on AppException catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }
}
