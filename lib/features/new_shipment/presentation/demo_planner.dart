import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/oman_route_map.dart';
import '../../../shared/widgets/portal_brand.dart';
import '../../shipments/domain/shipments_repository.dart';
import '../../shipments/presentation/shipments_screen.dart';
import '../domain/order_draft.dart';
import 'new_shipment_controller.dart';
import 'order_review.dart';
import 'place_picker.dart';

class DemoPlanner extends StatefulWidget {
  const DemoPlanner(this.loc, this.repository, {super.key});
  final AppLocaleController loc;
  final ShipmentsRepository repository;

  @override
  State<DemoPlanner> createState() => _DemoPlannerState();
}

class _DemoPlannerState extends State<DemoPlanner> {
  final basket = DemoBasket();
  LatLng origin = const LatLng(23.556, 58.405);
  String pickup = 'Home — Bawshar';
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

  Future<void> pick(bool link) async {
    final result = await showDialog<Place>(
      context: context,
      builder: (_) => PlacePicker(widget.loc, link),
    );
    if (mounted && result != null) setPoint(result.point, result.name);
  }

  Future<void> review() async {
    final done = await Navigator.push<bool>(context, MaterialPageRoute(
      builder: (_) => OrderReview(widget.loc, basket, pickup),
    ));
    if (mounted && done == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.loc.tr('demo_done'))),
      );
    }
    if (mounted) setState(() {});
  }

  void reveal() {
    setState(() => expanded = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = offers.currentContext;
      if (target != null) Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 260));
    });
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    final order = basket.current;
    final point = order.destination;
    final map = OmanRouteMap(
      fromPoint: origin, toPoint: point ?? origin,
      hasDestination: point != null,
      selectionMode: movingOrigin ? 'from' : 'to',
      selectedPinId: movingOrigin ? 'from' : 'to',
      fromLabel: tr('from_label'),
      toLabel: '${basket.active + 1}',
      onSelectionModeChanged: (mode) => setState(() => movingOrigin = mode == 'from'),
      onFromChanged: (value) { movingOrigin = true; setPoint(value); },
      onToChanged: (value) { movingOrigin = false; setPoint(value); },
      branches: point != null && order.pickup ? demoPins(point, order.carrier) : const [],
      onSelectBranch: (name) => setState(() => order.carrier = name),
    );
    return LayoutBuilder(builder: (context, box) {
      final wide = box.maxWidth > 940;
      final cramped = box.maxHeight < 460;
      final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
      final bottom = keyboard ? 0.0 : 92.0;
      final sheet = Material(
        color: Colors.white, elevation: 8, shadowColor: Colors.black26,
        borderRadius: BorderRadius.circular(26), clipBehavior: Clip.antiAlias,
        child: Column(children: [
          if (!wide && !cramped)
            InkWell(
              onTap: () => setState(() => expanded = !expanded),
              child: SizedBox(height: 32, width: double.infinity,
                  child: Icon(expanded ? Icons.expand_more : Icons.expand_less)),
            ),
          Expanded(child: SingleChildScrollView(
            controller: panel,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (cramped && !wide && !keyboard) SizedBox(height: 260, child: map),
              Card(color: AppColors.navy, child: ListTile(
                leading: const Icon(Icons.favorite, color: Colors.orange),
                title: Text(tr('kindness'), style: const TextStyle(color: Colors.white, fontSize: 13)),
                trailing: const Text('1,240 OMR', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
              )),
              const SizedBox(height: 10),
              TrackingField(repository: widget.repository, loc: widget.loc),
              const SizedBox(height: 8),
              Card(color: const Color(0xFFF1F4FA), child: Column(children: [
                ListTile(
                  selected: movingOrigin,
                  leading: const Icon(Icons.home_outlined),
                  title: Text(tr('pickup_address')), subtitle: Text(pickup),
                  trailing: Text(tr('change_btn')),
                  onTap: () => setState(() { movingOrigin = true; expanded = false; }),
                ),
                const Divider(height: 1),
                ListTile(
                  selected: !movingOrigin,
                  leading: CircleAvatar(radius: 15, child: Text('${basket.active + 1}')),
                  title: Text(tr('to_label')),
                  subtitle: Text(point == null ? tr('tap_map_to_set') : order.address),
                  onTap: () => setState(() { movingOrigin = false; expanded = false; }),
                ),
              ])),
              Wrap(spacing: 6, children: [
                ActionChip(label: Text(tr('search_by_name')), onPressed: () => pick(false)),
                ActionChip(label: Text(tr('from_map')), onPressed: () {
                  setState(() => expanded = false);
                  if (cramped) panel.jumpTo(0);
                }),
                ActionChip(label: Text(tr('location_link')), onPressed: () => pick(true)),
              ]),
              Wrap(spacing: 6, children: [
                for (int i = 0; i < basket.orders.length; i++)
                  InputChip(
                    label: Text("${tr('order_prefix')} ${i + 1}"),
                    selected: basket.active == i,
                    onSelected: (_) => setState(() { basket.active = i; movingOrigin = false; }),
                    onDeleted: basket.orders.length == 1 ? null : () => setState(() => basket.remove(i)),
                  ),
                ActionChip(label: Text(tr('add_order')), onPressed: () => setState(() {
                  basket.add();
                  movingOrigin = false;
                  expanded = false;
                })),
              ]),
              RewardsCard(widget.loc),
              if (point != null) ...[
                Wrap(key: offers, spacing: 8, children: [
                  for (final branch in [true, false])
                    ChoiceChip(
                      label: Text(tr(branch ? 'branch_pickup' : 'home_delivery')),
                      selected: order.pickup == branch,
                      onSelected: (_) => setState(() {
                        order.pickup = branch;
                        if (!branch && order.carrier == 'Genakom VIP') order.carrier = 'Daleeli';
                      }),
                    ),
                ]),
                Text(tr('delivery_options_title'), style: const TextStyle(fontWeight: FontWeight.bold)),
                for (final quote in order.options)
                  Card(
                    color: quote.carrier == order.carrier ? const Color(0xFFEAF2FF) : Colors.white,
                    child: ListTile(
                      leading: CircleAvatar(backgroundColor: carrierColor(quote.carrier),
                          foregroundColor: Colors.white, child: Text(quote.carrier[0])),
                      title: Text(quote.carrier),
                      subtitle: Text("${quote.hours} ${tr('hours')}"),
                      trailing: Text('${quote.priceOmr.toStringAsFixed(3)} OMR',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      onTap: () => setState(() => order.carrier = quote.carrier),
                    ),
                  ),
              ],
              Text(tr('map_help'), style: Theme.of(context).textTheme.bodySmall),
            ]),
          )),
          if (point != null && !keyboard)
            Padding(padding: const EdgeInsets.all(12), child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (!basket.ready)
                  Text(tr('missing_stop'), style: const TextStyle(fontSize: 11))
                else if (basket.orders.any((order) => order.destination == origin))
                  Text(tr('same_points'), style: const TextStyle(fontSize: 11))
                else
                  Text(DemoBasket.amount(basket.total), style: const TextStyle(fontWeight: FontWeight.w900)),
                Text(tr('incl_pickup_fee'), style: const TextStyle(fontSize: 11)),
              ])),
              Flexible(child: FilledButton(
                onPressed: !wide && !expanded && !cramped ? reveal :
                    basket.ready && basket.orders.every((o) => o.destination != origin) ? review : null,
                child: Text(tr(!wide && !expanded && !cramped ? 'compare' : 'review_confirm'),
                    textAlign: TextAlign.center),
              )),
            ])),
        ]),
      );
      if (wide) {
        return Stack(children: [
          PositionedDirectional(start: 0, end: 410, top: 0, bottom: 0, child: map),
          PositionedDirectional(top: 12, end: 12, bottom: 12, width: 420, child: sheet),
          PositionedDirectional(start: 14, top: 14, child: FilledButton.icon(
            onPressed: () { movingOrigin = false; setPoint(const LatLng(23.613, 58.484), 'Al Qurum, Bawshar'); reveal(); },
            icon: const Icon(Icons.bolt, color: Colors.orange),
            label: Text(tr('try_route')),
          )),
        ]);
      }
      final height = cramped ? 0.0 : (box.maxHeight - bottom) * (expanded ? .15 : .45);
      return Stack(children: [
        if (!cramped) Positioned(top: 0, left: 0, right: 0, height: height < 230 ? 230 : height, child: map),
        Positioned(top: height, left: 4, right: 4, bottom: bottom, child: sheet),
      ]);
    });
  }
}
