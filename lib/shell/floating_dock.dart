import 'package:flutter/material.dart';
import '../core/localization/app_locale_controller.dart';
import '../core/theme/app_colors.dart';
import '../shared/widgets/portal_brand.dart';

class FloatingDock extends StatelessWidget {
  const FloatingDock(this.loc, this.index, this.select, {super.key});
  final AppLocaleController loc;
  final int index;
  final ValueChanged<int> select;

  @override
  Widget build(BuildContext context) {
    final dark = index == 1;
    const keys = ['nav_new_shipment', 'nav_masar_ai', 'nav_all_shipments'];
    return Container(
      constraints: const BoxConstraints(maxWidth: 420),
      margin: const EdgeInsets.fromLTRB(12, 16, 12, 8),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF0A173E) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [BoxShadow(color: Color(0x26061949), blurRadius: 24)],
      ),
      child: Row(children: [
        for (int i = 0; i < keys.length; i++)
          Expanded(child: Semantics(
            selected: index == i,
            button: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => select(i),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  SizedBox(height: 30, child: i == 1
                      ? const OverflowBox(maxHeight: 56, alignment: Alignment.bottomCenter,
                          child: MasarOrb(size: 54))
                      : Icon(i == 0 ? Icons.add_location_alt_outlined : Icons.layers_outlined,
                          color: dark ? Colors.white70 : AppColors.navy)),
                  Text(loc.tr(keys[i]), maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                          color: dark ? Colors.white : index == i ? AppColors.navy : AppColors.textMuted)),
                  const SizedBox(height: 3),
                  Container(width: 19, height: 3,
                      color: i == index ? AppColors.amber : Colors.transparent),
                ]),
              ),
            ),
          )),
      ]),
    );
  }
}
