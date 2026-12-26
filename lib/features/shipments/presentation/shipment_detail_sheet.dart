import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/preview_badge.dart';
import '../domain/shipment_entity.dart';

class ShipmentCard extends StatelessWidget {
  const ShipmentCard(
      {required this.item, required this.loc, required this.onTap, super.key});
  final ShipmentEntity item;
  final AppLocaleController loc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final incoming = item.direction == ShipmentDirection.received;
    final delivered = item.statusKey == 'delivered';
    final cities = [item.fromCity, item.toCity].where((city) => city.isNotEmpty);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFEAF2FF),
                  child: Icon(incoming ? Icons.south_west : Icons.north_east,
                      color: AppColors.navy),
                ),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(spacing: 6, runSpacing: 4, children: [
                      Text(item.trackingNumber,
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      if (item.isSample) PreviewBadge(loc, compact: true),
                    ]),
                    Text([
                      loc.tr(incoming ? 'received' : 'sent'),
                      if (item.carrier.isNotEmpty) item.carrier,
                    ].join(' · ')),
                  ],
                )),
                const Icon(Icons.arrow_forward_ios_rounded,
                    size: 15, color: AppColors.textMuted),
              ]),
              const Divider(height: 26),
              if (cities.isNotEmpty) ...[
                Text(cities.join(loc.isArabic ? ' ← ' : ' → '),
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
              ],
              Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 10,
                  children: [
                    Text(loc.tr(item.statusKey),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: delivered
                              ? const Color(0xFF147342)
                              : AppColors.navy,
                        )),
                    Text(item.dateLabel,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textMuted)),
                  ]),
            ],
          ),
        ),
      ),
    );
  }
}

class ShipmentDetailSheet extends StatelessWidget {
  const ShipmentDetailSheet(
      {required this.shipment, required this.loc, super.key});
  final ShipmentEntity shipment;
  final AppLocaleController loc;

  @override
  Widget build(BuildContext context) {
    final fields = {
      'current_status': loc.tr(shipment.statusKey),
      'detail_from': shipment.fromCity,
      'detail_to': shipment.toCity,
      'detail_pickup_branch': shipment.pickupBranch,
      'detail_recipient': shipment.recipient,
      'detail_contents': shipment.contents,
      'detail_date': shipment.dateLabel,
      if (shipment.priceOmr case final price?)
        'detail_price': AppFormatters.formatOmr(price,
            localeCode: loc.locale.languageCode),
    };
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (shipment.isSample)
            Align(
                alignment: AlignmentDirectional.centerStart,
                child: PreviewBadge(loc)),
          Row(children: [
            Expanded(
                child: SelectableText(shipment.trackingNumber,
                    textDirection: TextDirection.ltr,
                    style: Theme.of(context).textTheme.titleLarge)),
            IconButton(
              tooltip: MaterialLocalizations.of(context).copyButtonLabel,
              onPressed: () => Clipboard.setData(
                  ClipboardData(text: shipment.trackingNumber)),
              icon: const Icon(Icons.copy_outlined),
            ),
            const CloseButton(),
          ]),
          for (final entry in fields.entries)
            if (entry.value.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: Text(loc.tr(entry.key))),
                      Expanded(
                          child: Text(entry.value,
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700))),
                    ]),
              ),
          if (shipment.paidBySender) Text(loc.tr('paid_by_sender')),
          if (shipment.stepIndex >= 0) ...[
            const Divider(height: 30),
            for (int i = 0; i < AppConstants.shipmentSteps.length; i++)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: i <= shipment.stepIndex
                    ? const Icon(Icons.check_circle, color: AppColors.success)
                    : const Icon(Icons.radio_button_unchecked),
                title: Text(loc.tr(AppConstants.shipmentSteps[i])),
              ),
          ],
        ]),
      ),
    );
  }
}
