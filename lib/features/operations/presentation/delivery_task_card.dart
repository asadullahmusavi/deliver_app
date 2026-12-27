import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../../shipments/presentation/shipment_progress.dart';
import '../data/delivery.dart';

String _action(DeliveryTask task) =>
    task.atBranch && task.staffConfirmation ? 'branch_handover' : task.next;

Widget _cod(String value, AppLocaleController loc) => Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: PortalStyle.gold.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 8,
        children: [
          Text(loc.tr('service_cod')),
          Text('$value OMR',
              textDirection: TextDirection.ltr,
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );

Future<({bool verifiedCod})?> confirmDeliveryStep(
    BuildContext context, DeliveryTask task, AppLocaleController loc) {
  final tr = loc.tr;
  var verified = false;
  return showDialog<({bool verifiedCod})>(
    context: context,
    builder: (dialog) => StatefulBuilder(
      builder: (_, update) => AlertDialog(
        scrollable: true,
        title: Text(tr('delivery_action_${_action(task)}')),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(task.tracking,
                textDirection: TextDirection.ltr,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            if (task.atBranch && task.branch != null) Text(task.branch!),
            if (task.staffConfirmation)
              Text('${tr('dispatch_driver')} · ${task.driver}'),
            if (task.staffConfirmation &&
                task.atBranch &&
                task.recipient != null)
              Text('${tr('detail_recipient')} · ${task.recipient}'),
            const SizedBox(height: 12),
            Text(tr('delivery_confirm_${_action(task)}')),
            if (task.cod != null) _cod(task.cod!, loc),
            if (task.mustVerifyCod)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: verified,
                title: Text(tr('delivery_verify_cod')),
                subtitle: Text(tr('delivery_cod_notice')),
                onChanged: (value) => update(() => verified = value == true),
              )
            else if (task.staffConfirmation || task.next == 'driver_delivered')
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(tr('delivery_no_payment'),
                    style: const TextStyle(color: PortalStyle.muted)),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(tr('ops_back')),
          ),
          FilledButton(
            onPressed: task.mustVerifyCod && !verified
                ? null
                : () => Navigator.pop(dialog, (verifiedCod: verified)),
            child: Text(tr('confirm')),
          ),
        ],
      ),
    ),
  );
}

class DeliveryTaskCard extends StatelessWidget {
  const DeliveryTaskCard({
    super.key,
    required this.task,
    required this.loc,
    required this.working,
    required this.onAdvance,
  });

  final DeliveryTask task;
  final AppLocaleController loc;
  final bool working;
  final VoidCallback? onAdvance;

  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    final collecting = task.status == 'assigned_to_driver';
    final showRecipient = task.atBranch
        ? task.status == 'ready_at_branch'
        : !task.staffConfirmation;
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                SelectableText(task.tracking,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.bold)),
                ShipmentStatusBadge(task.status, loc),
              ],
            ),
            const SizedBox(height: 8),
            Text(tr(task.method),
                style: const TextStyle(color: PortalStyle.blue)),
            if (task.staffConfirmation)
              Text('${tr('dispatch_driver')} · ${task.driver}'),
            const Divider(height: 24),
            _stop(
              icon: Icons.trip_origin,
              title: task.from,
              address: collecting
                  ? [task.pickup, task.pickupPin].whereType<String>().toSet().join('\n')
                  : null,
              contact: collecting ? task.sender : null,
              phone: collecting ? task.senderPhone : null,
            ),
            const SizedBox(height: 12),
            _stop(
              icon: task.atBranch
                  ? Icons.storefront_outlined
                  : Icons.location_on_outlined,
              title: '${task.to} · ${task.area}',
              address: task.atBranch
                  ? task.branch
                  : task.staffConfirmation
                      ? null
                      : [task.destination, task.destinationPin].whereType<String>().toSet().join('\n'),
              contact: showRecipient ? task.recipient : null,
              phone: showRecipient ? task.recipientPhone : null,
            ),
            if (task.cod != null) _cod(task.cod!, loc),
            const SizedBox(height: 16),
            if (working)
              const LinearProgressIndicator()
            else
              FilledButton(
                onPressed: onAdvance,
                child: Text(tr('delivery_action_${_action(task)}'),
                    textAlign: TextAlign.center),
              ),
          ],
        ),
      ),
    );
  }

  Widget _stop({
    required IconData icon,
    required String title,
    String? address,
    String? contact,
    String? phone,
  }) =>
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: PortalStyle.blue, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              if (address != null) SelectableText(address),
              if (contact != null || phone != null)
                Wrap(spacing: 8, children: [
                  if (contact != null) Text(contact),
                  if (phone != null)
                    SelectableText(phone,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(color: PortalStyle.blue)),
                ]),
            ],
          ),
        ),
      ]);
}
