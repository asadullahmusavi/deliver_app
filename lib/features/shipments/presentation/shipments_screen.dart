import 'package:flutter/material.dart';

import '../../../core/config/env.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/live_scope.dart';
import '../../../core/theme/portal_style.dart';
import '../../../shared/widgets/portal_brand.dart';
import '../../../shared/widgets/request_feedback.dart';
import '../../engagement/presentation/shipment_actions.dart';
import '../domain/shipment_entity.dart';
import '../domain/shipments_repository.dart';
import 'booking_history_screen.dart';
import 'sample_shipment_history.dart';
import 'shipment_detail_sheet.dart';
import 'shipments_controller.dart';
import 'tracking_field.dart';

class ShipmentsScreen extends StatefulWidget {
  const ShipmentsScreen(
      {required this.repository,
      required this.loc,
      required this.onNew,
      this.active = true,
      super.key});
  final ShipmentsRepository repository;
  final AppLocaleController loc;
  final VoidCallback onNew;
  final bool active;

  @override
  State<ShipmentsScreen> createState() => _ShipmentsScreenState();
}

class _ShipmentsScreenState extends State<ShipmentsScreen> {
  late final controller = ShipmentsController(widget.repository);

  @override
  void initState() {
    super.initState();
    if (widget.active) controller.loadShipments();
  }

  @override
  void didUpdateWidget(ShipmentsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) controller.loadShipments();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void details(ShipmentEntity shipment) =>
      showDetails(context, shipment, widget.loc,
          onChanged: controller.loadShipments);

  @override
  Widget build(BuildContext context) {
    final loc = widget.loc;
    final tr = loc.tr;
    const filters = ['tab_all', 'tab_sent', 'tab_received', 'tab_in_progress'];
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final items = controller.filteredItems;
        final incoming = AppEnv.demo ||
            (controller.data?.any((s) => s.direction == ShipmentDirection.received) ?? false);
        return Center(
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: RefreshIndicator(
                  onRefresh: controller.loadShipments,
                  child: ListView.builder(
                    key: const PageStorageKey<String>('shipments'),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    physics: const AlwaysScrollableScrollPhysics(),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    itemCount: items.length + 1 + (controller.hasMore ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (i > items.length) {
                        return OutlinedButton(
                            onPressed: controller.busy ? null : controller.loadMore,
                            child: Text(tr('load_more')));
                      }
                      if (i > 0) {
                        final item = items[i - 1];
                        return ShipmentCard(
                            item: item, loc: loc, onTap: () => details(item));
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(children: [
                            Expanded(
                                child: Text(tr('nav_all_shipments'),
                                    style: const TextStyle(
                                        fontSize: 25,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -.5))),
                            IconButton.filled(
                                tooltip: tr('nav_new_shipment'),
                                onPressed: widget.onNew,
                                icon: const Icon(Icons.add)),
                          ]),
                          const SizedBox(height: 12),
                          ShipmentActions(loc),
                          const SizedBox(height: 12),
                          Card(
                              margin: EdgeInsets.zero,
                              child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: TrackingField(
                                      onChanged: controller.loadShipments,
                                      repository: widget.repository,
                                      loc: widget.loc))),
                          if (LiveScope.maybeOf(context) case final client?)
                            Card(
                              margin: const EdgeInsets.only(top: 10),
                              child: ListTile(
                                leading:
                                    const Icon(Icons.receipt_long_outlined),
                                title: Text(tr('booking_history')),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () async {
                                  // A cancellation may outlive both the details
                                  // sheet and the history page. Refresh once on
                                  // return and again only for a late result.
                                  var returned = false;
                                  await Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => BookingHistoryScreen(
                                        client: client,
                                        loc: loc,
                                        onChanged: () {
                                          if (returned && mounted) {
                                            controller.loadShipments();
                                          }
                                        },
                                      ),
                                    ),
                                  );
                                  returned = true;
                                  if (mounted) await controller.loadShipments();
                                },
                              ),
                            ),
                          RewardsCard(loc),
                          const SizedBox(height: 6),
                          _Summary(controller.data, loc,
                              incoming: incoming, totals: controller.totals, failed: controller.failed),
                          if (controller.failed && controller.data != null)
                            TextButton.icon(
                              onPressed: controller.loadShipments,
                              icon: const Icon(Icons.refresh),
                              label: Text([
                                tr('shipment_snapshot'),
                                if (controller.lastUpdated case final date?)
                                  MaterialLocalizations.of(context).formatShortDate(date),
                                if (controller.lastUpdated case final date?)
                                  TimeOfDay.fromDateTime(date).format(context),
                              ].join(' · ')),
                            ),
                          const SizedBox(height: 16),
                          Container(
                            decoration: BoxDecoration(
                                color: const Color(0xFFE6EBF5),
                                borderRadius: BorderRadius.circular(15)),
                            padding: const EdgeInsets.all(4),
                            child: Row(children: [
                              for (final filter in ShipmentTabFilter.values)
                                if (incoming || filter != ShipmentTabFilter.received)
                                Expanded(
                                    child: Semantics(
                                        selected:
                                            filter == controller.activeTab,
                                        child: Material(
                                          color: filter == controller.activeTab
                                              ? Colors.white
                                              : Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          child: InkWell(
                                              key: ValueKey(filter),
                                              onTap: () =>
                                                  controller.setTab(filter),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              child: SizedBox(
                                                  height: 40,
                                                  child: Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 4),
                                                    child: FittedBox(
                                                        fit: BoxFit.scaleDown,
                                                        child: Text(
                                                            tr(filters[
                                                                filter.index]),
                                                            style: TextStyle(
                                                                fontSize: 13,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                                color: filter ==
                                                                        controller
                                                                            .activeTab
                                                                    ? PortalStyle
                                                                        .ink
                                                                    : PortalStyle
                                                                        .muted))),
                                                  ))),
                                        ))),
                            ]),
                          ),
                          const SizedBox(height: 14),
                          if (controller.busy)
                            const LinearProgressIndicator()
                          else if (items.isEmpty && !controller.hasMore)
                            RequestFeedback(loc,
                                retry: controller.failed
                                    ? controller.loadShipments
                                    : null),
                          if (!AppEnv.demo &&
                              controller.data != null && !controller.hasMore && !controller.failed &&
                              items.isEmpty)
                            SampleShipmentHistory(loc,
                                tab: controller.activeTab),
                        ],
                      );
                    },
                  ),
                )));
      },
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary(this.items, this.loc, {required this.failed, required this.incoming, this.totals});
  final bool incoming;
  final Map<String, int>? totals;
  final List<ShipmentEntity>? items;
  final bool failed;
  final AppLocaleController loc;

  @override
  Widget build(BuildContext context) {
    // A zero is meaningful only after the server returned a list.
    final counts = {
      if (!incoming) 'tab_all': totals?['sent'] ?? items?.length,
      'sent': totals?['sent'] ?? items?.where((s) => s.direction == ShipmentDirection.sent).length,
      if (incoming) 'received':
          items?.where((s) => s.direction == ShipmentDirection.received).length,
      'in_progress': totals?['in_progress'] ?? items?.where((s) => s.isInProgress).length,
      'delivered': totals?['delivered'] ?? items?.where((s) => s.statusKey == 'delivered').length,
    };
    return Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(children: [
            for (final entry in counts.entries) ...[
              if (entry.key != counts.keys.first)
                const SizedBox(height: 36, child: VerticalDivider(width: 1)),
              Expanded(
                  child: Column(children: [
                Text(entry.value?.toString() ?? '—',
                    semanticsLabel: entry.value == null
                        ? loc.tr(failed ? 'request_failed' : 'loading')
                        : null,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w900)),
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(loc.tr(entry.key),
                            style: const TextStyle(
                                fontSize: 12, color: PortalStyle.muted)))),
              ])),
            ],
          ]),
        ));
  }
}
