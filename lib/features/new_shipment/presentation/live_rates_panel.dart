import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/portal_style.dart';
import '../../../core/utils/load_state.dart';
import '../../../shared/widgets/oman_route_map.dart';
import '../../branches/domain/branch.dart';
import '../data/cash_checkout.dart';
import '../domain/carrier_quote.dart';
import '../domain/oman_place.dart';
import '../domain/pickup_branches.dart';
import 'cash_checkout_screen.dart';
import 'new_shipment_controller.dart';
import 'rate_card.dart';
import 'delivery_methods.dart';
import 'rate_query_details.dart';

/// Keep the alternatives when switching recipients. Only the selected stop
/// goes to checkout, where the server checks the price again.
typedef RateSelection = ({
  CheckoutStop stop,
  List<CarrierQuote> options,
  RateSort sortBy
});

/// The action bar and the rate cards must agree on what is bookable.
enum RateAvailability { loading, available, empty, preview, failed, outside }

/// Only an identified server rate can start checkout for this route.
class LiveRatesPanel extends StatefulWidget {
  const LiveRatesPanel({
    required this.loc,
    required this.client,
    required this.from,
    required this.to,
    required this.route,
    required this.address,
    this.selectedPlace,
    this.selectedPickup,
    required this.branches,
    required this.retryBranches,
    this.choosePickup,
    this.initialCount = 1,
    this.maxCount = NewShipmentController.maxOrders,
    this.initialBranch,
    this.onBranchChanged,
    this.onCountChanged,
    this.selection,
    this.onSelect,
    this.onInvalidate,
    this.onAvailabilityChanged,
    super.key,
  });

  final AppLocaleController loc;
  final ApiClient client;
  final LatLng from, to;
  final String address;
  final Place? selectedPlace, selectedPickup;
  final OmanRouteResult? route;
  final LoadState<List<Branch>> branches;
  final Branch? initialBranch;
  final ValueChanged<Branch?>? onBranchChanged;
  final int maxCount;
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
  final ValueChanged<RateAvailability>? onAvailabilityChanged;

  @override
  LiveRatesPanelState createState() => LiveRatesPanelState();
}

class LiveRatesPanelState extends State<LiveRatesPanel> {
  late final model = NewShipmentController(widget.client,
      from: widget.from,
      to: widget.to,
      distinctAreas:
          distinctNamedAreas(widget.selectedPickup, widget.selectedPlace));
  final _resultTarget = GlobalKey();
  bool _choiceChanged = false;
  late Branch? _selected = widget.initialBranch;
  PickupBranches? _ranking;

  PickupBranches get _pickup {
    final rows = widget.branches.data ?? const <Branch>[];
    final cached = _ranking;
    if (cached != null &&
        identical(cached.directory, rows) &&
        cached.receiver == widget.to &&
        cached.place == widget.selectedPlace) {
      return cached;
    }
    return _ranking = PickupBranches(rows, widget.to, widget.selectedPlace);
  }

  // Keep a deliberate selection by ID, even when a nearer branch appears.
  // A directory refresh must not put stale pins back into the options.
  Branch? get _branch {
    final selected = _selected;
    return selected == null ? null : _pickup.current(selected) ?? selected;
  }

  bool get _automatic => widget.onSelect != null && widget.choosePickup == null;

  @override
  void initState() {
    super.initState();
    if (widget.selection case final selection?) {
      model.change(
          count: selection.stop.count,
          pickup: selection.stop.branch,
          pickupId: selection.stop.rate.branchId);
      model.data = List.of(selection.options);
      model.sort(selection.sortBy);
    } else {
      model.change(
          count: widget.initialCount,
          pickup: _branch?.choiceLabel,
          pickupId: _branch?.numericId);
      if (_automatic) model.scheduleComparison();
    }
    model.addListener(_reconcileSelection);
    model.addListener(_publishAvailability);
    _publishAvailability();
  }

  RateAvailability get _availability {
    final quotes = model.data;
    if (quotes != null && quotes.any(_canCheckout)) {
      return RateAvailability.available;
    }
    if (model.busy || model.scheduled) return RateAvailability.loading;
    if (model.outsideArea) return RateAvailability.outside;
    if (model.failed) return RateAvailability.failed;
    if (quotes == null) return RateAvailability.loading;
    return quotes.isEmpty ? RateAvailability.empty : RateAvailability.preview;
  }

  RateAvailability? _reported;
  void _publishAvailability() {
    if (widget.onAvailabilityChanged == null || !_automatic) return;
    // A route can change while its old request is completing. Only report
    // the result that this panel is actually displaying after the rebuild.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_automatic) return;
      final current = _availability;
      if (current == _reported) return;
      _reported = current;
      widget.onAvailabilityChanged?.call(current);
    });
  }

  // Successful refreshes replace the quote objects. Keep the customer's
  // choice only if the same bookable service still has the same terms.
  void _reconcileSelection() {
    final old = widget.selection?.stop.rate;
    final quotes = model.data;
    if (model.outsideArea && old != null) {
      widget.onInvalidate?.call();
      return;
    }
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
  Future<void> revealRates({bool refresh = false}) async {
    if (!_automatic || widget.selection != null) return;
    if (refresh || (model.data == null && !model.failed)) {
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
    final sameStop = model.sameStop;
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
            if (branches.busy) const LinearProgressIndicator() else _method(),
            if (_branch case final branch?)
              Text(_branchSummary(branch),
                  style: const TextStyle(fontSize: 13, color: PortalStyle.ink)),
            const SizedBox(height: 6),
            Row(children: [
              const Spacer(),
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
            if (model.orders >= widget.maxCount)
              Text(tr('checkout_limit'))
            else if (widget.maxCount < NewShipmentController.maxOrders ||
                model.orders >= 90)
              Text(widget.loc.tr('parcel_capacity_remaining',
                  params: {'count': '${widget.maxCount - model.orders}'})),
            if (model.busy || model.scheduled)
              LinearProgressIndicator(
                  semanticsLabel: tr('loading_rates'),
                  borderRadius: BorderRadius.circular(8))
            else if (model.outsideArea)
              Text(tr('outside_booking_area'), key: _resultTarget)
            else if (model.failed)
              _retry(model.compare,
                  key: model.data == null ? _resultTarget : null,
                  message: model.data == null
                      ? 'request_failed'
                      : 'rates_refresh_failed')
            else if (!_automatic)
              FilledButton(
                  onPressed: model.compare, child: Text(tr('compare'))),
            if (model.data != null || model.sortBy == RateSort.nearest)
              ..._results(model.data),
            if (kDebugMode)
              if (model.lastQuery case final query?)
                RateQueryDetails(widget.loc, widget.client, query,
                    model.data?.where(_canCheckout).length ?? 0),
          ],
        ]),
      ),
    );
  }

  bool get _approximate =>
      widget.selectedPlace?.approximate == true &&
      widget.selectedPlace?.explicitPin != true;

  String _distanceText(double km) =>
      '${_approximate ? '≈' : ''}${km.toStringAsFixed(1)}';

  String _branchSummary(Branch branch) {
    final km = _pickup.km(branch);
    return widget.loc.tr('branch_route_summary', params: {
      'branch': branch.choiceLabel,
      'address': widget.address,
      'distance': km == null
          ? widget.loc.tr('branch_no_pin')
          : '${_distanceText(km)} ${widget.loc.tr('km')}',
    });
  }

  Widget _method() {
    final options = _pickup.options;
    return Column(children: [
      DeliveryMethods(widget.loc,
          pickup: _branch != null,
          allowBranch: options.isNotEmpty, onChange: (pickup) {
        if (pickup == (_branch != null)) return;
        _change(model.orders, pickup ? options.first : null);
      }),
      if (_branch != null &&
          (options.length > 1 ||
              (options.isNotEmpty && _pickup.current(_branch!) == null)))
        Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
                key: const ValueKey('change-branch'),
                icon: const Icon(Icons.swap_horiz, size: 18),
                label: Text(widget.loc.tr('branch_switch')),
                onPressed: chooseBranch)),
    ]);
  }

  Future<void> chooseBranch() async {
    final options = _pickup.options;
    if (options.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.loc.tr('rates_try_home'))));
      return;
    }
    final chosen = await showModalBottomSheet<Branch>(
        context: context,
        useSafeArea: true,
        builder: (context) => ListView.builder(
            shrinkWrap: true,
            itemCount: options.length,
            itemBuilder: (context, index) {
              final item = options[index];
              return _branchTile(
                  item, index, () => Navigator.pop(context, item));
            }));
    if (mounted && chosen != null) {
      final current = _pickup.current(chosen);
      if (current == null) return;
      _change(model.orders, current);
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) await Scrollable.ensureVisible(context, alignment: 0);
    }
  }

  Widget _branchTile(Branch item, int index, VoidCallback onTap,
          {bool inline = false}) =>
      ListTile(
          key: ValueKey(inline ? 'near-${item.choiceKey}' : item.choiceKey),
          title: Text(item.choiceLabel),
          selected: item.choiceKey == _branch?.choiceKey,
          subtitle: Text(_distanceLabel(item, nearest: index == 0)),
          onTap: onTap);

  String _distanceLabel(Branch branch, {bool nearest = false}) {
    final km = _pickup.km(branch);
    if (km == null) return widget.loc.tr('branch_no_pin');
    final text =
        widget.loc.tr('branch_distance', params: {'n': _distanceText(km)});
    return nearest ? '${widget.loc.tr('branch_nearest')} · $text' : text;
  }

  String _route(CarrierQuote quote) {
    final destination = _branch!;
    final candidates = (widget.branches.data ?? const <Branch>[])
        .where((b) =>
            b.point != null &&
            (b.carrierIds.isNotEmpty
                ? b.carrierIds.contains(quote.carrierId)
                : b.companies.contains(quote.carrier)))
        .toList()
      ..sort((a, b) => PickupBranches.distance(widget.from, a.point!)
          .compareTo(PickupBranches.distance(widget.from, b.point!)));
    final tr = widget.loc.tr;
    final from = candidates.isEmpty ? '—' : candidates.first.label;
    return '${tr("branch_origin")} · $from → ${tr("branch_receive")} ${destination.label}\n${_distanceLabel(destination)}';
  }

  Future<void> _chooseRate(CarrierQuote quote) async {
    final branch = _branch;
    if (branch != null) {
      final tr = widget.loc.tr;
      final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
                scrollable: true,
                title: Text(tr('confirm_branch_pickup')),
                content: Text(_branchSummary(branch)),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(dialog),
                      child: Text(tr('close'))),
                  FilledButton(
                      onPressed: () => Navigator.pop(dialog, true),
                      child: Text(tr('use_branch'))),
                ],
              ));
      if (!mounted || confirmed != true || _branch != branch) return;
    }
    _checkout(quote);
  }

  List<Widget> _results(List<CarrierQuote>? quotes) {
    final tr = widget.loc.tr;
    final nearest = model.sortBy == RateSort.nearest;
    final current = _branch?.choiceKey;
    return [
      SizedBox(key: _resultTarget, height: 2),
      if ((quotes?.length ?? 0) > 1 || current != null)
        Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(tr('sort_rates'),
                  style:
                      const TextStyle(color: PortalStyle.muted, fontSize: 13)),
              for (final order in RateSort.values)
                if (order != RateSort.nearest || _branch != null)
                  ChoiceChip(
                    key: ValueKey('sort-${order.name}'),
                    showCheckmark: false,
                    selectedColor: PortalStyle.ink,
                    backgroundColor: Colors.white,
                    side: BorderSide.none,
                    shape: const StadiumBorder(),
                    labelStyle: TextStyle(
                        color: model.sortBy == order
                            ? Colors.white
                            : PortalStyle.ink,
                        fontWeight: FontWeight.w700,
                        fontSize: 13),
                    label: Text(tr(order.name)),
                    selected: model.sortBy == order,
                    onSelected: (_) {
                      model.sort(order);
                      final choice = widget.selection;
                      if (choice != null &&
                          quotes != null &&
                          quotes.contains(choice.stop.rate)) {
                        widget.onSelect?.call((
                          stop: choice.stop,
                          options: List.unmodifiable(quotes),
                          sortBy: order,
                        ));
                      }
                    },
                  ),
            ]),
      // All rates in one response share a branch. Reuse the receiver's
      // ranked directory and never show one branch's prices under another.
      if (nearest && _pickup.options.isNotEmpty)
        Material(
          type: MaterialType.transparency,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (final (index, branch) in _pickup.options.indexed) ...[
              _branchTile(branch, index, () => _change(model.orders, branch),
                  inline: true),
              if (current == branch.choiceKey && quotes != null)
                ..._offers(quotes),
            ]
          ]),
        )
      else if (quotes != null)
        ..._offers(quotes),
    ];
  }

  List<Widget> _offers(List<CarrierQuote> quotes) {
    if (quotes.isEmpty) return [_emptyRates()];
    final tr = widget.loc.tr;
    final hasRates = quotes.any(_canCheckout);
    return [
      if (hasRates && widget.choosePickup != null)
        OutlinedButton.icon(
          onPressed: widget.choosePickup,
          icon: const Icon(Icons.pin_drop_outlined),
          label: Text(tr('choose_live_pickup')),
        ),
      if (quotes.any((quote) => !quote.supportsPrecision(model.orders)))
        Text(tr('checkout_precision'), style: const TextStyle(fontSize: 12)),
      if (!hasRates)
        Text(tr('preview_only'), style: const TextStyle(fontSize: 12))
      else if (_choiceChanged && widget.selection == null)
        Semantics(liveRegion: true, child: Text(tr('rates_choice_changed'))),
      RateOptions(
        loc: widget.loc,
        quotes: quotes,
        branchRoute: _branch == null ? null : _route,
        selected: widget.selection?.stop.rate,
        available: (quote) =>
            widget.choosePickup == null && _canCheckout(quote),
        onSelected: _chooseRate,
      ),
    ];
  }

  Widget _emptyRates() {
    final tr = widget.loc.tr;
    final alternatives = widget.branches.data?.isNotEmpty == true;
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.info_outline, size: 20, color: PortalStyle.blue),
          const SizedBox(width: 8),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(tr('no_live_rates'),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(tr(_branch != null
                  ? 'rates_try_home'
                  : alternatives
                      ? 'rates_try_branch'
                      : 'rates_try_later')),
            ]),
          ),
        ]),
      ),
    );
  }

  void _change(int count, Branch? branch) {
    if (model.orders == count && _branch == branch) return;
    _choiceChanged = false;
    final changedMethod = _branch != branch;
    if (changedMethod) {
      _selected = branch;
      widget.onBranchChanged?.call(branch);
    }
    if (model.orders != count) widget.onCountChanged?.call(count);
    widget.onInvalidate?.call();
    model.change(
        count: count, pickup: branch?.choiceLabel, pickupId: branch?.numericId);
    if (changedMethod) {
      model.compare();
    } else if (_automatic) {
      model.scheduleComparison();
    }
  }

  Widget _step(int delta) {
    final count = model.orders + delta;
    return IconButton(
      tooltip: widget.loc.tr(delta < 0 ? 'remove_parcel' : 'add_parcel'),
      onPressed: count < 1 || (delta > 0 && count > widget.maxCount)
          ? null
          : () => _change(count, _branch),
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
      quote.supportsPrecision(model.orders) &&
      (_selected == null || _pickup.current(_selected!) != null) &&
      (model.branchId == null || model.branchId == quote.branchId) &&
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
        branchConfirmed: _branch != null,
        branchDistanceKm: _branch == null ? null : _pickup.km(_branch!),
        count: model.orders,
        to: widget.to,
        selectedPlace: widget.selectedPlace,
        address: widget.address);
    if (widget.onSelect case final onSelect?) {
      _choiceChanged = false;
      onSelect((
        stop: stop,
        options: List.unmodifiable(quotes),
        sortBy: model.sortBy,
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
