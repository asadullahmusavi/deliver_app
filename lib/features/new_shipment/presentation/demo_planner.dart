import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../../../shared/widgets/oman_route_map.dart';
import '../../../shared/widgets/portal_brand.dart';
import '../../engagement/presentation/merchant_signup.dart';
import '../../engagement/presentation/shipment_actions.dart';
import '../../shipments/domain/shipments_repository.dart';
import '../../shipments/presentation/tracking_field.dart';
import '../domain/order_draft.dart';
import 'carrier_panel.dart';
import 'new_shipment_controller.dart';
import 'order_review.dart';
import 'place_picker.dart';
import 'planner_layout.dart';
import 'route_editor.dart';
import 'shipment_announcements.dart';
import 'shipping_guide.dart';
import 'shipping_tour.dart';

class DemoPlanner extends StatefulWidget {
  const DemoPlanner(this.loc, this.repository,
      {required this.openBranches, required this.openAi, super.key});
  final VoidCallback openBranches, openAi;
  final AppLocaleController loc;
  final ShipmentsRepository repository;

  @override
  State<DemoPlanner> createState() => _DemoPlannerState();
}

class _DemoPlannerState extends State<DemoPlanner> {
  final draft = DemoBasket();
  final targets = ShippingTargets();
  DemoBasket? example;
  DemoBasket get basket => example ?? draft;
  bool guideVisible = true;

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

  @override
  void dispose() {
    panel.dispose();
    super.dispose();
  }

  void setPoint(LatLng point, [String? name]) {
    setState(() {
      final label = name ?? NewShipmentController.coordinates(point);
      if (movingOrigin) {
        origin = point;
        pickup = label;
        movingOrigin = false;
      } else {
        basket.current.destination = point;
        basket.current.address = label;
      }
    });
  }

  void edit(bool originSelected) {
    setState(() {
      movingOrigin = originSelected;
      expanded = false;
    });
    if (panel.hasClients) panel.jumpTo(0);
  }

  // Only advance after a destination has been chosen, never after moving pickup.
  void destination(LatLng value, [String? label]) {
    movingOrigin = false;
    setPoint(value, label);
    reveal();
  }

  Future<void> pick(bool link) async {
    final result = await showDialog<Place>(
      context: context,
      builder: (_) => PlacePicker(widget.loc, link),
    );
    if (!mounted || result == null) return;
    if (movingOrigin) {
      setPoint(result.point, result.name);
    } else {
      destination(result.point, result.name);
    }
  }

  Future<void> review() async {
    final done = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => OrderReview(
              widget.loc, basket, pickup ?? widget.loc.tr('home_bawshar')),
        ));
    if (mounted && done == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.loc.tr('demo_done'))),
      );
    }
    if (mounted) setState(() {});
  }

  void openAnnouncement(Announcement item) {
    final loc = widget.loc;
    switch (item) {
      case Announcement.start:
      case Announcement.vip:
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
    final from = touring ? const LatLng(23.556, 58.405) : origin;
    final pickupName = (touring ? null : pickup) ?? tr('home_bawshar');
    final footer = point == null
        ? null
        : ReviewBar(widget.loc, basket,
            basket.orders.any((o) => o.destination == from), review,
            actionKey: targets[ShippingStep.review]);
    return PlannerLayout(
      promo: !touring && point == null && !movingOrigin
          ? ShipmentAnnouncements(widget.loc, openAnnouncement)
          : null,
      expanded: expanded,
      onExpand: (value) => setState(() => expanded = value),
      footer: footer,
      map: (insets) => OmanRouteMap(
        insets: insets,
        fromPoint: from,
        toPoint: point ?? from,
        hasDestination: point != null,
        selectionMode: movingOrigin ? 'from' : 'to',
        selectedPinId: movingOrigin ? 'from' : 'to',
        fromLabel: tr('from_label'),
        toLabel: '${basket.active + 1}',
        onSelectionModeChanged: (mode) =>
            setState(() => movingOrigin = mode == 'from'),
        onFromChanged: (value) {
          movingOrigin = true;
          setPoint(value);
        },
        onToChanged: destination,
        branches: point != null && order.pickup
            ? demoPins(point, order.carrier)
            : const [],
        onSelectBranch: (name) => setState(() => order.carrier = name),
      ),
      content: (inlineFooter, inlinePromo) => SingleChildScrollView(
        controller: panel,
        padding:
            EdgeInsets.fromLTRB(18, wide ? 18 : 0, 18, inlineFooter ? 110 : 20),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (inlinePromo != null) ...[inlinePromo, const SizedBox(height: 12)],
          if (wide) ...[
            _DonationBanner(widget.loc),
            const SizedBox(height: 16),
            TrackingField(repository: widget.repository, loc: widget.loc),
            const Divider(height: 28),
          ],
          Row(children: [
            Expanded(
                child: Text(tr('nav_new_shipment'),
                    style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -.4))),
            IconButton(
                tooltip: tr('guide_title'),
                icon: const Icon(Icons.help_outline_rounded,
                    color: PortalStyle.blue),
                onPressed: startTour),
            if (!wide)
              TextButton.icon(
                  onPressed: () => setState(() => expanded = !expanded),
                  icon: Icon(expanded ? Icons.map_outlined : Icons.expand_less,
                      size: 18),
                  label: Text(tr(expanded ? 'from_map' : 'expand'))),
          ]),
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
            add: () {
              basket.add();
              edit(false);
            },
            remove: (i) => setState(() => basket.remove(i)),
            choose: (i) {
              basket.active = i;
              edit(false);
            },
          ),
          if (point != null)
            CarrierPanel(
                widget.loc,
                order,
                (branch) => setState(() {
                      order.pickup = branch;
                      if (!branch && order.carrier == 'Genakom VIP') {
                        order.carrier = 'Daleeli';
                      }
                    }),
                (carrier) => setState(() => order.carrier = carrier),
                key: offers,
                selectedKey: targets[ShippingStep.courier]),
          if (inlineFooter && footer != null) footer,
          if (!wide) ...[
            const SizedBox(height: 18),
            TrackingField(repository: widget.repository, loc: widget.loc),
          ],
          RewardsCard(widget.loc),
          if (guideVisible)
            ShippingGuide(widget.loc,
                start: startTour,
                dismiss: () => setState(() => guideVisible = false)),
          ShipmentActions(widget.loc, ratingOnly: true),
          const SizedBox(height: 12),
          if (!wide) _DonationBanner(widget.loc),
          const SizedBox(height: 8),
          Text(tr('map_help'),
              style: const TextStyle(fontSize: 12, color: PortalStyle.muted)),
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
          const Text('1,240 OMR',
              style: TextStyle(
                  color: PortalStyle.gold,
                  fontSize: 14,
                  fontWeight: FontWeight.w900)),
        ]),
      );
}
