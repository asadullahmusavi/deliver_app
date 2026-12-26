import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../data/sample_shipments_repository.dart';
import 'shipment_detail_sheet.dart';
import 'shipments_controller.dart';
import 'tracking_field.dart';

/// Examples stay outside the authenticated list, its totals and tracking.
class SampleShipmentHistory extends StatelessWidget {
  const SampleShipmentHistory(this.loc,
      {this.tab = ShipmentTabFilter.all, super.key});

  final AppLocaleController loc;
  final ShipmentTabFilter tab;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
    return ExpansionTile(
      key: PageStorageKey<ShipmentTabFilter>(tab),
      backgroundColor: PortalStyle.mist,
      collapsedBackgroundColor: PortalStyle.mist,
      shape: shape,
      collapsedShape: shape,
      leading: const Icon(Icons.inventory_2_outlined, color: PortalStyle.blue),
      title: Text(loc.tr('sample_shipments'),
          style: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.w700, color: PortalStyle.ink)),
      childrenPadding: const EdgeInsets.symmetric(horizontal: 10),
      children: [
        for (final item in tab.apply(SampleShipmentsRepository.samples))
          ShipmentCard(
              item: item,
              loc: loc,
              onTap: () => showDetails(context, item, loc)),
      ],
    );
  }
}
