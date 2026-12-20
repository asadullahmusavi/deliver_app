import '../../../core/config/env.dart';
import '../../../core/error/app_exception.dart';
import '../domain/shipment_entity.dart';
import '../domain/shipments_repository.dart';
import 'shipments_api.dart';

class ShipmentsRepositoryImpl implements ShipmentsRepository {
  ShipmentsRepositoryImpl(this._api);

  final ShipmentsApi _api;

  static const List<ShipmentEntity> _demoShipments = <ShipmentEntity>[
    ShipmentEntity(
      trackingNumber: 'MSR-2612-4710',
      direction: ShipmentDirection.sent,
      statusKey: 'in_transit',
      stepIndex: 2,
      fromCity: 'Muscat - Al Khuwair',
      toCity: 'Sohar - Falaj Al Qabail',
      carrier: 'Genakom',
      priceOmr: 2.250,
      dateLabel: '20 Dec 2026',
      recipient: 'Tariq Al Hinai',
      contents: 'Electronics accessories',
      pickupBranch: 'Sohar Main Hub',
    ),
    ShipmentEntity(
      trackingNumber: 'MSR-2612-4688',
      direction: ShipmentDirection.received,
      statusKey: 'ready_at_branch',
      stepIndex: 3,
      fromCity: 'Salalah - Al Saadah',
      toCity: 'Muscat - Ruwi',
      carrier: 'Asyad',
      priceOmr: 2.800,
      dateLabel: '18 Dec 2026',
      recipient: 'Nadia Al Lawati',
      contents: 'Document parcel',
      pickupBranch: 'Ruwi Branch',
      paidBySender: false,
    ),
    ShipmentEntity(
      trackingNumber: 'MSR-2612-4592',
      direction: ShipmentDirection.sent,
      statusKey: 'delivered',
      stepIndex: 4,
      fromCity: 'Nizwa - Firq',
      toCity: 'Sur - Al Ayjah',
      carrier: 'Wasalli',
      priceOmr: 1.950,
      dateLabel: '15 Dec 2026',
      recipient: 'Salim Al Rashdi',
      contents: 'Retail sample box',
      pickupBranch: 'Sur Center',
    ),
  ];

  @override
  Future<List<ShipmentEntity>> fetchShipments() async {
    try {
      final List<ShipmentEntity> remote = await _api.fetchShipments();
      if (remote.isNotEmpty) {
        return remote;
      }
      return AppEnv.useDemoFallback ? _demoShipments : const <ShipmentEntity>[];
    } on AppException {
      if (!AppEnv.useDemoFallback) {
        rethrow;
      }
      return _demoShipments;
    }
  }

  @override
  Future<ShipmentEntity?> trackShipment(String trackingNumber) async {
    final String normalized = trackingNumber.trim().toUpperCase();
    if (normalized.isEmpty) {
      return null;
    }
    try {
      final ShipmentEntity? remote = await _api.trackShipment(normalized);
      if (remote != null) {
        return remote;
      }
    } on AppException {
      if (!AppEnv.useDemoFallback) {
        rethrow;
      }
    }

    if (!AppEnv.useDemoFallback) {
      return null;
    }

    for (final ShipmentEntity item in _demoShipments) {
      if (item.trackingNumber.toUpperCase() == normalized) {
        return item;
      }
    }
    return null;
  }
}