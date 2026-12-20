import '../../../core/utils/formatters.dart';
import '../domain/shipment_entity.dart';

class ShipmentDto {
  const ShipmentDto._();

  static ShipmentEntity fromJson(Map<String, dynamic> json) {
    final String rawDirection =
        (json['direction'] ?? 'sent').toString().toLowerCase();
    final ShipmentDirection direction = rawDirection == 'received'
        ? ShipmentDirection.received
        : ShipmentDirection.sent;

    return ShipmentEntity(
      trackingNumber: (json['tracking_number'] ?? json['id'] ?? '').toString(),
      direction: direction,
      statusKey: (json['status_key'] ?? json['status'] ?? 'in_transit').toString(),
      stepIndex: AppFormatters.parseInt(json['step_index'], fallback: 2),
      fromCity: (json['from_city'] ?? json['origin'] ?? '').toString(),
      toCity: (json['to_city'] ?? json['destination'] ?? '').toString(),
      carrier: (json['carrier'] ?? 'Masar').toString(),
      priceOmr: AppFormatters.parseDouble(json['price_omr'] ?? json['price']),
      dateLabel: (json['date_label'] ?? json['created_at'] ?? '').toString(),
      recipient: (json['recipient'] ?? '').toString(),
      contents: (json['contents'] ?? '').toString(),
      pickupBranch: (json['pickup_branch'] ?? json['branch'] ?? '').toString(),
      paidBySender: json['paid_by_sender'] as bool? ?? true,
    );
  }
}