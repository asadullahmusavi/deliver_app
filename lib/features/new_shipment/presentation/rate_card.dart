import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../../../core/utils/formatters.dart';
import '../domain/carrier_quote.dart';
import 'vip_batches.dart';

/// One hit target and one accessibility node, including the price and badges.
class RateCard extends StatelessWidget {
  const RateCard({
    required this.loc,
    required this.quote,
    required this.selected,
    required this.onTap,
    this.route,
    this.cheapest = false,
    this.fastest = false,
    super.key,
  });

  final AppLocaleController loc;
  final CarrierQuote quote;
  final String? route;
  final bool selected, cheapest, fastest;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    final enabled = onTap != null;
    final price = AppFormatters.formatOmr(quote.priceOmr,
        localeCode: loc.locale.languageCode);
    final details = [
      if (quote.service != null) tr('quote_${quote.service}'),
      switch (quote.hours) {
        1 => tr('one_hour'),
        2 when loc.isArabic => tr('two_hours'),
        >= 3 && <= 10 when loc.isArabic => '${quote.hours} ${tr('few_hours')}',
        _ => '${quote.hours} ${tr('hours')}',
      },
    ].join(' · ');
    final vip = route != null && quote.service == 'vip';
    final color = vip
        ? Colors.white
        : enabled
            ? PortalStyle.ink
            : PortalStyle.muted;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 160);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(
          width: selected ? 1.6 : 1,
          color: selected ? PortalStyle.blue : PortalStyle.line),
    );
    final name = Text(quote.carrier,
        style: TextStyle(
            color: color,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            height: 1.35));
    final amount = Text(price,
        textDirection: TextDirection.ltr,
        style: TextStyle(
            color: vip
                ? Colors.white
                : selected
                    ? PortalStyle.blue
                    : color,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            height: 1.35));

    final badges = <Widget>[
      if (cheapest) _RateBadge(tr('cheapest')),
      if (fastest) _RateBadge(tr('fastest'), warm: true),
      if (!enabled)
        Text(tr('rate_unavailable'),
            style: const TextStyle(fontSize: 12, color: PortalStyle.muted)),
    ];

    return Semantics(
      container: true,
      checked: selected,
      enabled: enabled,
      inMutuallyExclusiveGroup: true,
      onTap: onTap,
      label: [
        quote.carrier,
        if (route != null) route!,
        details,
        price,
        if (cheapest) tr('cheapest'),
        if (fastest) tr('fastest'),
        if (!enabled) tr('rate_unavailable'),
      ].join(', '),
      child: Material(
        shape: shape,
        clipBehavior: Clip.antiAlias,
        animationDuration: duration,
        color: vip
            ? const Color(0xff101d49)
            : selected
                ? const Color(0xFFF0F5FF)
                : Colors.white,
        child: InkWell(
          onTap: onTap,
          canRequestFocus: enabled,
          excludeFromSemantics: true,
          customBorder: shape,
          focusColor: const Color(0x302563EB),
          hoverColor: const Color(0x0C2563EB),
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [
                      if (vip)
                        Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                                color: PortalStyle.gold,
                                borderRadius: BorderRadius.circular(12)),
                            child: Icon(selected ? Icons.check : Icons.bolt,
                                color: PortalStyle.ink))
                      else
                        AnimatedContainer(
                          duration: duration,
                          width: 21,
                          height: 21,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selected ? PortalStyle.blue : Colors.white,
                            border: Border.all(
                              width: 1.6,
                              color: selected
                                  ? PortalStyle.blue
                                  : const Color(0xFF94A4C0),
                            ),
                          ),
                          child: selected
                              ? const Icon(Icons.check_rounded,
                                  color: Colors.white, size: 16)
                              : !enabled
                                  ? const Icon(Icons.remove,
                                      size: 14, color: PortalStyle.muted)
                                  : null,
                        ),
                      const SizedBox(width: 11),
                      Expanded(child: LayoutBuilder(builder: (context, bounds) {
                        final stack = bounds.maxWidth <
                            MediaQuery.textScalerOf(context).scale(250);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (stack)
                              name
                            else
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: name),
                                  const SizedBox(width: 8),
                                  ConstrainedBox(
                                    constraints: BoxConstraints(
                                        maxWidth: bounds.maxWidth * .46),
                                    child: amount,
                                  ),
                                ],
                              ),
                            if (route != null)
                              Padding(
                                  padding: const EdgeInsets.only(top: 5),
                                  child: Text(route!,
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: vip
                                              ? Colors.white70
                                              : PortalStyle.muted))),
                            const SizedBox(height: 5),
                            Wrap(
                              spacing: 8,
                              runSpacing: 5,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Row(mainAxisSize: MainAxisSize.min, children: [
                                  Icon(Icons.schedule_rounded,
                                      size: 15,
                                      color: vip
                                          ? Colors.white70
                                          : PortalStyle.muted),
                                  const SizedBox(width: 5),
                                  Flexible(
                                      child: Text(details,
                                          style: TextStyle(
                                              fontSize: 13,
                                              color: vip
                                                  ? Colors.white70
                                                  : PortalStyle.muted,
                                              height: 1.4))),
                                ]),
                                if (!stack) ...badges,
                              ],
                            ),
                            if (stack) ...[
                              const SizedBox(height: 7),
                              Wrap(
                                  spacing: 8,
                                  runSpacing: 5,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [amount, ...badges]),
                            ],
                          ],
                        );
                      })),
                    ]),
                    if (vip) VipBatches(loc)
                  ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _RateBadge extends StatelessWidget {
  const _RateBadge(this.text, {this.warm = false});
  final String text;
  final bool warm;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: warm ? const Color(0xFFFFF1D9) : const Color(0xFFE1EBFF),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          child: Text(text,
              style: TextStyle(
                fontSize: 11.5,
                height: 1.3,
                fontWeight: FontWeight.w700,
                color: warm ? const Color(0xFF884705) : const Color(0xFF1649AE),
              )),
        ),
      );
}

/// Rank only bookable choices. Tied winners share a badge unless all tie.
class RateOptions extends StatelessWidget {
  const RateOptions({
    required this.loc,
    required this.quotes,
    required this.selected,
    required this.onSelected,
    this.branchRoute,
    this.available,
    this.selectedKey,
    super.key,
  });

  final AppLocaleController loc;
  final List<CarrierQuote> quotes;
  final CarrierQuote? selected;
  final ValueChanged<CarrierQuote> onSelected;
  final String Function(CarrierQuote)? branchRoute;
  final bool Function(CarrierQuote)? available;
  final Key? selectedKey;

  @override
  Widget build(BuildContext context) {
    final choices = quotes.where((q) => available?.call(q) ?? true).toSet();
    final prices = choices.map((q) => q.priceOmr).toSet();
    final times = choices.map((q) => q.hours).toSet();
    final lowest =
        prices.length > 1 ? prices.reduce((a, b) => a < b ? a : b) : null;
    final soonest =
        times.length > 1 ? times.reduce((a, b) => a < b ? a : b) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final quote in quotes) ...[
          if (branchRoute != null && quote.service == 'vip')
            Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(loc.tr('branch_vip'),
                    style: const TextStyle(fontWeight: FontWeight.w800))),
          Padding(
            key: ObjectKey(quote),
            padding: const EdgeInsets.only(top: 8),
            child: RateCard(
              key: quote == selected ? selectedKey : null,
              loc: loc,
              quote: quote,
              route: branchRoute?.call(quote),
              selected: quote == selected,
              cheapest: quote.priceOmr == lowest && choices.contains(quote),
              fastest: quote.hours == soonest && choices.contains(quote),
              onTap: choices.contains(quote) ? () => onSelected(quote) : null,
            ),
          ),
        ],
      ],
    );
  }
}
