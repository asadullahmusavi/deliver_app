import 'package:flutter/material.dart';

import '../core/localization/app_locale_controller.dart';
import '../core/theme/portal_style.dart';
import '../shared/widgets/portal_brand.dart';

class FloatingDock extends StatelessWidget {
  const FloatingDock(this.loc, this.index, this.select, {super.key});
  final AppLocaleController loc;
  final int index;
  final ValueChanged<int> select;

  @override
  Widget build(BuildContext context) {
    final dark = index == 1;
    final short = MediaQuery.sizeOf(context).height < 320;
    final font = MediaQuery.textScalerOf(context).scale(12);
    final height = short ? 48.0 : (42 + font * 2.5).clamp(66, 120).toDouble();
    const keys = ['nav_new_shipment', 'nav_masar_ai', 'nav_all_shipments'];
    return Container(
      constraints: const BoxConstraints(maxWidth: 422),
      margin: short ? const EdgeInsets.symmetric(horizontal: 8)
          : const EdgeInsets.fromLTRB(12, 16, 12, 10),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF111D41) : Colors.white,
        border: Border.all(color: dark ? Colors.white12 : PortalStyle.line),
        borderRadius: BorderRadius.circular(24),
        boxShadow: PortalStyle.shadow,
      ),
      child: Material(
          type: MaterialType.transparency,
          child: Row(children: [
            for (var i = 0; i < keys.length; i++)
              Expanded(
                  child: Semantics(
                selected: index == i,
                button: true,
                child: Tooltip(
                  message: loc.tr(keys[i]),
                  excludeFromSemantics: !short,
                  child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => select(i),
                  child: SizedBox(
                      height: height,
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                                height: 30,
                                child: i == 1
                                    ? short ? const MasarOrb(size: 28) : const OverflowBox(
                                        maxHeight: 54,
                                        alignment: Alignment.bottomCenter,
                                        child: MasarOrb(size: 52))
                                    : Icon(
                                        i == 0
                                            ? Icons.add_location_alt_outlined
                                            : Icons.layers_outlined,
                                        size: 23,
                                        color: dark
                                            ? Colors.white60
                                            : index == i
                                                ? PortalStyle.ink
                                                : PortalStyle.muted)),
                            if (!short) Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: Text(loc.tr(keys[i]),
                                        textAlign: TextAlign.center,
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 2,
                                        style: TextStyle(
                                            fontSize: 12,
                                            height: 1.2,
                                            fontWeight: FontWeight.w700,
                                            color: dark
                                                ? (i == index
                                                    ? Colors.white
                                                    : Colors.white60)
                                                : i == index
                                                    ? PortalStyle.ink
                                                    : PortalStyle.muted))),
                            const SizedBox(height: 2),
                            AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                height: 3,
                                width: i == index ? 20 : 0,
                                decoration: BoxDecoration(
                                    color: PortalStyle.gold,
                                    borderRadius: BorderRadius.circular(6))),
                          ])),
                )),
              )),
          ])),
    );
  }
}
