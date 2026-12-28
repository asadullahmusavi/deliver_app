import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/live_scope.dart';
import '../../../core/theme/portal_style.dart';
import '../../../core/utils/load_state.dart';
import '../../../shared/widgets/oman_route_map.dart';
import '../../../shared/widgets/portal_brand.dart';
import '../../../shared/widgets/preview_badge.dart';
import '../../branches/data/branches_repository_impl.dart';
import '../../branches/domain/branch.dart';
import '../../engagement/presentation/merchant_signup.dart';
import '../../engagement/presentation/shipment_actions.dart';
import '../../shipments/domain/shipments_repository.dart';
import '../../shipments/presentation/booking_history_screen.dart';
import '../../shipments/presentation/tracking_field.dart';
import '../data/booking_recovery.dart';
import '../data/cash_checkout.dart';
import '../domain/booking_estimate.dart';
import '../domain/checkout_draft.dart';
import '../domain/order_draft.dart';
import 'carrier_panel.dart';
import 'cash_checkout_screen.dart';
import 'live_rates_panel.dart';
import 'new_shipment_controller.dart';
import 'order_review.dart';
import 'place_picker.dart';
import 'planner_layout.dart';
import 'recipient_fields.dart';
import 'review_footer.dart';
import 'route_editor.dart';
import 'shipment_announcements.dart';
import 'shipping_guide.dart';
import 'shipping_tour.dart';

class NewShipmentScreen extends StatefulWidget {
  const NewShipmentScreen(
      {required this.client,
      required this.loc,
      required this.branches,
      required this.shipments,
      required this.openAi,
      required this.openBranches,
      this.secureCheckout = false,
      super.key});
  final VoidCallback openAi, openBranches;
  final ShipmentsRepository shipments;
  final ApiClient client;
  final bool secureCheckout;
  final AppLocaleController loc;
  final BranchesRepositoryImpl branches;

  @override
  State<NewShipmentScreen> createState() => _NewShipmentScreenState();
}

class _NewShipmentScreenState extends State<NewShipmentScreen> {
  // Live quotes share the map stops only. Cash checkout has its own
  // recipient, payment and server-issued price, separate from the preview.
  var draft = DemoBasket();
  var pickupDraft = PickupDraft();
  CashCheckout? pendingBooking;
  bool reviewing = false;
  bool recoveryPending = false;
  int get _parcelCount =>
      draft.orders.fold(0, (sum, order) => sum + order.parcelCount);
  final removed =
      <({int index, OrderDraft order, RateSelection? choice, LatLng origin})>[];
  final selections = <OrderDraft, RateSelection>{};
  final branches = LoadState<List<Branch>>();
  OmanRouteResult? route;

  @override
  void initState() {
    super.initState();
    if (!widget.branches.demo) {
      loadBranches();
      if (widget.secureCheckout) _checkUnfinished();
    }
  }

  Future<void> loadBranches() => branches.run(widget.branches.directory);

  Future<void> _checkUnfinished() async {
    try {
      final account = await BookingRecovery.open(widget.client);
      if (await account.pending() != null && mounted && !reviewing) {
        setState(() => recoveryPending = true);
      }
    } on Exception {
      // An unavailable account service must not prevent planning. Check again
      // before opening checkout, even if this startup read failed.
    }
  }

  Future<void> _resolvePrevious(BookingRecovery account, String id) async {
    final batch = await account.receipt(id);
    if (!mounted) return;
    final tr = widget.loc.tr;
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          scrollable: true,
          title: Text(tr('recover_heading')),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(tr(batch == null ? 'recover_missing' : 'recover_existing')),
              if (batch != null) SelectableText(batch, textDirection: TextDirection.ltr),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialog, false),
                child: Text(tr('close'))),
            FilledButton(onPressed: () => Navigator.pop(dialog, true),
                child: Text(tr(batch == null ? 'recover_continue' : 'booking_history'))),
          ],
        ));
    if (confirmed != true || !mounted) return;
    await account.clear(id);
    if (!mounted) return;
    setState(() => recoveryPending = false);
    if (batch != null) {
      await Navigator.push<void>(context,
          MaterialPageRoute<void>(builder: (_) =>
              BookingHistoryScreen(client: widget.client, loc: widget.loc,
                  batchId: batch)));
    }
  }

  final targets = ShippingTargets();
  DemoBasket? example;
  DemoBasket get basket => example ?? draft;

  final guideKey = GlobalKey();
  bool guideVisible = true;

  Future<void> showGuide() async {
    FocusScope.of(context).unfocus();
    setState(() {
      guideVisible = true;
      expanded = true;
    });
    await WidgetsBinding.instance.endOfFrame;
    final target = guideKey.currentContext;
    if (target != null && target.mounted) {
      await Scrollable.ensureVisible(target,
          duration: MediaQuery.disableAnimationsOf(target)
              ? Duration.zero
              : const Duration(milliseconds: 260));
    }
  }

  Widget plannerHeading(bool wide, bool touring) {
    final tr = widget.loc.tr;
    final title = Semantics(
      header: true,
      child: Text(tr('nav_new_shipment'),
          key: const ValueKey('planner-title'),
          style: const TextStyle(
              fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: -.4)),
    );
    final controls = Row(mainAxisSize: MainAxisSize.min, children: [
      if (!touring)
        Flexible(child: ShipmentActions(widget.loc, ratingOnly: true)),
      IconButton(
          tooltip: tr('guide_title'),
          icon: const Icon(Icons.help_outline_rounded, color: PortalStyle.blue),
          onPressed: touring ? null : showGuide),
      if (!wide)
        IconButton(
            onPressed: () => setState(() => expanded = !expanded),
            tooltip: tr(expanded ? 'from_map' : 'expand'),
            icon: Icon(expanded ? Icons.map_outlined : Icons.expand_less)),
    ]);
    return LayoutBuilder(builder: (context, box) {
      // Give the heading a full line before wrapping a word on narrow screens.
      if (box.maxWidth < MediaQuery.textScalerOf(context).scale(21) * 16.5) {
        return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              title,
              Align(alignment: AlignmentDirectional.centerEnd, child: controls)
            ]);
      }
      return Row(children: [
        Expanded(child: title),
        ConstrainedBox(
            constraints: BoxConstraints(maxWidth: box.maxWidth * .57),
            child: controls)
      ]);
    });
  }

  Future<void> startTour() async {
    if (example != null) return;
    FocusScope.of(context).unfocus();
    final offset = panel.hasClients ? panel.offset : 0.0;
    final wasExpanded = expanded;
    final wasMoving = movingOrigin;
    setState(() {
      example = DemoBasket();
      expanded = true;
      movingOrigin = false;
    });
    try {
      await showShippingTour(context, widget.loc, targets, () {
        if (!mounted) return;
        setState(() {
          example!.current
            ..address = widget.loc.tr('qurum')
            ..destination = const LatLng(23.613, 58.484)
            ..pickup = true;
        });
      });
    } finally {
      if (mounted) {
        setState(() {
          example = null;
          expanded = wasExpanded;
          movingOrigin = wasMoving;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && panel.hasClients) {
            panel.jumpTo(
                offset.clamp(0.0, panel.position.maxScrollExtent).toDouble());
          }
        });
      }
    }
  }

  LatLng origin = const LatLng(23.556, 58.405);
  String? pickup;
  bool movingOrigin = false;
  bool expanded = false;
  final panel = ScrollController();
  final offers = GlobalKey();
  var ratesKey = GlobalKey<LiveRatesPanelState>();
  RateAvailability availability = RateAvailability.loading;
  bool get needsRateHelp =>
      availability == RateAvailability.empty ||
      availability == RateAvailability.failed ||
      availability == RateAvailability.preview;

  void resetRoute() {
    // Retire in-flight rate requests whenever the active stop or pin changes.
    ratesKey = GlobalKey<LiveRatesPanelState>();
    availability = RateAvailability.loading;
    route = null;
  }

  @override
  void dispose() {
    branches.dispose();
    panel.dispose();
    super.dispose();
  }

  void setPoint(LatLng point, [String? name]) {
    final placingPickup = movingOrigin;
    final liveBooking = !widget.branches.demo &&
        example == null &&
        LiveScope.maybeOf(context) != null;
    setState(() {
      if (point != (movingOrigin ? origin : basket.current.destination)) {
        resetRoute();
      }
      final label = name ?? NewShipmentController.coordinates(point);
      if (movingOrigin) {
        if (origin != point) {
          selections.clear();
          pickupDraft.details = '';
        }
        origin = point;
        pickup = label;
        movingOrigin = false;
      } else {
        if (basket.current.destination != point) {
          basket.current.liveRecipient.details = '';
        }
        if (basket.current.destination != point ||
            basket.current.address != label) {
          selections.remove(basket.current);
        }
        basket.current.destination = point;
        basket.current.address = label;
        // On a live order the map center is not a pickup. After the first
        // destination tap, the next tap should fill the remaining stop.
        if (liveBooking && pickup == null) movingOrigin = true;
      }
    });
    if (liveBooking && (pickup == null || basket.current.destination == null)) {
      edit(pickup == null);
    } else if (!placingPickup || liveBooking) {
      reveal();
    }
  }

  void edit(bool originSelected) {
    setState(() {
      movingOrigin = originSelected;
      expanded = false;
    });
    if (panel.hasClients) panel.jumpTo(0);
  }

  void destination(LatLng value, [String? label]) {
    movingOrigin = false;
    setPoint(value, label);
  }

  Future<void> pick(bool link, {String? title}) async {
    final result = await showDialog<Place>(
      context: context,
      builder: (_) => PlacePicker(widget.loc, link, title: title),
    );
    if (!mounted || result == null) return;
    if (movingOrigin) {
      setPoint(result.point, result.name);
    } else {
      destination(result.point, result.name);
    }
  }

  Future<void> review({bool chooseSampleCarrier = false}) async {
    final done = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => OrderReview(
              widget.loc, basket, pickup ?? widget.loc.tr('home_bawshar'),
              chooseSampleCarrier: chooseSampleCarrier),
        ));
    if (mounted && done == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.loc.tr('demo_done'))),
      );
    }
    if (mounted) setState(() {});
  }

  void removeOrder(int i) {
    if (basket.orders.length < 2) return;
    setState(() {
      final order = basket.orders[i];
      removed.add((
        index: i,
        order: order,
        choice: selections.remove(order),
        origin: origin
      ));
      final previous = basket.current;
      basket.remove(i);
      if (previous != basket.current) resetRoute();
    });
  }

  void undoRemoval() {
    if (removed.isEmpty) return;
    if (!widget.branches.demo &&
        _parcelCount + removed.last.order.parcelCount > NewShipmentController.maxOrders) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.loc.tr('checkout_limit'))));
      return;
    }
    setState(() {
      final last = removed.removeLast();
      basket.orders.insert(last.index, last.order);
      basket.active = last.index;
      if (last.origin == origin && last.choice != null) {
        selections[last.order] = last.choice!;
      }
      movingOrigin = false;
      resetRoute();
    });
  }

  Future<void> reviewBooking(ApiClient client) async {
    if (reviewing) return;
    setState(() => reviewing = true);
    late final CashCheckout checkout;
    int? editPoint;
    try {
      BookingRecovery? account;
      if (pendingBooking == null && widget.secureCheckout) {
        try {
          account = await BookingRecovery.open(client);
          final previous = await account.pending();
          if (!mounted) return;
          if (previous != null) {
            setState(() => recoveryPending = true);
            await _resolvePrevious(account, previous);
            return;
          }
          if (recoveryPending) {
            setState(() => recoveryPending = false);
            return;
          }
        } on Exception {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(widget.loc.tr('recovery_failed'))));
          }
          return;
        }
      }
      // Account recovery may finish after the customer changed the route.
      if (!mounted || (pendingBooking == null &&
          (pickup == null || incompleteOrder >= 0 ||
              draft.orders.any((o) => !selections.containsKey(o))))) {
        return;
      }
      checkout = pendingBooking ??
          CashCheckout.forStops(client,
              recovery: account,
              from: origin,
              pickup: pickup!,
              stops: [for (final order in draft.orders) selections[order]!.stop]);
      await Navigator.push<void>(
          context,
          MaterialPageRoute(
            builder: (_) => CashCheckoutScreen(widget.loc, checkout,
                pickupDraft: pickupDraft,
                recipients: [
                  for (final order in draft.orders) order.liveRecipient
                ],
                onChangePoint: (index) => editPoint = index ?? -1),
          ));
    } finally {
      if (mounted) setState(() => reviewing = false);
    }
    if (!mounted) return;
    setState(() {
      pendingBooking =
          checkout.submitted && checkout.batchId == null ? checkout : null;
      if (checkout.batchId != null) {
        selections.clear();
        removed.clear();
        draft = DemoBasket();
        pickupDraft = PickupDraft();
        resetRoute();
        expanded = false;
        movingOrigin = false;
      }
    });
    if (editPoint case final index?) {
      if (index >= 0 && index != draft.active) {
        resetRoute();
        draft.active = index;
      }
      edit(index < 0);
    }
  }

  // Keep the action visible and lead the customer to the first missing detail.
  int get incompleteOrder {
    final hasPickup = pickup != null || widget.branches.demo || example != null;
    return basket.orders.indexWhere((order) =>
        order.destination == null ||
        (hasPickup && order.destination == origin));
  }

  void chooseDestination() {
    final index = incompleteOrder;
    if (index < 0) return;
    if (index != basket.active) resetRoute();
    basket.active = index;
    edit(false);
    pick(false, title: widget.loc.tr('set_destination'));
  }

  void choosePickup() {
    edit(true);
    pick(false, title: widget.loc.tr('set_pickup'));
  }

  Future<void> showRates(int index, {bool refresh = false}) async {
    FocusScope.of(context).unfocus();
    final order = draft.orders[index];
    setState(() {
      if (draft.active != index) resetRoute();
      draft.active = index;
      expanded = true;
    });
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || basket.current != order || selections.containsKey(order)) {
      return;
    }
    await ratesKey.currentState?.revealRates(refresh: refresh);
  }

  Widget bookingFooter(ApiClient client) {
    final tr = widget.loc.tr;
    if (recoveryPending && pendingBooking == null) {
      return ReviewFooter(
        loc: widget.loc,
        count: 0,
        hint: tr('recover_heading'),
        actionLabel: tr('recover_check'),
        onReview: reviewing ? null : () => reviewBooking(client),
      );
    }
    if (pendingBooking != null) {
      return ReviewFooter(
        loc: widget.loc,
        count: pendingBooking!.count,
        hint: tr('checkout_unconfirmed'),
        actionLabel: tr('resume_checkout'),
        onReview: () => reviewBooking(client),
      );
    }
    final missingRate =
        draft.orders.indexWhere((order) => !selections.containsKey(order));
    final count = selections.values
        .fold<int>(0, (sum, choice) => sum + choice.stop.count);
    final incomplete = incompleteOrder;
    String? hint, label;
    final VoidCallback? action;
    if (incomplete >= 0) {
      hint = tr(draft.orders[incomplete].destination == null
          ? 'set_destination'
          : 'same_points');
      label = tr('set_destination');
      action = chooseDestination;
    } else if (pickup == null) {
      label = hint = tr('set_pickup');
      action = choosePickup;
    } else if (missingRate >= 0) {
      // Selecting a pin for editing does not erase the confirmed address.
      final number = {'n': '${missingRate + 1}'};
      if (missingRate != draft.active) {
        label = hint = tr('view_rates_for', params: number);
        action = () => showRates(missingRate);
      } else if (availability == RateAvailability.loading) {
        label = hint = tr('loading_rates');
        action = null;
      } else if (availability == RateAvailability.outside) {
        label = hint = tr('edit_route');
        action = () => edit(false);
      } else if (needsRateHelp) {
        label = tr('refresh_rates');
        hint = tr(availability == RateAvailability.failed
            ? 'rates_failed_short'
            : 'rates_empty_short');
        action = () => showRates(missingRate, refresh: true);
      } else {
        label = hint = tr('choose_rate_for', params: number);
        action = () => showRates(missingRate);
      }
    } else if (count > NewShipmentController.maxOrders) {
      hint = tr('checkout_limit');
      label = tr('parcel_limit');
      action = null;
    } else {
      action = reviewing ? null : () => reviewBooking(client);
    }
    final estimate = hint == null
        ? BookingEstimate.fromStops(
            selections.values.map((choice) => choice.stop))
        : null;
    return ReviewFooter(
        loc: widget.loc,
        count: count,
        hint: hint,
        actionLabel: label,
        points: estimate?.points,
        totalBaisa: estimate?.totalBaisa,
        pickupBaisa: estimate?.pickupBaisa,
        onReview: action);
  }

  Widget sampleCarriers(OrderDraft order, bool live) => CarrierPanel(
      widget.loc,
      order,
      (branch) => setState(() {
            order.pickup = branch;
            if (!branch && order.carrier == 'Genakom VIP') {
              order.carrier = 'Daleeli';
            }
          }),
      (carrier) => setState(() => order.carrier = carrier),
      preview: live,
      selectedKey: targets[ShippingStep.courier]);

  void openAnnouncement(Announcement item) {
    final loc = widget.loc;
    switch (item) {
      case Announcement.start:
      case Announcement.vip:
        if (LiveScope.maybeOf(context) != null) {
          pick(false);
          return;
        }
        // Sample routes are offered only while the current destination is blank.
        if (item == Announcement.vip) {
          basket.current
            ..pickup = true
            ..carrier = 'Genakom VIP';
        }
        destination(const LatLng(23.613, 58.484), loc.tr('qurum'));
      case Announcement.merchant:
        showMerchantSignup(context, loc);
      case Announcement.ai:
        widget.openAi();
      case Announcement.partners:
        widget.openBranches();
      case Announcement.charity:
      case Announcement.rewards:
        showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
                  insetPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
                  scrollable: true,
                  title: Text(loc.tr(item.label)),
                  content: SizedBox(
                      width: 380,
                      child: item == Announcement.rewards
                          ? RewardsCard(loc)
                          : Text(loc.tr('notice_charity_info'))),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(loc.tr('close')))
                  ],
                ));
    }
  }

  void reveal() {
    setState(() => expanded = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = offers.currentContext;
      if (target != null) {
        Scrollable.ensureVisible(target,
            duration: const Duration(milliseconds: 260));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    final order = basket.current;
    final point = order.destination;
    final wide = PortalStyle.sidePanel(MediaQuery.sizeOf(context));
    final touring = example != null;
    final live = !widget.branches.demo && !touring;
    final branch = live ? order.liveBranch : null;
    final branchPoint = branch?.point;
    final canAdd = !live || _parcelCount < NewShipmentController.maxOrders;
    final from = touring ? const LatLng(23.556, 58.405) : origin;
    final client = live ? LiveScope.maybeOf(context) : null;
    final pickupName = (touring ? null : pickup) ??
        tr(client == null ? 'home_bawshar' : 'set_pickup');
    final pending = client != null && pendingBooking != null;
    final panelKey = ratesKey;
    final hasPickup = client == null || pickup != null;
    final footer = client != null
        ? bookingFooter(client)
        : ReviewBar(widget.loc, basket,
            basket.orders.any((o) => o.destination == from), review,
            preview: live,
            actionKey: targets[ShippingStep.review],
            onMissingStop: chooseDestination);
    return PlannerLayout(
      expanded: expanded,
      onExpand: (value) => setState(() => expanded = value),
      footer: footer,
      map: (insets) => AbsorbPointer(
          absorbing: pending,
          child: Stack(fit: StackFit.expand, children: [
            OmanRouteMap(
              tr: tr,
              insets: insets,
              fromPoint: from,
              toPoint: point ?? from,
              hasPickup: hasPickup,
              hasDestination: point != null,
              selectionMode: movingOrigin ? 'from' : 'to',
              selectedPinId: movingOrigin ? 'from' : 'to',
              fromLabel: tr('from_label'),
              toLabel: '${basket.active + 1}',
              onSelectionModeChanged: (mode) {
                if (movingOrigin != (mode == 'from')) edit(mode == 'from');
              },
              onFromChanged: (value) {
                movingOrigin = true;
                setPoint(value);
              },
              onToChanged: destination,
              routeToBranch: branch != null,
              branches: !live && point != null && order.pickup
                  ? demoPins(point, order.carrier)
                  : [
                      if (branch != null && point != null && branchPoint != null)
                        OmanBranchPin(
                          id: branch.choiceKey,
                          code: 'B',
                          name: branch.choiceLabel,
                          point: branchPoint,
                          color: PortalStyle.blue,
                          isSelected: true,
                          distanceKm: const Distance().as(
                              LengthUnit.Kilometer, point, branchPoint),
                        ),
                    ],
              onSelectBranch: live ? null :
                  (name) => setState(() => order.carrier = name),
              onRouteComputed:
                  live ? (value) => setState(() => route = value) : null,
            ),
          ])),
      content: (inlineFooter) => SingleChildScrollView(
        controller: panel,
        padding: EdgeInsets.fromLTRB(18, wide ? 18 : 0, 18, 20),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (pending) ...[
            const SizedBox(height: 12),
            Text(tr('checkout_retry'),
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final stop in pendingBooking!.stops)
              Text('${stop.address} · ${stop.rate.carrier} × ${stop.count}'),
            OutlinedButton.icon(
              onPressed: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(
                      builder: (_) => BookingHistoryScreen(
                          client: client, loc: widget.loc))),
              icon: const Icon(Icons.receipt_long_outlined),
              label: Text(tr('booking_history')),
            ),
            if (inlineFooter) footer,
          ] else ...[
            plannerHeading(wide, touring),
            SizedBox(height: wide ? 12 : 6),
            RouteEditor(
              stopsKey: targets[ShippingStep.location],
              addKey: targets[ShippingStep.multiple],
              loc: widget.loc,
              pickup: pickupName,
              basket: basket,
              originSelected: movingOrigin,
              edit: edit,
              pick: pick,
              onMap: () => edit(movingOrigin),
              canAdd: canAdd,
              add: () {
                if (!canAdd) return;
                resetRoute();
                basket.add();
                edit(false);
              },
              remove: removeOrder,
              onUndo: !touring && removed.isNotEmpty ? undoRemoval : null,
              choose: (i) {
                if (basket.active != i) resetRoute();
                basket.active = i;
                edit(!hasPickup && basket.current.destination != null);
              },
            ),
            if (inlineFooter) footer,
            if (point != null) ...[
              SizedBox(key: offers, height: 12),
              if (live)
                LiveRatesPanel(
                  // Discard pending results together with the old route.
                  key: panelKey,
                  onAvailabilityChanged: (value) {
                    if (!mounted || ratesKey != panelKey ||
                        order != draft.current || availability == value) {
                      return;
                    }
                    setState(() => availability = value);
                  },
                  loc: widget.loc,
                  client: widget.client,
                  from: from,
                  to: point,
                  address: order.address,
                  initialCount: order.parcelCount,
                  initialBranch: order.liveBranch,
                  maxCount: NewShipmentController.maxOrders - _parcelCount +
                      order.parcelCount,
                  onBranchChanged: (branch) => setState(() {
                    order.liveBranch = branch;
                    route = null;
                  }),
                  onCountChanged: (value) => setState(() => order.parcelCount = value),
                  route: route,
                  branches: branches,
                  retryBranches: loadBranches,
                  choosePickup: pickup == null ? choosePickup : null,
                  selection: selections[order],
                  onSelect: client == null
                      ? null
                      : (choice) {
                          if (order.destination != choice.stop.to ||
                              from != origin ||
                              !draft.orders.contains(order) ||
                              order.parcelCount != choice.stop.count) {
                            return;
                          }
                          setState(() => selections[order] = choice);
                        },
                  onInvalidate: client == null
                      ? null
                      : () {
                          if (selections.containsKey(order)) {
                            setState(() => selections.remove(order));
                          }
                        },
                ),
              if (client == null)
                sampleCarriers(order, live)
              else if (hasPickup && point != from) ...[
                if (needsRateHelp) ...[
                  const SizedBox(height: 16),
                  Text(tr('recipient_draft'),
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(tr('recipient_draft_help'),
                      style: const TextStyle(fontSize: 13, color: PortalStyle.muted)),
                  RecipientFields(widget.loc, order.liveRecipient,
                      key: ObjectKey(order)),
                ],
                if (basket.ready && incompleteOrder < 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: OutlinedButton.icon(
                      key: const ValueKey('open-order-preview'),
                      onPressed: () => review(chooseSampleCarrier: true),
                      icon: PreviewBadge(widget.loc, compact: true),
                      label: Text(tr('preview_review')),
                    ),
                  ),
              ],
            ],
            const SizedBox(height: 8),
            Text(tr('map_help'),
                style: const TextStyle(fontSize: 12, color: PortalStyle.muted)),
            // Keep tracking input and loaded rewards intact during a tour.
            Visibility(
              key: const ValueKey('planner-extras'),
              visible: !touring,
              maintainState: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Divider(height: 28),
                  TrackingField(repository: widget.shipments, loc: widget.loc),
                  RewardsCard(widget.loc,
                      key: const ValueKey('planner-rewards')),
                  OutlinedButton.icon(
                    key: const ValueKey('planner-merchant'),
                    icon: const Icon(Icons.storefront_outlined),
                    label:
                        Text(tr('merchant_title'), textAlign: TextAlign.center),
                    onPressed: () => showMerchantSignup(context, widget.loc),
                  ),
                  if (guideVisible)
                    ShippingGuide(widget.loc,
                        key: guideKey,
                        start: startTour,
                        dismiss: () => setState(() => guideVisible = false)),
                  if (point == null && !movingOrigin) ...[
                    const SizedBox(height: 12),
                    PlannerAnnouncements(widget.loc, openAnnouncement),
                  ],
                  const SizedBox(height: 12),
                  _DonationBanner(widget.loc),
                ],
              ),
            ),
          ],
        ]),
      ),
    );
  }
}

class _DonationBanner extends StatelessWidget {
  const _DonationBanner(this.loc);
  final AppLocaleController loc;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
            gradient: PortalStyle.navy,
            borderRadius: BorderRadius.circular(17)),
        child: Row(children: [
          const CircleAvatar(
              radius: 17,
              backgroundColor: PortalStyle.gold,
              child: Icon(Icons.favorite, color: PortalStyle.ink, size: 17)),
          const SizedBox(width: 10),
          Expanded(
              child: Text(loc.tr('kindness'),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold))),
          const SizedBox(width: 6),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            PreviewBadge(loc, compact: true),
            const Text('1,240 OMR',
                style: TextStyle(
                    color: PortalStyle.gold,
                    fontSize: 14,
                    fontWeight: FontWeight.w900)),
          ]),
        ]),
      );
}
