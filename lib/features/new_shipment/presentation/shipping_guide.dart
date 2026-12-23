import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';

class ShippingGuide extends StatelessWidget {
  const ShippingGuide(this.loc,
      {required this.start, required this.dismiss, super.key});
  final AppLocaleController loc;
  final VoidCallback start, dismiss;

  static const steps = [
    (Icons.location_on_outlined, 'guide_location'),
    (Icons.local_shipping_outlined, 'guide_carrier'),
    (Icons.inventory_2_outlined, 'guide_payment'),
  ];

  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
                child: Text(tr('guide_title'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w900, fontSize: 17))),
            IconButton(
                tooltip: tr('close'),
                onPressed: dismiss,
                icon: const Icon(Icons.close_rounded, size: 20)),
          ]),
          LayoutBuilder(builder: (context, box) {
            final stacked =
                box.maxWidth < MediaQuery.textScalerOf(context).scale(14) * 17.5;
            if (stacked) {
              return Column(spacing: 8, children: [
                for (var i = 0; i < steps.length; i++)
                  _Tile(i + 1, steps[i].$1, tr(steps[i].$2), true),
              ]);
            }
            return IntrinsicHeight(
                child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                for (var i = 0; i < steps.length; i++)
                  Expanded(
                      child:
                          _Tile(i + 1, steps[i].$1, tr(steps[i].$2), stacked)),
              ],
            ));
          }),
          const SizedBox(height: 12),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: PortalStyle.ink),
            onPressed: start,
            icon: const Icon(Icons.pan_tool_outlined,
                size: 19, color: PortalStyle.gold),
            label: Text(tr('guide_start'), textAlign: TextAlign.center),
          ),
          const SizedBox(height: 10),
          Text(tr('guide_hint'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: PortalStyle.muted)),
        ]),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.number, this.icon, this.label, this.stacked);
  final int number;
  final IconData icon;
  final String label;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final last = number == 3;
    final title = Text(label,
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 12),
      decoration: BoxDecoration(
          color: last ? const Color(0xFFFFF6E8) : PortalStyle.mist,
          borderRadius: BorderRadius.circular(15)),
      child: Flex(
        direction: stacked ? Axis.horizontal : Axis.vertical,
        spacing: 7,
        children: [
          CircleAvatar(
              radius: 13,
              backgroundColor: last ? PortalStyle.gold : PortalStyle.ink,
              child: Text('$number',
                  style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 13,
                      color: last ? PortalStyle.ink : Colors.white))),
          Icon(icon,
              size: 21,
              color: last ? const Color(0xFF995000) : PortalStyle.blue),
          if (stacked) Expanded(child: title) else title,
        ],
      ),
    );
  }
}
