import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';

/// Keep the next action in the same place while the customer fills in the route.
class ReviewFooter extends StatelessWidget {
  const ReviewFooter({
    super.key,
    required this.loc,
    required this.onReview,
    required this.count,
    this.actionKey,
    this.actionLabel,
    this.hint,
    this.totalBaisa,
    this.pickupBaisa,
    this.points,
    this.preview = false,
  });

  final AppLocaleController loc;
  final VoidCallback? onReview;
  final Key? actionKey;
  final String? hint, actionLabel;
  final int count;
  final int? totalBaisa, pickupBaisa, points;
  final bool preview;

  static String _amount(int baisa) =>
      "${baisa ~/ 1000}.${(baisa % 1000).toString().padLeft(3, '0')}";

  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    final heading = [
      tr(count == 1 ? 'one_shipment' : 'shipment_count',
          params: {'n': '$count'}),
      if ((points ?? 0) > 0) '+$points ${tr('points_suffix')}',
    ].join(' · ');
    const muted =
        TextStyle(fontSize: 13, color: PortalStyle.muted, height: 1.35);
    final summary = Semantics(
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hint case final message?)
            Text(message,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))
          else ...[
            Text(heading, style: muted),
            if (totalBaisa case final total?) ...[
              const SizedBox(height: 2),
              Text.rich(
                  TextSpan(children: [
                    TextSpan(text: _amount(total)),
                    const TextSpan(
                        text: ' OMR',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600)),
                  ]),
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                      color: PortalStyle.ink,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      height: 1.2)),
              if (pickupBaisa case final fee?)
                Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text("${tr('incl_pickup_fee')} ${_amount(fee)}",
                        style: muted)),
            ] else
              Text(tr('price_at_review'), style: muted),
          ],
        ],
      ),
    );
    final button = FilledButton(
      key: actionKey,
      onPressed: onReview,
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 58),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
        backgroundColor: PortalStyle.ink,
        foregroundColor: Colors.white,
        shadowColor: const Color(0x660F1F47),
        elevation: 4,
      ),
      child: Text(
          actionLabel ?? tr(preview ? 'preview_review' : 'review_confirm'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          textAlign: TextAlign.center),
    );
    return Container(
      decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: PortalStyle.line))),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: LayoutBuilder(builder: (context, constraints) {
        if (hint != null && actionLabel == hint) {
          return SizedBox(width: double.infinity, child: button);
        }
        final width = constraints.maxWidth;
        if (width < 284 || MediaQuery.textScalerOf(context).scale(16) > 21) {
          return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [summary, const SizedBox(height: 8), button]);
        }
        return Row(children: [
          Expanded(child: summary),
          const SizedBox(width: 8),
          SizedBox(width: (width * .45).clamp(142.0, 202.0), child: button),
        ]);
      }),
    );
  }
}
