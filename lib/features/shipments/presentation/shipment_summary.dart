import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show Bidi;

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../../../core/utils/formatters.dart';
import '../domain/shipment_entity.dart';

String shipmentDate(BuildContext context, ShipmentEntity item) {
  final date = item.createdAt;
  return date == null ? item.dateLabel : MaterialLocalizations.of(context).formatMediumDate(date);
}

class ShipmentSummary extends StatelessWidget {
  const ShipmentSummary(this.shipment, this.loc, {super.key});
  final ShipmentEntity shipment;
  final AppLocaleController loc;

  @override
  Widget build(BuildContext context) {
    final fields = [
      (
        Icons.storefront_outlined,
        'detail_pickup_branch',
        shipment.pickupBranch
      ),
      (Icons.person_outline_rounded, 'detail_recipient', shipment.recipient),
      (Icons.inventory_2_outlined, 'detail_contents', shipment.contents),
      (Icons.calendar_today_outlined, 'detail_date', shipmentDate(context, shipment)),
      if (shipment.priceOmr case final price?)
        (
          Icons.payments_outlined,
          'detail_price',
          AppFormatters.formatOmr(price, localeCode: loc.locale.languageCode)
        ),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (shipment.fromCity.isNotEmpty || shipment.toCity.isNotEmpty) ...[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
              gradient: PortalStyle.navy,
              borderRadius: BorderRadius.circular(18)),
          child: Row(children: [
            if (shipment.fromCity.isNotEmpty)
              _city('detail_from', shipment.fromCity),
            if (shipment.fromCity.isNotEmpty && shipment.toCity.isNotEmpty)
              Flexible(
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                    const Expanded(child: Divider(color: Colors.white38)),
                    Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Transform.flip(
                            flipX: loc.isArabic,
                            child: const Icon(Icons.local_shipping_rounded,
                                color: PortalStyle.gold, size: 24))),
                    const Expanded(child: Divider(color: Colors.white38)),
                  ])),
            if (shipment.toCity.isNotEmpty)
              _city('detail_to', shipment.toCity, end: true),
          ]),
        ),
        const SizedBox(height: 10),
      ],
      for (final (icon, label, value) in fields)
        if (value.isNotEmpty)
          Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                Icon(icon, color: PortalStyle.muted, size: 17),
                const SizedBox(width: 9),
                Expanded(
                    child: Text(loc.tr(label),
                        style: const TextStyle(
                            fontSize: 13, color: PortalStyle.muted))),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(value,
                        // Keep Latin dates and amounts in order on an Arabic screen.
                        textDirection: Bidi.hasAnyRtl(value)
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        textAlign:
                            loc.isArabic ? TextAlign.left : TextAlign.right,
                        style: const TextStyle(
                            color: PortalStyle.ink,
                            fontSize: 14,
                            fontWeight: FontWeight.w700))),
              ])),
      if (shipment.paidBySender) Text(loc.tr('paid_by_sender')),
    ]);
  }

  Widget _city(String label, String value, {bool end = false}) => Expanded(
      flex: 2,
      child: Column(
        crossAxisAlignment:
            end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(loc.tr(label),
              style: const TextStyle(color: Color(0xFFCCD8F5), fontSize: 12)),
          Text(value,
              textAlign: end ? TextAlign.end : TextAlign.start,
              style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white)),
        ],
      ));
}
