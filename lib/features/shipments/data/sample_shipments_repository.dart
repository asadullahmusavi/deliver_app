import '../domain/shipment_entity.dart';
import '../domain/shipments_repository.dart';

/// Local examples cannot be appended to account data by a failed API request.
class SampleShipmentsRepository implements ShipmentsRepository {
  const SampleShipmentsRepository();

  static const List<ShipmentEntity> samples = <ShipmentEntity>[
    ShipmentEntity(
      trackingNumber: 'MSR-2612-4710',
      isSample: true,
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
      isSample: true,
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
      isSample: true,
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
  Future<List<ShipmentEntity>> fetchShipments() async => samples;

  @override
  Future<ShipmentEntity?> trackShipment(String trackingNumber) async {
    String normalize(String value) =>
        value.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
    final code = normalize(trackingNumber);
    if (code.isEmpty) return null;
    for (final item in samples) {
      if (normalize(item.trackingNumber) == code) return item;
    }
    return null;
  }
}
