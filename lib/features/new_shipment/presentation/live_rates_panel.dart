import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/portal_style.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/load_state.dart';
import '../../../shared/widgets/oman_route_map.dart';
import '../data/cash_checkout.dart';
import '../domain/carrier_quote.dart';
import 'cash_checkout_screen.dart';
import 'new_shipment_controller.dart';

/// Only an identified server rate can start checkout for this route.
class LiveRatesPanel extends StatefulWidget {
  const LiveRatesPanel({
    required this.loc,
    required this.client,
    required this.from,
    required this.to,
    required this.route,
    required this.branches,
    required this.retryBranches,
    this.choosePickup,
    this.selection,
    this.onSelect,
    this.onInvalidate,
    super.key,
  });

  final AppLocaleController loc;
  final ApiClient client;
  final LatLng from, to;
  final OmanRouteResult? route;
  final LoadState<List<String>> branches;
  final VoidCallback retryBranches;

  /// The default Bawshar pin is fine for comparisons, never for booking.
  final VoidCallback? choosePickup;

  /// When embedded in a multi-stop review, pass the selection to the planner.
  final CheckoutStop? selection;
  final void Function(CarrierQuote rate, String? branch, int count)? onSelect;
  final VoidCallback? onInvalidate;

  @override
  LiveRatesPanelState createState() => LiveRatesPanelState();
}

class LiveRatesPanelState extends State<LiveRatesPanel> {
  late final model =
      NewShipmentController(widget.client, from: widget.from, to: widget.to);
  final _resultTarget = GlobalKey();
  Future<void>? _comparison;

  /// The footer can reveal rates without choosing a courier for the user.
  Future<void> revealRates() async {
    if (!mounted) return;
    if (widget.from != widget.to && model.data == null && !model.failed) {
      await _compare();
      if (!mounted) return;
    }
    // The parent may have called us from a post-frame callback.
    WidgetsBinding.instance.ensureVisualUpdate();
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final target = _resultTarget.currentContext;
    if (target == null || !target.mounted) return;
    await Scrollable.ensureVisible(target,
        alignment: 0.25,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic);
  }

  @override
  void initState() {
    super.initState();
    // Reopening a stop must show the same branch and count as the footer.
    if (widget.selection case final stop?) {
      model.change(count: stop.count, pickup: stop.branch);
    }
  }

  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    final route = widget.route;
    final branches = widget.branches;
    final sameStop = widget.from == widget.to;
    return ListenableBuilder(
      listenable: Listenable.merge([model, branches]),
      builder: (context, _) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: PortalStyle.mist, borderRadius: BorderRadius.circular(18)),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Icon(Icons.local_shipping_outlined,
                color: PortalStyle.blue, size: 20),
            const SizedBox(width: 8),
            Expanded(
                child: Text(tr('live_rates'),
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800))),
          ]),
          if (route != null && !sameStop)
            Text('${tr(route.isEstimated ? 'estimate' : 'road')} · '
                '${route.distanceKm.toStringAsFixed(1)} ${tr('km')}'),
          const SizedBox(height: 12),
          if (branches.failed) _retry(widget.retryBranches),
          if (branches.busy)
            const LinearProgressIndicator()
          else
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: model.branch ?? '',
              decoration: InputDecoration(labelText: tr('delivery_method')),
              items: [
                DropdownMenuItem(value: '', child: Text(tr('home_delivery'))),
                for (final name in <String>{
                  ...?branches.data,
                  if (model.branch case final branch?) branch,
                })
                  DropdownMenuItem(
                      value: name,
                      child: Text('${tr('branch_pickup')} · $name',
                          overflow: TextOverflow.ellipsis)),
              ],
              onChanged: model.busy
                  ? null
                  : (value) =>
                      _change(model.orders, value == '' ? null : value),
            ),
          Row(children: [
            Expanded(child: Text(tr('quote_parcels'))),
            _step(-1, 'remove_order'),
            Text('${model.orders}',
                style: Theme.of(context).textTheme.titleMedium),
            _step(1, 'add_order'),
          ]),
          if (sameStop)
            Text(tr('same_points'), key: _resultTarget)
          else if (model.failed)
            _retry(_compare, key: _resultTarget)
          else
            FilledButton(
              onPressed: model.busy ? null : _compare,
              child: Text(tr(model.busy ? 'loading' : 'compare')),
            ),
          if (model.data case final quotes?) ..._results(quotes),
        ]),
      ),
    );
  }

  List<Widget> _results(List<CarrierQuote> quotes) {
    final tr = widget.loc.tr;
    final first = quotes.where(_canCheckout).firstOrNull;
    return [
      const SizedBox(height: 8),
      if (quotes.isEmpty)
        Text(tr('no_live_rates'),
            key: _resultTarget, style: const TextStyle(fontSize: 13))
      else ...[
        Wrap(spacing: 8, children: [
          for (final fastest in [false, true])
            ChoiceChip(
                label: Text(tr(fastest ? 'fastest' : 'cheapest')),
                selected: model.fastest == fastest,
                onSelected: (_) => model.sort(fastest)),
        ]),
        if (first != null && widget.choosePickup != null)
          OutlinedButton.icon(
            key: _resultTarget,
            onPressed: widget.choosePickup,
            icon: const Icon(Icons.pin_drop_outlined),
            label: Text(tr('choose_live_pickup')),
          ),
        for (final quote in quotes)
          _quote(quote,
              key: quote == first && widget.choosePickup == null
                  ? _resultTarget
                  : null),
        if (first == null)
          Text(tr('preview_only'),
              key: _resultTarget, style: const TextStyle(fontSize: 12)),
      ],
    ];
  }

  void _change(int count, String? branch) {
    if (model.busy || (model.orders == count && model.branch == branch)) return;
    widget.onInvalidate?.call();
    model.change(count: count, pickup: branch);
  }

  Future<void> _compare() {
    final pending = _comparison;
    if (pending != null) return pending;
    widget.onInvalidate?.call();
    return _comparison = model.compare().whenComplete(() => _comparison = null);
  }

  Widget _step(int delta, String label) {
    final count = model.orders + delta;
    return IconButton(
        tooltip: widget.loc.tr(label),
        onPressed:
            model.busy || count < 1 || count > NewShipmentController.maxOrders
                ? null
                : () => _change(count, model.branch),
        icon: Icon(delta < 0
            ? Icons.remove_circle_outline
            : Icons.add_circle_outline));
  }

  Widget _retry(VoidCallback retry, {Key? key}) => Column(key: key, children: [
        Text(widget.loc.tr('request_failed'), textAlign: TextAlign.center),
        TextButton.icon(
            onPressed: retry,
            icon: const Icon(Icons.refresh),
            label: Text(widget.loc.tr('retry'))),
      ]);

  bool _canCheckout(CarrierQuote quote) =>
      quote.canCheckout(pickup: model.branch != null);

  void _checkout(CarrierQuote quote) {
    if (widget.choosePickup != null ||
        model.data?.contains(quote) != true ||
        !_canCheckout(quote)) {
      return;
    }
    if (widget.onSelect case final onSelect?) {
      onSelect(quote, model.branch, model.orders);
      return;
    }
    final checkout = CashCheckout(
      widget.client,
      rate: quote,
      from: widget.from,
      to: widget.to,
      branch: model.branch,
      count: model.orders,
    );
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => CashCheckoutScreen(widget.loc, checkout),
      ),
    );
  }

  Widget _quote(CarrierQuote quote, {Key? key}) {
    final loc = widget.loc;
    final selected = widget.selection?.rate == quote;
    return Card(
      key: key,
      color: selected ? const Color(0xFFF1F6FF) : null,
      shape: selected
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: PortalStyle.blue))
          : null,
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(quote.carrier,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              Text([
                if (quote.service != null) loc.tr('quote_${quote.service}'),
                '${quote.hours} ${loc.tr('hours')}',
              ].join(' · ')),
            ]),
            Text(
                AppFormatters.formatOmr(quote.priceOmr,
                    localeCode: loc.locale.languageCode),
                style: const TextStyle(fontWeight: FontWeight.w800)),
            if (selected)
              const Icon(Icons.check_circle, color: PortalStyle.blue)
            else if (_canCheckout(quote) && widget.choosePickup == null)
              TextButton(
                onPressed: model.busy ? null : () => _checkout(quote),
                child: Text(loc.tr(widget.onSelect == null
                    ? 'checkout_select'
                    : 'select_rate')),
              ),
          ],
        ),
      ),
    );
  }
}
