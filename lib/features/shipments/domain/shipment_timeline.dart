import 'shipment_entity.dart';

/// Events before [currentIndex] are recorded, later ones are projections.
/// A projection never supplies a date or counts as a completed event.
class ShipmentTimeline {
  const ShipmentTimeline._(this.events, this.currentIndex);

  final List<ShipmentEvent> events;
  final int currentIndex;

  static const _homeSteps = [
    'created',
    'assigned_to_driver',
    'picked_up',
    'in_transit',
    'out_for_delivery',
    'driver_delivered',
    'delivered',
  ];

  static const _transitUpdates = {
    'out_for_delivery',
    'customer_not_answer',
    'future_delivery',
    'change_location',
  };

  factory ShipmentTimeline.forShipment(ShipmentEntity shipment) {
    final history = shipment.history;
    if (shipment.isSample && history == null && shipment.stepIndex >= 0) {
      return ShipmentTimeline._([
        for (final status in ShipmentEntity.steps) ShipmentEvent(status, null),
      ], shipment.stepIndex);
    }
    if (history == null || history.isEmpty) {
      return const ShipmentTimeline._([], -1);
    }

    // Masar returns newest first, including an ID tie-breaker. Preserve
    // repeated attempts and the order of updates with identical timestamps.
    final events = history.reversed.toList();
    final status = shipment.statusKey;
    final latest = events.last.statusKey;
    final detailedTransit =
        status == 'in_transit' && _transitUpdates.contains(latest);
    if (latest != status && !detailedTransit) {
      // A summary can change before the matching history entry arrives.
      events.add(ShipmentEvent(status, null));
    }
    final current = events.length - 1;
    if (!shipment.isInProgress) return ShipmentTimeline._(events, current);

    // Masar distinguishes a physical handover from the staff confirmation.
    // Prefer the booked method over guessing from the dispatch branch.
    if (shipment.deliveryMethod == 'home_delivery' ||
        shipment.deliveryMethod == 'branch_pickup' ||
        status == 'driver_delivered') {
      final steps = shipment.deliveryMethod == 'branch_pickup'
          ? const [
              'created',
              'assigned_to_driver',
              'picked_up',
              'in_transit',
              'ready_at_branch',
              'delivered'
            ]
          : _homeSteps;
      final index = steps.indexOf(events[current].statusKey);
      if (index >= 0) {
        for (final next in steps.skip(index + 1)) {
          events.add(ShipmentEvent(next, null));
        }
      }
      return ShipmentTimeline._(events, current);
    }

    // An assignment does not prove that the parcel was collected.
    final stage = switch (status) {
      'assigned_to_driver' => 'created',
      _ when _transitUpdates.contains(status) => 'in_transit',
      _ => status,
    };
    final index = ShipmentEntity.steps.indexOf(stage);
    if (index < 0) return ShipmentTimeline._(events, current);
    final recorded = events.map((event) => event.statusKey).toSet();
    for (final next in ShipmentEntity.steps.skip(index + 1)) {
      if (recorded.contains(next)) continue;
      if (next == 'ready_at_branch' &&
          (shipment.pickupBranch.trim().isEmpty ||
              events[current].statusKey == 'out_for_delivery')) {
        continue;
      }
      events.add(ShipmentEvent(next, null));
    }
    return ShipmentTimeline._(events, current);
  }
}
