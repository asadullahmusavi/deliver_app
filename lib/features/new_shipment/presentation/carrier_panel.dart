import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/carrier_color.dart';
import '../../../core/theme/portal_style.dart';
import '../../../shared/widgets/preview_badge.dart';
import '../domain/order_draft.dart';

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
    final cheapest = options.reduce((a, b) => a.priceOmr < b.priceOmr ? a : b);
    final fastest = options.reduce((a, b) => a.hours < b.hours ? a : b);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 18),
      Row(children: [
        Expanded(
            child: Text(tr(preview ? 'preview_checkout' : 'delivery_options_title'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
        if (preview) PreviewBadge(loc),
      ]),
      if (preview)
        Text(tr('preview_prices'),
            style: const TextStyle(fontSize: 12, color: PortalStyle.muted)),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
            color: PortalStyle.mist, borderRadius: BorderRadius.circular(15)),
        child: Row(children: [
          for (final branch in [true, false])
            Expanded(
                child: Material(
              color: order.pickup == branch ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: () => changeMethod(branch),
                child: Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: 12, horizontal: 5),
                    child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(
                              branch
                                  ? Icons.storefront_outlined
                                  : Icons.home_outlined,
                              size: 17),
                          const SizedBox(width: 6),
                          Text(tr(branch ? 'branch_pickup' : 'home_delivery'),
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w700)),
                        ]))),
              ),
            )),
        ]),
      ),
      for (final option in options)
        Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Material(
              key: option.carrier == order.carrier ? selectedKey : null,
              color: option.carrier == order.carrier
                  ? const Color(0xFFF1F6FF)
                  : Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17),
                  side: BorderSide(
                      color: option.carrier == order.carrier
                          ? PortalStyle.blue
                          : PortalStyle.line)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                  onTap: () => select(option.carrier),
                  child: Padding(
                    padding: const EdgeInsets.all(13),
                    child: Row(children: [
                      Container(
                          width: 39,
                          height: 39,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(13),
                              color: carrierColor(option.carrier)),
                          child: Text(option.carrier[0],
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18))),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(option.carrier,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800)),
                            Text(
                                [
                                  "${option.hours} ${tr('hours')}",
                                  if (option == cheapest) tr('cheapest'),
                                  if (option == fastest) tr('fastest')
                                ].join(' · '),
                                style: const TextStyle(
                                    color: PortalStyle.muted, fontSize: 12)),
                          ])),
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(option.priceOmr.toStringAsFixed(3),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900, fontSize: 17)),
                            const Text('OMR',
                                style: TextStyle(
                                    fontSize: 11, color: PortalStyle.muted)),
                          ]),
                    ]),
                  )),
            )),
    ]);
  }
}

class ReviewBar extends StatelessWidget {
  const ReviewBar(this.loc, this.basket, this.sameStop, this.review,
      {this.preview = false, this.actionKey, super.key});
  final bool preview;
  final Key? actionKey;
  final AppLocaleController loc;
  final DemoBasket basket;
  final bool sameStop;
  final VoidCallback review;

  @override
  Widget build(BuildContext context) {
    final valid = basket.ready && !sameStop;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: PortalStyle.line))),
      child: Row(children: [
        Expanded(
            child: valid
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        Text(DemoBasket.amount(basket.total),
                            style: const TextStyle(
                                fontWeight: FontWeight.w900, fontSize: 18)),
                        Text(loc.tr(preview ? 'demo_badge' : 'incl_pickup_fee'),
                            style: const TextStyle(
                                fontSize: 12, color: PortalStyle.muted)),
                      ])
                : Text(loc.tr(sameStop ? 'same_points' : 'missing_stop'),
                    style: const TextStyle(fontSize: 12))),
        const SizedBox(width: 8),
        Flexible(
            child: FilledButton(
                key: actionKey,
                onPressed: valid ? review : null,
                style: FilledButton.styleFrom(
                    backgroundColor: PortalStyle.ink,
                    padding: const EdgeInsets.symmetric(horizontal: 14)),
                child: Text(loc.tr(preview ? 'preview_review' : 'review_confirm'),
                    textAlign: TextAlign.center))),
      ]),
    );
  }
}
