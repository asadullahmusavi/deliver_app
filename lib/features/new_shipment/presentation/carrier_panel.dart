import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../../../shared/widgets/preview_badge.dart';
import '../domain/order_draft.dart';
import 'rate_card.dart';
import 'delivery_methods.dart';
import 'place_picker.dart' show demoPins;
import 'review_footer.dart';

class CarrierPanel extends StatelessWidget {
  const CarrierPanel(this.loc, this.order, this.changeMethod, this.select,
      {this.preview = false, this.selectedKey, super.key});
  final bool preview;
  final Key? selectedKey;
  final AppLocaleController loc;
  final OrderDraft order;
  final ValueChanged<bool> changeMethod;
  final ValueChanged<String> select;

  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    final options = order.options;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 18),
      Row(children: [
        Expanded(
            child: Text(
                tr(preview ? 'preview_checkout' : 'delivery_options_title'),
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w800))),
        if (preview) PreviewBadge(loc),
      ]),
      if (preview)
        Text(tr('preview_prices'),
            style: const TextStyle(fontSize: 12, color: PortalStyle.muted)),
      const SizedBox(height: 10),
      DeliveryMethods(loc, pickup: order.pickup, onChange: changeMethod),
      RateOptions(
        loc: loc,
        quotes: options,
        branchRoute: !order.pickup || order.destination == null
            ? null
            : (q) {
                final pin = demoPins(order.destination!, q.carrier)
                    .firstWhere((p) => p.id == q.carrier);
                return '${tr("branch_receive")} ${pin.name} · ${tr("branch_distance", params: {
                      "n": pin.distanceKm.toStringAsFixed(1)
                    })}';
              },
        selected: options.firstWhere((q) => q.carrier == order.carrier),
        selectedKey: selectedKey,
        onSelected: (quote) => select(quote.carrier),
      ),
    ]);
  }
}

class ReviewBar extends StatelessWidget {
  const ReviewBar(this.loc, this.basket, this.sameStop, this.review,
      {this.preview = false, this.actionKey, this.onMissingStop, super.key});
  final bool preview;
  final Key? actionKey;
  final AppLocaleController loc;
  final DemoBasket basket;
  final bool sameStop;
  final VoidCallback review;
  final VoidCallback? onMissingStop;

  @override
  Widget build(BuildContext context) {
    final valid = basket.ready && !sameStop;
    final count = basket.orders.length;
    return ReviewFooter(
      loc: loc,
      count: count,
      actionKey: actionKey,
      preview: preview,
      hint: valid ? null : loc.tr(sameStop ? 'same_points' : 'set_destination'),
      actionLabel: valid ? null : loc.tr('set_destination'),
      totalBaisa: basket.total,
      pickupBaisa: DemoBasket.pickupFee,
      points: count * 10,
      onReview: valid ? review : onMissingStop,
    );
  }
}
