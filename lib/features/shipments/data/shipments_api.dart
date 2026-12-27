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

  Future<List<ShipmentEntity>> fetchShipments() async => (await page()).items;

  Future<({List<ShipmentEntity> items, int? cursor, Map<String, int>? totals})>
      page([int? before]) async {
    final json = await _apiClient.getJson(ApiEndpoints.shipments,
        queryParameters: {'limit': 40, if (before != null) 'before': before});
    final next = json['next_before'] as int?;
    if (next != null && (next <= 0 || before != null && next >= before)) {
      throw const FormatException('Invalid shipment page');
    }
    return (
      items: responseList(json, 'shipments').map(_parse).toList(),
      cursor: next,
      totals: (json['totals'] as Map<String, dynamic>?)?.cast<String, int>(),
    );
  }

  Future<void> cancelShipment(String trackingNumber) async {
    final result =
        await _apiClient.postJson(ApiEndpoints.cancelShipment(trackingNumber));
    if (result['status'] != 'cancelled') {
      throw const FormatException('Unrecognized cancellation receipt');
    }
  }

  Future<ShipmentEntity?> trackShipment(String trackingNumber) async {
    final code = trackingNumber.trim().toUpperCase();
    if (code.isEmpty) return null;
    try {
      final json = await _apiClient.getJson(
        ApiEndpoints.trackShipment,
        queryParameters: {'tracking_number': code, 'history': 1},
      );
      final Object? item;
      if (json.containsKey('tracking_number')) {
        item = json;
      } else if (json.containsKey('shipment')) {
        item = json['shipment'];
      } else if (json.containsKey('data')) {
        item = json['data'];
      } else {
        throw const AppException(message: 'Invalid tracking response');
      }
      if (item == null) return null;
      // A database row ID cannot stand in for the requested tracking number.
      final actual =
          item is Map<String, dynamic> ? item['tracking_number'] : null;
      if (actual is! String || actual.trim().toUpperCase() != code) {
        throw const AppException(message: 'Invalid tracking response');
      }
      return _parse(item);
    } on AppException catch (error) {
      if (error.statusCode == 404) return null;
      rethrow;
    }
  }
}
