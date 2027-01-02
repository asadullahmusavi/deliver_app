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
import '../data/pickup_book.dart';
import '../domain/booking_estimate.dart';
import '../domain/checkout_draft.dart';
import '../domain/oman_place.dart';
import '../domain/order_draft.dart';
import '../domain/pickup_branches.dart';
import 'carrier_panel.dart';
import 'cash_checkout_screen.dart';
import 'live_rates_panel.dart';
import 'merchant_orders.dart';
import '../../customer_reference/customer_reference.dart';
import '../../engagement/presentation/merchant_access.dart';
import 'new_shipment_controller.dart';
import 'order_review.dart';
import 'pickup_page.dart';
import 'place_picker.dart' show demoPins;
import 'planner_layout.dart';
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
      this.active = true,
      this.secureCheckout = false,
      super.key});
  final VoidCallback openAi, openBranches;
  final ShipmentsRepository shipments;
  final ApiClient client;
  final bool active;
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
  // Payment and donation preferences belong to the whole booking.
  var pickupDraft = PickupDraft();
  final rewardsKey = GlobalKey();
  final donated = ValueNotifier<String?>(null);
  late final pickupBook = PickupBook(demo: widget.branches.demo);
  CashCheckout? pendingBooking;
  bool reviewing = false;
  bool recoveryPending = false;
  int _visit = 0;

  @override
  void didUpdateWidget(NewShipmentScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The shell keeps this tab mounted. Leaving it cancels pending navigation,
    // even if the customer returns before the account check completes.
    if (oldWidget.active && !widget.active) _visit++;
  }

  bool _canNavigate(int visit) =>
      mounted &&
      widget.active &&
      visit == _visit &&
      ModalRoute.isCurrentOf(context) == true;

  void _showRecoveryError(int visit) {
    if (!_canNavigate(visit)) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.loc.tr('recovery_failed'))));
  }

  int get _parcelCount =>
      draft.orders.fold(0, (sum, order) => sum + order.parcelCount);
  final removed = <({int index, OrderDraft order, RateSelection? choice})>[];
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
      if (!mounted) return;
      pickupBook.load(account.accountId);
      if (await account.pending() != null && mounted && !reviewing) {
        setState(() => recoveryPending = true);
      }
    } on Exception {
      // An unavailable account service must not prevent planning. Check again
      // before opening checkout, even if this startup read failed.
    }
  }

  Future<void> _resolvePrevious(
      BookingRecovery account, String id, int visit) async {
    final batch = await account.receipt(id);
    if (!mounted || !_canNavigate(visit)) return;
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
                  Text(tr(
                      batch == null ? 'recover_missing' : 'recover_existing')),
                  if (batch != null)
                    SelectableText(batch, textDirection: TextDirection.ltr),
                ],
              ),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dialog, false),
                    child: Text(tr('close'))),
                FilledButton(
                    onPressed: () => Navigator.pop(dialog, true),
                    child: Text(tr(batch == null
                        ? 'recover_continue'
                        : 'booking_history'))),
              ],
            ));
    if (confirmed != true || !_canNavigate(visit)) return;
    await account.clear(id);
    if (!mounted) return;
    setState(() {
      recoveryPending = false;
      if (pendingBooking?.submissionReference == id) {
        pendingBooking = null;
        if (batch != null) _resetBookedDraft();
      }
    });
    if (batch != null && _canNavigate(visit)) {
      await Navigator.push<void>(
          context,
          MaterialPageRoute<void>(
              builder: (_) => BookingHistoryScreen(
                  client: widget.client, loc: widget.loc, batchId: batch)));
    }
  }

  Future<void> _pendingHistory(ApiClient client) async {
    final checkout = pendingBooking;
    if (reviewing || checkout == null) return;
    final visit = _visit;
    setState(() => reviewing = true);
    try {
      await Navigator.push<void>(
          context,
          MaterialPageRoute(
              builder: (_) =>
                  BookingHistoryScreen(client: client, loc: widget.loc)));
      // A paginated history list cannot establish whether this request landed.
      // Check the frozen reference without replaying the booking.
      final id = checkout.submissionReference;
      final owner = checkout.recovery?.accountId;
      if (!_canNavigate(visit) || id == null || owner == null) return;
      final account = await BookingRecovery.open(client);
      if (!_canNavigate(visit)) return;
      if (account.accountId != owner) {
        _showRecoveryError(visit);
        return;
      }
      await _resolvePrevious(account, id, visit);
    } on Exception {
      _showRecoveryError(visit);
    } finally {
      if (mounted) setState(() => reviewing = false);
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

  Place? get selectedPickup => basket.current.selectedPickup;
  LatLng get origin => selectedPickup?.point ?? const LatLng(23.556, 58.405);
  String? get pickup => selectedPickup?.name;
  bool movingOrigin = false;
  // The starting camera position is never a confirmed stop. Only the
  // isolated tutorial has a preset route.
  bool get needsPickup => example == null && pickup == null;
  bool get editingPickup => needsPickup || movingOrigin;
  bool expanded = false;
  final panel = ScrollController();
  final offers = GlobalKey();
  final trackingKey = GlobalKey();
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
    donated.dispose();
    pickupBook.dispose();
    branches.dispose();
    panel.dispose();
    super.dispose();
  }

  void setPoint(LatLng point,
      {required bool isPickup, String? name, Place? place}) {
    if (!isPickup && needsPickup) return;
    final order = basket.current;
    final label = name ?? NewShipmentController.coordinates(point);
    setState(() {
      if (isPickup) {
        if (origin != point ||
            pickup != label ||
            selectedPickup?.areaId != place?.areaId) {
          resetRoute();
          selections.remove(order);
          order.livePickup.details = '';
        }
        order.selectedPickup = place ?? Place(label, point);
      } else {
        if (order.destination != point ||
            order.address != label ||
            order.selectedPlace?.areaId != place?.areaId) {
          resetRoute();
          order.liveBranch = null;
          order.liveRecipient.details = '';
          selections.remove(order);
        }
        order.destination = point;
        order.selectedPlace = place;
        order.address = label;
      }
      movingOrigin = false;
    });
    if (order.destination == null || order.sameStops) {
      edit(false);
    } else {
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

  void destination(LatLng value, [String? label]) =>
      setPoint(value, isPickup: false, name: label);

  Future<void> openPickup() => openStop(isPickup: true);

  Future<void> pick(bool link) => openStop(
      isPickup: editingPickup,
      method: link ? PickupMethod.link : PickupMethod.search);

  Future<void> openStop({
    required bool isPickup,
    PickupMethod method = PickupMethod.search,
  }) async {
    final order = basket.current;
    final result = await Navigator.push<Place>(
        context,
        MaterialPageRoute(
            builder: (_) => PickupPage(
                loc: widget.loc,
                book: pickupBook,
                destination: !isPickup,
                center: isPickup ? origin : order.destination ?? origin,
                method: method)));
    if (!mounted || result == null || order != basket.current) return;
    setPoint(result.point,
        isPickup: isPickup, name: result.name, place: result);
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
      removed.add((index: i, order: order, choice: selections.remove(order)));
      final previous = basket.current;
      basket.remove(i);
      if (previous != basket.current) {
        movingOrigin = false;
        resetRoute();
      }
    });
  }

  void undoRemoval() {
    if (removed.isEmpty) return;
    if (!widget.branches.demo &&
        _parcelCount + removed.last.order.parcelCount >
            NewShipmentController.maxOrders) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.loc.tr('checkout_limit'))));
      return;
    }
    setState(() {
      final last = removed.removeLast();
      basket.orders.insert(last.index, last.order);
      basket.active = last.index;
      if (last.choice != null) {
        selections[last.order] = last.choice!;
      }
      movingOrigin = false;
      resetRoute();
    });
  }

  void _resetBookedDraft() {
    selections.clear();
    removed.clear();
    draft = DemoBasket();
    pickupDraft = PickupDraft();
    resetRoute();
    expanded = false;
    movingOrigin = false;
  }

  Future<void> reviewBooking(ApiClient client) async {
    if (reviewing) return;
    final visit = _visit;
    setState(() => reviewing = true);
    late final CashCheckout checkout;
    int? editPoint;
    bool editPickup = false;
    int? editBranch;
    try {
      BookingRecovery? account;
      if (pendingBooking == null && widget.secureCheckout) {
        try {
          account = await BookingRecovery.open(client);
          if (!_canNavigate(visit)) return;
          final previous = await account.pending();
          if (!_canNavigate(visit)) return;
          if (previous != null) {
            setState(() => recoveryPending = true);
            await _resolvePrevious(account, previous, visit);
            return;
          }
          if (recoveryPending) {
            setState(() => recoveryPending = false);
            return;
          }
        } on Exception {
          _showRecoveryError(visit);
          return;
        }
      }
      // Account recovery may finish after the customer changed the route.
      if (!mounted ||
          !_canNavigate(visit) ||
          (pendingBooking == null &&
              (pickup == null ||
                  incompleteOrder >= 0 ||
                  draft.orders.any((o) => !selections.containsKey(o))))) {
        return;
      }
      checkout = pendingBooking ??
          CashCheckout.forStops(client,
              recovery: account,
              from: draft.orders.first.selectedPickup!.point,
              pickup: draft.orders.first.selectedPickup!.name,
              pickupPlace: draft.orders.first.selectedPickup,
              pickups: [
                for (final order in draft.orders) order.selectedPickup!
              ],
              stops: [
                for (final order in draft.orders) selections[order]!.stop
              ]);
      await Navigator.push<void>(
          context,
          MaterialPageRoute(
            builder: (_) => CashCheckoutScreen(
              widget.loc,
              checkout,
              pickupDraft: pickupDraft,
              pickupDrafts: [
                for (final order in draft.orders) order.livePickup
              ],
              recipients: [
                for (final order in draft.orders) order.liveRecipient
              ],
              onChangeBranch: (index) {
                editBranch = index;
                Navigator.pop(context);
              },
              onChangePickup: (index) {
                editPoint = index;
                editPickup = true;
              },
              onChangePoint: (index) {
                editPoint = index ?? 0;
                editPickup = index == null;
              },
            ),
          ));
    } finally {
      if (mounted) setState(() => reviewing = false);
    }
    if (!mounted) return;
    setState(() {
      pendingBooking =
          checkout.submitted && checkout.batchId == null ? checkout : null;
      if (checkout.batchId != null) _resetBookedDraft();
    });
    // Return to the first pickup row after the order is accepted.
    if (checkout.batchId != null && panel.hasClients) panel.jumpTo(0);
    if (editBranch case final index?) {
      await showRates(index);
      if (_canNavigate(visit) && draft.active == index) {
        await ratesKey.currentState?.chooseBranch();
      }
      return;
    }
    if (editPoint case final index?) {
      if (index != draft.active) {
        resetRoute();
        draft.active = index;
      }
      edit(editPickup);
    }
  }

  // Fill the current route first, then return to any other unfinished order.
  int get incompleteOrder => basket.current.incompleteRoute
      ? basket.active
      : basket.orders.indexWhere((order) => order.incompleteRoute);

  void chooseDestination() {
    final index = incompleteOrder;
    if (index < 0) return;
    if (index != basket.active) resetRoute();
    basket.active = index;
    final missingPickup = basket.current.selectedPickup == null;
    edit(missingPickup);
    openStop(isPickup: missingPickup);
  }

  void choosePickup() {
    openPickup();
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
        onReview: reviewing ? null : () => reviewBooking(client),
      );
    }
    final missingRate = !selections.containsKey(draft.current)
        ? draft.active
        : draft.orders.indexWhere((order) => !selections.containsKey(order));
    final count = selections.values
        .fold<int>(0, (sum, choice) => sum + choice.stop.count);
    final incomplete = incompleteOrder;
    String? hint, label;
    final VoidCallback? action;
    if (incomplete >= 0) {
      final order = draft.orders[incomplete];
      final next =
          order.selectedPickup == null ? 'set_pickup' : 'set_destination';
      hint = tr(order.sameStops ? 'same_points' : next);
      label = draft.orders.length == 1
          ? tr(next)
          : tr('choose_rate_for', params: {'n': '${incomplete + 1}'});
      action = chooseDestination;
    } else if (missingRate >= 0) {
      // Selecting a pin for editing does not erase the confirmed address.
      final number = {'n': '${missingRate + 1}'};
      if (missingRate != draft.active) {
        label = hint = tr('view_rates_for', params: number);
        action = () => showRates(missingRate);
      } else if (availability == RateAvailability.loading) {
        hint = tr('loading_rates');
        label = draft.orders.length == 1
            ? hint
            : tr('choose_rate_for', params: number);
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

  Future<void> _compareVip() async {
    final order = basket.current;
    if (order.destination != null) {
      reveal();
      return;
    }
    if (needsPickup) {
      await openPickup();
      if (!mounted || needsPickup || basket.current != order) return;
    }
    // Only the demo can supply an example destination and carrier.
    if (widget.branches.demo && LiveScope.maybeOf(context) == null) {
      order
        ..pickup = true
        ..carrier = 'Genakom VIP';
      destination(const LatLng(23.6010, 58.1780));
    } else {
      edit(false);
      await pick(false);
    }
  }

  void openAnnouncement(Announcement item) {
    final loc = widget.loc;
    final client = LiveScope.maybeOf(context);
    switch (item) {
      case Announcement.start:
        if (basket.current.destination != null) {
          reveal();
        } else if (needsPickup) {
          choosePickup();
        } else {
          edit(false);
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(
                content: Text(loc.tr('home_recipient_hint')),
                duration: const Duration(seconds: 2)));
        }
      case Announcement.vip:
        _compareVip();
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
                          : Text(loc.tr(client == null
                              ? 'notice_charity_info'
                              : 'notice_donation'))),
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
    final hasPickup = !needsPickup;
    final canAdd =
        hasPickup && (!live || _parcelCount < NewShipmentController.maxOrders);
    final from = touring ? const LatLng(23.556, 58.405) : origin;
    final client = live ? LiveScope.maybeOf(context) : null;
    final pickupName =
        touring ? tr('home_bawshar') : pickup ?? tr('choose_stop');
    final pending = client != null && pendingBooking != null;
    final panelKey = ratesKey;
    final Widget footer;
    if (client != null) {
      footer = bookingFooter(client);
    } else if (!hasPickup) {
      footer = ReviewFooter(
          loc: widget.loc,
          count: 0,
          hint: tr('set_pickup'),
          actionLabel: tr('set_pickup'),
          onReview: choosePickup);
    } else {
      footer = ReviewBar(
          widget.loc, basket, basket.orders.any((o) => o.sameStops), review,
          preview: live,
          actionKey: targets[ShippingStep.review],
          onMissingStop: chooseDestination);
    }
    final overview = !pending && !touring && point == null;
    final tracking = TrackingField(
        key: trackingKey, repository: widget.shipments, loc: widget.loc);
    final rewards = RewardsCard(widget.loc,
        key: rewardsKey, onDonation: (value) => donated.value = value);
    return PlannerLayout(
      overview: overview,
      expanded: expanded,
      onExpand: (value) => setState(() => expanded = value),
      footer: footer,
      map: (insets) => AbsorbPointer(
          absorbing: pending,
          child: LayoutBuilder(builder: (context, bounds) {
            final banner = overview &&
                bounds.maxHeight >= 325 &&
                (wide || !expanded) &&
                (!wide || bounds.maxHeight > 520);
            return Stack(fit: StackFit.expand, children: [
              OmanRouteMap(
                tr: tr,
                insets: insets,
                fromPoint: from,
                toPoint: point ?? from,
                hasPickup: hasPickup,
                hasDestination: point != null,
                selectionMode: editingPickup ? 'from' : 'to',
                selectedPinId: editingPickup ? 'from' : 'to',
                fromLabel: tr('from_label'),
                toLabel: '${basket.active + 1}',
                onSelectionModeChanged: (mode) {
                  if (editingPickup != (mode == 'from')) edit(mode == 'from');
                },
                onFromChanged: (value) => setPoint(value, isPickup: true),
                onToChanged: destination,
                routeToBranch: branch != null,
                branches: !live && point != null && order.pickup
                    ? demoPins(point, order.carrier)
                    : [
                        if (branch != null &&
                            point != null &&
                            branchPoint != null)
                          OmanBranchPin(
                            id: branch.choiceKey,
                            code: 'B',
                            name: branch.choiceLabel,
                            point: branchPoint,
                            color: PortalStyle.blue,
                            isSelected: true,
                            distanceKm:
                                PickupBranches.distance(point, branchPoint) /
                                    1000,
                          ),
                      ],
                onSelectBranch: live
                    ? null
                    : (name) => setState(() => order.carrier = name),
                onRouteComputed:
                    live ? (value) => setState(() => route = value) : null,
              ),
              if (banner) ...[
                PositionedDirectional(
                    start: 10,
                    top: 66,
                    width: (bounds.maxWidth - 20).clamp(0.0, 560.0).toDouble(),
                    child: ShipmentAnnouncements(widget.loc, openAnnouncement)),
                PositionedDirectional(
                    top: 150,
                    start: !wide && bounds.maxHeight < 354 ? 96 : 62,
                    end: wide ? insets.horizontal + 10 : 10,
                    child: IgnorePointer(
                        child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: _MapHint(tr(editingPickup
                                ? 'home_pickup_hint'
                                : 'home_recipient_hint'))))),
              ],
            ]);
          })),
      content: (inlineFooter) => SingleChildScrollView(
        controller: panel,
        padding: EdgeInsets.fromLTRB(16, wide && !overview ? 12 : 0, 16, 20),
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
              onPressed: reviewing ? null : () => _pendingHistory(client),
              icon: const Icon(Icons.receipt_long_outlined),
              label: Text(tr('booking_history')),
            ),
            if (inlineFooter) footer,
          ] else ...[
            if (!touring) ...[
              ValueListenableBuilder<String?>(
                  valueListenable: donated,
                  builder: (_, amount, __) => _DonationBanner(widget.loc,
                      amount: amount,
                      onTap: () => openAnnouncement(Announcement.charity),
                      demo: widget.branches.demo)),
              const SizedBox(height: 10),
              tracking,
              if (client != null)
                Wrap(alignment: WrapAlignment.spaceBetween, children: [
                  TextButton.icon(
                    onPressed: () => Navigator.push<void>(
                        context,
                        MaterialPageRoute(
                            builder: (_) => CustomerReferenceScreen(
                                client: client, loc: widget.loc))),
                    icon: const Icon(Icons.qr_code_rounded),
                    label: Text(widget.loc.isArabic
                        ? 'رمزي وطلباتي'
                        : 'My QR & requests'),
                  ),
                  if (MerchantScope.maybeOf(context)?.access ==
                      MerchantAccess.approved)
                    TextButton.icon(
                      onPressed: reviewing
                          ? null
                          : () => openMerchantOrders(
                              context, client, widget.loc,
                              scan: true, pickup: selectedPickup),
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                      label: Text(
                          widget.loc.isArabic ? 'رمز العميل' : 'Customer ID'),
                    ),
                ]),
              const SizedBox(height: 12),
            ],
            if (touring) plannerHeading(wide, touring),
            SizedBox(height: wide ? 6 : 4),
            RouteEditor(
              stopsKey: targets[ShippingStep.location],
              addKey: targets[ShippingStep.multiple],
              loc: widget.loc,
              pickup: pickupName,
              openPickup: choosePickup,
              basket: basket,
              originSelected: editingPickup,
              destinationEnabled: hasPickup,
              openDestination: () => openStop(isPickup: false),
              edit: edit,
              pick: pick,
              onMap: () => edit(editingPickup),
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
                edit(false);
              },
            ),
            // Keep rewards below the order selector when the sheet expands.
            Visibility(visible: !touring, maintainState: true, child: rewards),
            if (!touring) plannerHeading(wide, touring),
            if (inlineFooter) footer,
            if (hasPickup && point != null) ...[
              SizedBox(key: offers, height: 12),
              if (live)
                LiveRatesPanel(
                  // Discard pending results together with the old route.
                  key: panelKey,
                  onAvailabilityChanged: (value) {
                    if (!mounted ||
                        ratesKey != panelKey ||
                        order != draft.current ||
                        availability == value) {
                      return;
                    }
                    setState(() => availability = value);
                  },
                  loc: widget.loc,
                  client: widget.client,
                  from: from,
                  to: point,
                  address: order.address,
                  selectedPlace: order.selectedPlace,
                  selectedPickup: order.selectedPickup,
                  initialCount: order.parcelCount,
                  initialBranch: order.liveBranch,
                  maxCount: NewShipmentController.maxOrders -
                      _parcelCount +
                      order.parcelCount,
                  onBranchChanged: (branch) => setState(() {
                    order.liveBranch = branch;
                    route = null;
                  }),
                  onCountChanged: (value) =>
                      setState(() => order.parcelCount = value),
                  route: route,
                  branches: branches,
                  retryBranches: loadBranches,
                  choosePickup: pickup == null ? choosePickup : null,
                  selection: selections[order],
                  onSelect: client == null
                      ? null
                      : (choice) {
                          if (panelKey != ratesKey ||
                              order != draft.current ||
                              order.destination != choice.stop.to ||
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
                          if (panelKey == ratesKey &&
                              selections.containsKey(order)) {
                            setState(() => selections.remove(order));
                          }
                        },
                ),
              if (client == null)
                sampleCarriers(order, live)
              else if (basket.ready && incompleteOrder < 0)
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
                  if (guideVisible)
                    ShippingGuide(widget.loc,
                        key: guideKey,
                        start: startTour,
                        dismiss: () => setState(() => guideVisible = false)),
                  if (point == null && client != null) ...[
                    const SizedBox(height: 12),
                    PlannerAnnouncements(widget.loc, openAnnouncement),
                  ],
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ],
        ]),
      ),
    );
  }
}

class _MapHint extends StatelessWidget {
  const _MapHint(this.message);
  final String message;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
          color: const Color(0xec101d45),
          borderRadius: BorderRadius.circular(16),
          boxShadow: PortalStyle.shadow),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.circle, size: 8, color: PortalStyle.gold),
        const SizedBox(width: 8),
        Flexible(
            child: Text(message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: Colors.white, fontSize: 13, height: 1.4)))
      ]));
}

class _DonationBanner extends StatelessWidget {
  const _DonationBanner(this.loc,
      {required this.onTap, required this.demo, required this.amount});
  final AppLocaleController loc;
  final VoidCallback onTap;
  final bool demo;
  final String? amount;
  @override
  Widget build(BuildContext context) => DecoratedBox(
      decoration: BoxDecoration(
          gradient: PortalStyle.navy,
          borderRadius: BorderRadius.circular(18),
          boxShadow: PortalStyle.shadow),
      child: Material(
          color: Colors.transparent,
          child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(18),
              child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                  child: Row(children: [
                    const CircleAvatar(
                        radius: 20,
                        backgroundColor: PortalStyle.gold,
                        child: Icon(Icons.favorite,
                            color: PortalStyle.ink, size: 18)),
                    const SizedBox(width: 9),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(loc.tr('home_kindness_title'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white)),
                          Text(loc.tr('home_kindness_detail'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.white70)),
                        ])),
                    Container(
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        height: 32,
                        width: 1,
                        color: Colors.white24),
                    Column(children: [
                      Text(demo ? '1,240' : amount ?? '—',
                          style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: PortalStyle.gold)),
                      Text(loc.tr('home_donated'),
                          style: const TextStyle(
                              fontSize: 10, color: Colors.white))
                    ])
                  ])))));
}
