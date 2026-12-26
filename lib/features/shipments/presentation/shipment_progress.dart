import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../domain/shipment_entity.dart';

const _connector = Color(0xFF68C7A4);
const _green = Color(0xFF05764E);

// A recorded exception is never rendered as a successful milestone.
(Color, IconData) _marker(String status) => switch (status) {
      'failed' || 'cancelled' || 'canceled' => (
          const Color(0xFFB93939),
          Icons.close_rounded
        ),
      'returned' => (const Color(0xFFA8540A), Icons.undo_rounded),
      'future_delivery' || 'customer_not_answer' || 'change_location' => (
          const Color(0xFFA8540A),
          Icons.schedule_rounded
        ),
      'created' ||
      'picked_up' ||
      'assigned_to_driver' ||
      'in_transit' ||
      'out_for_delivery' ||
      'ready_at_branch' ||
      'delivered' =>
        (_green, Icons.check_rounded),
      _ when AppConstants.shipmentSteps.contains(status) => (
          _green,
          Icons.check_rounded
        ),
      _ => (PortalStyle.muted, Icons.help_outline_rounded),
    };

class ShipmentStatusBadge extends StatelessWidget {
  const ShipmentStatusBadge(this.status, this.loc, {super.key});
  final String status;
  final AppLocaleController loc;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = _marker(status);
    return Semantics(
      label: loc.tr('current_status'),
      child: DecoratedBox(
        decoration: BoxDecoration(
            color: color.withValues(alpha: .09),
            borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(
                icon == Icons.check_rounded && status != 'delivered'
                    ? Icons.local_shipping_outlined
                    : icon,
                size: 16,
                color: color),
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

/// Live history follows the API's newest-first order. Only offline previews
/// have a predetermined route with future steps.
class ShipmentProgress extends StatelessWidget {
  const ShipmentProgress(this.shipment, this.loc, {super.key});

  final ShipmentEntity shipment;
  final AppLocaleController loc;

  @override
  Widget build(BuildContext context) {
    final samples = shipment.isSample && shipment.history == null;
    final events = shipment.history ??
        (samples
            ? [
                for (final step in AppConstants.shipmentSteps)
                  ShipmentEvent(step, null)
              ]
            : const <ShipmentEvent>[]);
    if (events.isEmpty) return Text(loc.tr('shipment_history_empty'));
    final dates = MaterialLocalizations.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final (i, event) in events.indexed)
        _Milestone(
          title: loc.tr(event.statusKey),
          status: event.statusKey,
          date: event.occurredAt == null
              ? null
              : '${dates.formatShortDate(event.occurredAt!)} · ${dates.formatTimeOfDay(TimeOfDay.fromDateTime(event.occurredAt!))}',
          latest: samples ? i == shipment.stepIndex : i == 0,
          future: samples && i > shipment.stepIndex,
          first: i == 0,
          connect: i < events.length - 1,
          upcoming: samples && i >= shipment.stepIndex,
        ),
    ]);
  }
}

class _Milestone extends StatelessWidget {
  const _Milestone(
      {required this.title,
      required this.status,
      required this.date,
      required this.latest,
      required this.future,
      required this.first,
      required this.connect,
      required this.upcoming});

  final String title, status;
  final String? date;
  final bool latest, future, first, connect, upcoming;

  @override
  Widget build(BuildContext context) {
    final (tone, icon) = _marker(status);
    final color = future ? PortalStyle.muted : tone;
    return MergeSemantics(
      child: Stack(children: [
        if (!first)
          PositionedDirectional(
            start: 15,
            top: 0,
            height: 16,
            width: 2,
            child: ColoredBox(color: future ? PortalStyle.line : _connector),
          ),
        if (connect)
          PositionedDirectional(
              start: 15,
              top: 16,
              bottom: 0,
              width: 2,
              child:
                  ColoredBox(color: upcoming ? PortalStyle.line : _connector)),
        PositionedDirectional(
          start: 0,
          top: 0,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    latest ? color.withValues(alpha: .14) : Colors.transparent),
            alignment: Alignment.center,
            child: Container(
              width: latest ? 24 : 20,
              height: latest ? 24 : 20,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: future ? Colors.white : color,
                  border: future
                      ? Border.all(color: PortalStyle.line, width: 2)
                      : null),
              child: future
                  ? null
                  : Icon(icon, size: latest ? 18 : 15, color: Colors.white),
            ),
          ),
        ),
        Padding(
          padding:
              EdgeInsetsDirectional.only(start: 44, bottom: connect ? 12 : 0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 32),
            child: LayoutBuilder(builder: (context, box) {
              final heading = Text(title,
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: latest ? FontWeight.w800 : FontWeight.w600,
                      color: latest || future ? color : PortalStyle.ink));
              final stamp = date == null
                  ? null
                  : Text(date!,
                      style: const TextStyle(
                          fontSize: 12.5, color: PortalStyle.muted));
              if (stamp != null &&
                  box.maxWidth < MediaQuery.textScalerOf(context).scale(355)) {
                return Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [heading, stamp]));
              }
              return Row(children: [
                Expanded(child: heading),
                if (stamp != null) ...[
                  const SizedBox(width: 8),
                  Expanded(
                      child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: stamp))
                ]
              ]);
            }),
          ),
        ),
      ]),
    );
  }
}
