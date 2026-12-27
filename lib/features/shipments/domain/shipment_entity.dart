enum ShipmentDirection {
  sent,
  received,
}

class ShipmentEvent {
  const ShipmentEvent(this.statusKey, this.occurredAt);
  final String statusKey;
  final DateTime? occurredAt;
}

class ShipmentEntity {
  const ShipmentEntity({
    required this.trackingNumber,
    required this.direction,
    required this.statusKey,
    required this.stepIndex,
    required this.fromCity,
    required this.toCity,
    required this.carrier,
    required this.priceOmr,
    required this.dateLabel,
    required this.recipient,
    required this.contents,
    required this.pickupBranch,
    this.createdAt,
    this.deliveryMethod,
    this.paidBySender = true,
    this.isSample = false,
    this.history,
    this.canCancel = false,
  });

  final String trackingNumber;
  final ShipmentDirection direction;
  final String statusKey;
  final int stepIndex;
  final String fromCity;
  final String toCity;
  final String carrier;
  final double? priceOmr;
  final String dateLabel;
  final DateTime? createdAt;
  final String recipient;
  final String contents;
  final String pickupBranch;
  final String? deliveryMethod;
  final bool paidBySender;
  final bool isSample;
  final bool canCancel;

  // Null on a list entry. An empty list means tracking returned no recorded updates.
  final List<ShipmentEvent>? history;

  static const steps = [
    'created',
    'picked_up',
    'in_transit',
    'ready_at_branch',
    'delivered',
  ];

  static const _inactiveStatuses = {
    'delivered',
    'cancelled',
    'canceled',
    'returned',
    'failed',
    'unknown',
  };

  ShipmentEntity asCancelled() => ShipmentEntity(
    trackingNumber: trackingNumber, direction: direction, statusKey: 'cancelled',
    stepIndex: -1, fromCity: fromCity, toCity: toCity, carrier: carrier,
    priceOmr: priceOmr, dateLabel: dateLabel, createdAt: createdAt,
    recipient: recipient, contents: contents, pickupBranch: pickupBranch,
    deliveryMethod: deliveryMethod, paidBySender: paidBySender, isSample: isSample,
  );

  bool get isInProgress => !_inactiveStatuses.contains(statusKey);
}
