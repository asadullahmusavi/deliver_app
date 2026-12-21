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

    final paid = json['paid_by_sender'];
    final status = (json['status_key'] ?? json['status'] ?? 'unknown')
        .toString().trim().toLowerCase();
    const steps = {
      'created': 0,
      'picked_up': 1,
      'in_transit': 2,
      'ready_at_branch': 3,
      'delivered': 4,
    };
    return ShipmentEntity(
      trackingNumber: (json['tracking_number'] ?? json['id'] ?? '').toString(),
      direction: direction,
      statusKey: status,
      stepIndex: AppFormatters.parseInt(
        json['step_index'],
        fallback: steps[status] ?? -1,
      ).clamp(-1, 4).toInt(),
      fromCity: (json['from_city'] ?? json['origin'] ?? '').toString(),
      toCity: (json['to_city'] ?? json['destination'] ?? '').toString(),
      carrier: (json['carrier'] ?? 'Masar').toString(),
      priceOmr: AppFormatters.parseDouble(json['price_omr'] ?? json['price']),
      dateLabel: (json['date_label'] ?? json['created_at'] ?? '').toString(),
      recipient: (json['recipient'] ?? '').toString(),
      contents: (json['contents'] ?? '').toString(),
      pickupBranch: (json['pickup_branch'] ?? json['branch'] ?? '').toString(),
      paidBySender: paid == true || paid == 1 || paid == '1' || paid == 'true',
    );
  }
}
