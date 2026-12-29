import 'package:flutter/material.dart';
import '../../../core/localization/app_locale_controller.dart';

/// Example windows from the preview, never a booking guarantee.
class VipBatches extends StatelessWidget {
  const VipBatches(this.loc, {super.key});
  final AppLocaleController loc;
  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    String hour(int h) => TimeOfDay(hour: h, minute: 0).format(context);
    Widget batch(String name, int drop, int ready) => Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .06),
            border: Border.all(color: Colors.white24),
            borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr(name),
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.white)),
          Text('${tr("batch_drop")} · ${hour(drop)}'),
          Text('${tr("batch_ready")} · ${hour(ready)}'),
        ]));
    return DefaultTextStyle.merge(
        style: const TextStyle(fontSize: 12, color: Colors.white70),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SizedBox(height: 10),
          Text(tr('batch_hint'),
              style: const TextStyle(color: Color(0xffffc46c))),
          const SizedBox(height: 6),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: batch('batch_first', 10, 14)),
            const SizedBox(width: 8),
            Expanded(child: batch('batch_second', 14, 19))
          ])
        ]));
  }
}
