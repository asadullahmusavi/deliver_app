import '../../../core/utils/formatters.dart';
import '../domain/shipment_entity.dart';

class ShipmentDto {
  const ShipmentDto._();

  static List<ShipmentEvent>? _history(Object? value) {
    if (value is! List) return null;
    return [
      for (final event in value.whereType<Map<String, dynamic>>())
        if (event['status_key'] is String)
          ShipmentEvent(
            (event['status_key'] as String).trim().toLowerCase(),
            DateTime.tryParse('${event['occurred_at']}')?.toLocal(),
          ),
    ];
  }

  static ShipmentEntity fromJson(Map<String, dynamic> json) {
    final String rawDirection =
        (json['direction'] ?? 'sent').toString().toLowerCase();
    final ShipmentDirection direction = rawDirection == 'received'
        ? ShipmentDirection.received
        : ShipmentDirection.sent;

    final paid = json['paid_by_sender'];
    final price = double.tryParse('${json['price_omr'] ?? json['price']}');
    final status = (json['status_key'] ?? json['status'] ?? 'unknown')
        .toString()
        .trim()
        .toLowerCase();
    return ShipmentEntity(
      trackingNumber: (json['tracking_number'] ?? json['id'] ?? '').toString(),
      direction: direction,
      history: _history(json['history']),
      canCancel: json['can_cancel'] == true,
      statusKey: status,
      stepIndex: AppFormatters.parseInt(
        json['step_index'],
        fallback: ShipmentEntity.steps.indexOf(status),
      ).clamp(-1, ShipmentEntity.steps.length - 1).toInt(),
      fromCity: (json['from_city'] ?? json['origin'] ?? '').toString().trim(),
      toCity: (json['to_city'] ?? json['destination'] ?? '').toString().trim(),
      carrier: (json['carrier'] ?? '').toString().trim(),
      priceOmr: price != null && price.isFinite && price >= 0 ? price : null,
      createdAt: DateTime.tryParse('${json['created_at']}')?.toLocal(),
      dateLabel: (json['date_label'] ?? json['created_at'] ?? '').toString(),
      recipient: (json['recipient'] ?? '').toString(),
      contents: (json['contents'] ?? '').toString(),
      pickupBranch: (json['pickup_branch'] ?? json['branch'] ?? '').toString(),
      deliveryMethod: json['delivery_method']?.toString(),
      paidBySender: paid == true || paid == 1 || paid == '1' || paid == 'true',
    );
  }
}
