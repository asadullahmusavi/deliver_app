import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../../new_shipment/data/cash_checkout.dart';
import '../../new_shipment/presentation/booking_labels.dart';

class BookingRequestCard extends StatelessWidget {
  const BookingRequestCard({
    required this.item,
    required this.loc,
    required this.busy,
    required this.working,
    required this.onCancel,
    required this.onCollect,
    required this.onTrack,
    super.key,
  });

  final BookingRequest item;
  final AppLocaleController loc;
  final bool busy, working;
  final VoidCallback onCancel, onCollect;
  final ValueChanged<String> onTrack;

  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    final text = Theme.of(context).textTheme;
    final (icon, color) = switch (item.status) {
      'approved' => (Icons.check_circle_outline, const Color(0xFF147342)),
      'pending_review' => (Icons.schedule_outlined, PortalStyle.ink),
      _ => (Icons.info_outline, PortalStyle.muted),
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Wrap(alignment: WrapAlignment.spaceBetween, spacing: 8, children: [
            Text('${item.total} OMR',
                textDirection: TextDirection.ltr, style: text.titleLarge),
            Text(item.date, textDirection: TextDirection.ltr),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Icon(icon, size: 19, color: color),
            const SizedBox(width: 6),
            Expanded(
                child: Text(tr(bookingStatusLabel(item.status)),
                    style:
                        TextStyle(color: color, fontWeight: FontWeight.w700))),
          ]),
          if (working) const LinearProgressIndicator(),
          const Divider(height: 24),
          if (item.parcels.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text('${item.parcels.first.recipient} · ${item.parcels.first.destination} · ${item.parcels.length} ${tr('quote_parcels')}',
                maxLines: 2, overflow: TextOverflow.ellipsis),
            ),
          Text(tr('booking_id'), style: text.labelMedium),
          SelectableText(item.id, textDirection: TextDirection.ltr),
          const SizedBox(height: 12),
          Text(tr(item.canCollect
              ? 'booking_unpaid'
              : cashStatusLabel(item.paymentStatus))),
          if (item.paymentId != null && item.paymentStatus != 'void') ...[
            Text(tr('checkout_reference'), style: text.labelMedium),
            SelectableText(item.paymentId!, textDirection: TextDirection.ltr),
          ],
          if (item.canCollect) ...[
            const SizedBox(height: 8),
            Text(tr('checkout_collection_hint')),
            FilledButton(
                onPressed: busy ? null : onCollect,
                child: Text(tr('checkout_collection'))),
          ],
          if (item.status == 'approved') ...[
            const Divider(height: 24),
            Text(tr('booking_track'), style: text.titleSmall),
            if (item.trackingNumbers.isEmpty) Text(tr('booking_no_tracking')),
            for (final code in item.trackingNumbers)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: OutlinedButton(
                  onPressed: busy ? null : () => onTrack(code),
                  child: Row(children: [
                    const Icon(Icons.local_shipping_outlined, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(code, textDirection: TextDirection.ltr)),
                    const Icon(Icons.chevron_right),
                  ]),
                ),
              ),
          ],
          if (item.canCancel)
            TextButton(
              onPressed: busy ? null : onCancel,
              style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error),
              child: Text(tr('booking_cancel')),
            ),
        ]),
      ),
    );
  }
}
