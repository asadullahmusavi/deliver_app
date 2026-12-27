import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/portal_style.dart';
import '../../../core/utils/load_state.dart';
import '../../../shared/widgets/oman_route_map.dart';
import '../data/cash_checkout.dart';
import '../domain/carrier_quote.dart';
import 'cash_checkout_screen.dart';
import 'new_shipment_controller.dart';
import 'rate_card.dart';

/// Keep the alternatives when switching recipients. Only the selected stop
/// goes to checkout, where the server checks the price again.
typedef RateSelection = ({
  CheckoutStop stop,
  List<CarrierQuote> options,
  bool fastest
});

/// Only an identified server rate can start checkout for this route.
class LiveRatesPanel extends StatefulWidget {
  const LiveRatesPanel({
    required this.loc,
    required this.client,
    required this.from,
    required this.to,
    required this.route,
    required this.address,
    required this.branches,
    required this.retryBranches,
    this.choosePickup,
    this.initialCount = 1,
    this.onCountChanged,
    this.selection,
    this.onSelect,
    this.onInvalidate,
    super.key,
  });

  final AppLocaleController loc;
  final ApiClient client;
  final LatLng from, to;
  final String address;
  final OmanRouteResult? route;
  final LoadState<List<String>> branches;
  final VoidCallback retryBranches;

  /// The default Bawshar pin is fine for comparisons, never for booking.
  final VoidCallback? choosePickup;

  /// Parcel counts belong to the draft even before a courier is selected.
  final int initialCount;
  final ValueChanged<int>? onCountChanged;

  /// When embedded in a multi-stop review, pass the selection to the planner.
  final RateSelection? selection;
  final ValueChanged<RateSelection>? onSelect;
  final VoidCallback? onInvalidate;

  @override
  LiveRatesPanelState createState() => LiveRatesPanelState();
}

class LiveRatesPanelState extends State<LiveRatesPanel> {
  late final model =
      NewShipmentController(widget.client, from: widget.from, to: widget.to);
  final _resultTarget = GlobalKey();
  bool _choiceChanged = false;
  bool get _automatic => widget.onSelect != null && widget.choosePickup == null;

  @override
  void initState() {
    super.initState();
    if (widget.selection case final selection?) {
      model.change(count: selection.stop.count, pickup: selection.stop.branch);
      model.data = List.of(selection.options);
      model.sort(selection.fastest);
    } else {
      model.change(count: widget.initialCount, pickup: null);
      if (_automatic) model.scheduleComparison();
    }
    model.addListener(_reconcileSelection);
  }

  // Successful refreshes replace the quote objects. Keep the customer's
  // choice only if the same bookable service still has the same terms.
  void _reconcileSelection() {
    final old = widget.selection?.stop.rate;
    final quotes = model.data;
    if (!_automatic || old == null || quotes == null || quotes.contains(old)) {
      return;
    }
    final fresh = quotes
        .where((rate) =>
            _canCheckout(rate) &&
            rate.carrierId == old.carrierId &&
            rate.service == old.service &&
            rate.branchId == old.branchId)
        .singleOrNull;
    if (fresh != null &&
        fresh.priceBaisa == old.priceBaisa &&
        fresh.pickupBaisa == old.pickupBaisa &&
        fresh.hours == old.hours &&
        fresh.codEnabled == old.codEnabled &&
        fresh.donationOmr == old.donationOmr) {
      _checkout(fresh);
    } else {
      _choiceChanged = true;
      widget.onInvalidate?.call();
    }
  }

  @override
  void didUpdateWidget(LiveRatesPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    // An explicit pickup can be at exactly the same coordinates as the example.
    if (_automatic &&
        (oldWidget.choosePickup != null || oldWidget.onSelect == null)) {
      model.scheduleComparison();
    }
  }

  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  /// Review joins any pending query and leaves the choice to the customer.
  Future<void> revealRates() async {
    if (!_automatic || widget.selection != null) return;
    if (model.data == null && !model.failed) {
      await model.compare();
      if (!mounted) return;
    }
    WidgetsBinding.instance.ensureVisualUpdate();
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final target = _resultTarget.currentContext;
    if (target == null || !target.mounted) return;
    await Scrollable.ensureVisible(target,
        alignment: .15,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    final route = widget.route;
    final branches = widget.branches;
    final sameStop = widget.from == widget.to;
    final needsPickup = widget.onSelect != null && widget.choosePickup != null;
    return ListenableBuilder(
      listenable: Listenable.merge([model, branches]),
      builder: (context, _) => Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        decoration: BoxDecoration(
            color: PortalStyle.mist, borderRadius: BorderRadius.circular(18)),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Icon(Icons.local_shipping_outlined,
                color: PortalStyle.blue, size: 21),
            const SizedBox(width: 8),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(tr('live_rates'),
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w800)),
                  if (route != null && !sameStop && !needsPickup)
                    Text(
                        '${tr(route.isEstimated ? 'estimate' : 'road')} · '
                        '${route.distanceKm.toStringAsFixed(1)} ${tr('km')}',
                        style: const TextStyle(
                            fontSize: 12, color: PortalStyle.muted)),
                ])),
            if (_automatic && !sameStop)
              IconButton(
                tooltip: tr('refresh_rates'),
                onPressed: model.busy || model.scheduled ? null : model.compare,
                icon: const Icon(Icons.refresh_rounded, size: 21),
              ),
          ]),
          const SizedBox(height: 10),
          if (needsPickup)
            Text(tr('rates_pickup'))
          else if (sameStop)
            Text(tr('same_points'), key: _resultTarget)
          else ...[
            if (branches.failed) _retry(widget.retryBranches),
            if (branches.busy)
              const LinearProgressIndicator()
            else
              _method(branches.data ?? const []),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(
                  child: Text(tr('quote_parcels'),
                      style: const TextStyle(fontWeight: FontWeight.w600))),
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                child: Row(children: [
                  _step(-1),
                  Text('${model.orders}',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 16)),
                  _step(1),
                ]),
              ),
            ]),
            const SizedBox(height: 6),
            if (model.busy || model.scheduled)
              LinearProgressIndicator(
                  semanticsLabel: tr('loading_rates'),
                  borderRadius: BorderRadius.circular(8))
            else if (model.failed)
              _retry(model.compare,
                  key: model.data == null ? _resultTarget : null,
                  message: model.data == null
                      ? 'request_failed'
                      : 'rates_refresh_failed')
            else if (!_automatic)
              FilledButton(
                  onPressed: model.compare, child: Text(tr('compare'))),
            if (model.data case final quotes?) ..._results(quotes),
          ],
        ]),
      ),
    );
  }

  Widget _method(List<String> branches) {
    final tr = widget.loc.tr;
    return DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: model.branch ?? '',
      decoration: InputDecoration(
        labelText: tr('delivery_method'),
        prefixIcon: Icon(
            model.branch == null
                ? Icons.home_outlined
                : Icons.storefront_outlined,
            size: 20),
      ),
      items: [
        DropdownMenuItem(
            value: '',
            child: Text(tr('home_delivery'), overflow: TextOverflow.ellipsis)),
        for (final name in <String>{
          ...branches,
          if (model.branch case final branch?) branch
        })
          DropdownMenuItem(
              value: name,
              child: Text('${tr('branch_pickup')} · $name',
                  overflow: TextOverflow.ellipsis)),
      ],
      onChanged: (value) => _change(model.orders, value == '' ? null : value),
    );
  }

  List<Widget> _results(List<CarrierQuote> quotes) {
    final tr = widget.loc.tr;
    final hasRates = quotes.any(_canCheckout);
    return [
      SizedBox(key: _resultTarget, height: 2),
      if (quotes.isEmpty)
        Text(tr('no_live_rates'), style: const TextStyle(fontSize: 13))
      else ...[
        if (quotes.length > 1)
          Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(tr('sort_rates'),
                    style: const TextStyle(
                        color: PortalStyle.muted, fontSize: 13)),
                for (final fastest in [false, true])
                  ChoiceChip(
                    showCheckmark: false,
                    selectedColor: PortalStyle.ink,
                    backgroundColor: Colors.white,
                    side: BorderSide.none,
                    shape: const StadiumBorder(),
                    labelStyle: TextStyle(
                        color: model.fastest == fastest
                            ? Colors.white
                            : PortalStyle.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 13),
                    label: Text(tr(fastest ? 'fastest' : 'cheapest')),
                    selected: model.fastest == fastest,
                    onSelected: (_) {
                      model.sort(fastest);
                      if (widget.selection case final choice?) {
                        widget.onSelect?.call((
                          stop: choice.stop,
                          options: choice.options,
                          fastest: fastest,
                        ));
                      }
                    },
                  ),
              ]),
        if (hasRates && widget.choosePickup != null)
          OutlinedButton.icon(
            onPressed: widget.choosePickup,
            icon: const Icon(Icons.pin_drop_outlined),
            label: Text(tr('choose_live_pickup')),
          ),
        if (!hasRates)
          Text(tr('preview_only'), style: const TextStyle(fontSize: 12))
        else if (_choiceChanged && widget.selection == null)
          Semantics(liveRegion: true, child: Text(tr('rates_choice_changed'))),
        RateOptions(
          loc: widget.loc,
          quotes: quotes,
          selected: widget.selection?.stop.rate,
          available: (quote) =>
              widget.choosePickup == null && _canCheckout(quote),
          onSelected: _checkout,
        ),
      ],
    ];
  }

  void _change(int count, String? branch) {
    if (model.orders == count && model.branch == branch) return;
    _choiceChanged = false;
    if (model.orders != count) widget.onCountChanged?.call(count);
    widget.onInvalidate?.call();
    model.change(count: count, pickup: branch);
    if (_automatic) model.scheduleComparison();
  }

  Widget _step(int delta) {
    final count = model.orders + delta;
    return IconButton(
      tooltip: widget.loc.tr(delta < 0 ? 'remove_parcel' : 'add_parcel'),
      onPressed: count < 1 || count > NewShipmentController.maxOrders
          ? null
          : () => _change(count, model.branch),
      icon:
          Icon(delta < 0 ? Icons.remove_rounded : Icons.add_rounded, size: 20),
      color: PortalStyle.blue,
    );
  }

  Widget _retry(VoidCallback retry,
          {Key? key, String message = 'request_failed'}) =>
      Column(key: key, children: [
        Semantics(
            liveRegion: true,
            child: Text(widget.loc.tr(message), textAlign: TextAlign.center)),
        TextButton.icon(
            onPressed: retry,
            icon: const Icon(Icons.refresh),
            label: Text(widget.loc.tr('retry'))),
      ]);

  bool _canCheckout(CarrierQuote quote) =>
      quote.priceBaisa != null &&
      quote.canCheckout(pickup: model.branch != null);

  void _checkout(CarrierQuote quote) {
    final quotes = model.data;
    if (widget.choosePickup != null ||
        quotes == null ||
        !quotes.contains(quote) ||
        !_canCheckout(quote) ||
        widget.selection?.stop.rate == quote) {
      return;
    }
    final stop = CheckoutStop(
        rate: quote,
        branch: model.branch,
        count: model.orders,
        to: widget.to,
        address: widget.address);
    if (widget.onSelect case final onSelect?) {
      _choiceChanged = false;
      onSelect((
        stop: stop,
        options: List.unmodifiable(quotes),
        fastest: model.fastest,
      ));
      return;
    }
    final checkout = CashCheckout.forStops(
      widget.client,
      from: widget.from,
      pickup: NewShipmentController.coordinates(widget.from),
      stops: [stop],
    );
    Navigator.push<void>(
      context,
      MaterialPageRoute(
          builder: (_) => CashCheckoutScreen(widget.loc, checkout)),
    );
  }
}
