import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../domain/shipment_entity.dart';
import '../domain/shipment_timeline.dart';

const _blue = Color(0xFF3B82F6);
const _pending = Color(0xFFD1D5DB);
const _muted = Color(0xFF697386);

String _label(String status) => switch (status) {
      'created' => 'step_created',
      'picked_up' => 'step_picked_up',
      'in_transit' => 'step_in_transit',
      'ready_at_branch' => 'step_arrived_branch',
      'delivered' => 'step_delivered',
      _ => status,
    };

(Color, IconData) _badge(String status) => switch (status) {
      'failed' || 'cancelled' || 'canceled' => (
          const Color(0xFFB93939),
          Icons.close_rounded
        ),
      'returned' => (const Color(0xFFA8540A), Icons.undo_rounded),
      'future_delivery' || 'customer_not_answer' || 'change_location' => (
          const Color(0xFFA8540A),
          Icons.schedule_rounded
        ),
      'unknown' => (PortalStyle.muted, Icons.help_outline_rounded),
      'delivered' => (const Color(0xFF05764E), Icons.check_rounded),
      _ => (PortalStyle.blue, Icons.local_shipping_outlined),
    };

class ShipmentStatusBadge extends StatelessWidget {
  const ShipmentStatusBadge(this.status, this.loc, {super.key});
  final String status;
  final AppLocaleController loc;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = _badge(status);
    return Semantics(
      label: loc.tr('current_status'),
      child: DecoratedBox(
        decoration: BoxDecoration(
            color: color.withValues(alpha: .09),
            borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 5),
            Flexible(
                child: Text(loc.tr(status),
                    style: TextStyle(
                        color: color,
                        fontSize: 13,
                        fontWeight: FontWeight.w800))),
          ]),
        ),
      ),
    );
  }
}

class ShipmentProgress extends StatelessWidget {
  const ShipmentProgress(this.shipment, this.loc,
      {this.showTimes = false, super.key});

  final ShipmentEntity shipment;
  final AppLocaleController loc;
  final bool showTimes;

  @override
  Widget build(BuildContext context) {
    final timeline = ShipmentTimeline.forShipment(shipment);
    if (timeline.events.isEmpty) return Text(loc.tr('shipment_history_empty'));
    final dates = MaterialLocalizations.of(context);
    String stamp(DateTime at) => '${dates.formatShortDate(at)} · '
        '${dates.formatTimeOfDay(TimeOfDay.fromDateTime(at))}';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (i, event) in timeline.events.indexed)
        _Milestone(
          title: loc.tr(_label(event.statusKey)),
          currentLabel:
              i == timeline.currentIndex ? loc.tr('current_status') : null,
          upcoming: i > timeline.currentIndex,
          stageLabel: loc.tr(i > timeline.currentIndex
              ? 'shipment_upcoming'
              : 'shipment_completed'),
          date: showTimes && event.occurredAt != null
              ? stamp(event.occurredAt!)
              : null,
          first: i == 0,
          last: i == timeline.events.length - 1,
        ),
    ]);
  }
}

class _Milestone extends StatelessWidget {
  const _Milestone({
    required this.title,
    required this.currentLabel,
    required this.upcoming,
    required this.stageLabel,
    required this.date,
    required this.first,
    required this.last,
  });

  final String title, stageLabel;
  final String? currentLabel, date;
  final bool upcoming, first, last;

  @override
  Widget build(BuildContext context) {
    final current = currentLabel != null;
    final center = MediaQuery.textScalerOf(context).scale(16) * .7;
    const subtitle = TextStyle(fontSize: 14, height: 1.4, color: _muted);
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: [title, currentLabel ?? stageLabel, if (date != null) date]
          .join(', '),
      child: Stack(children: [
        // Each row stretches to its wrapped text, keeping the rule continuous.
        if (!first || !last)
          PositionedDirectional(
            start: 11,
            top: first ? center : 0,
            bottom: last ? null : 0,
            height: last ? center : null,
            width: 2,
            child: const ColoredBox(color: Color(0xFFE5E7EB)),
          ),
        PositionedDirectional(
          start: 2,
          top: center - 10,
          child: Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
                color: Colors.white, shape: BoxShape.circle),
            child: Container(
              width: current ? 14 : 12,
              height: current ? 14 : 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: current
                    ? Colors.white
                    : upcoming
                        ? _pending
                        : _blue,
                border: current ? Border.all(color: _blue, width: 3) : null,
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsetsDirectional.only(start: 28, bottom: last ? 0 : 16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: TextStyle(
                    fontSize: 16,
                    height: 1.4,
                    fontWeight: FontWeight.w400,
                    color: upcoming ? _muted : PortalStyle.ink)),
            if (currentLabel != null) Text(currentLabel!, style: subtitle),
            if (date != null) Text(date!, style: subtitle),
          ]),
        ),
      ]),
    );
  }
}
