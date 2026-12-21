import 'package:flutter/material.dart';
import '../../../core/config/env.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../shared/widgets/portal_brand.dart';
import '../../../shared/widgets/request_feedback.dart';
import '../domain/shipment_entity.dart';
import '../domain/shipments_repository.dart';
import 'shipment_detail_sheet.dart';
import 'shipments_controller.dart';

class ShipmentsScreen extends StatefulWidget {
  const ShipmentsScreen({required this.repository, required this.loc, required this.onNew, super.key});
  final ShipmentsRepository repository;
  final AppLocaleController loc;
  final VoidCallback onNew;

  @override
  State<ShipmentsScreen> createState() => _ShipmentsScreenState();
}

class _ShipmentsScreenState extends State<ShipmentsScreen> {
  late final controller = ShipmentsController(widget.repository);

  @override
  void initState() {
    super.initState();
    controller.loadShipments();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void details(ShipmentEntity shipment) =>
      showDetails(context, shipment, widget.loc);

  @override
  Widget build(BuildContext context) {
    final loc = widget.loc;
    final tr = loc.tr;
    const filters = ['tab_all', 'tab_sent', 'tab_received', 'tab_in_progress'];
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final items = controller.filteredItems;
        final records = controller.data ?? const <ShipmentEntity>[];
        return RefreshIndicator(
          onRefresh: controller.loadShipments,
          child: ListView.builder(
            key: const PageStorageKey<String>('shipments'),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 112),
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            itemCount: items.length + 1,
            itemBuilder: (context, i) {
              if (i > 0) {
                final item = items[i - 1];
                return ShipmentCard(item: item, loc: loc, onTap: () => details(item));
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(tr('nav_all_shipments'), style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 12),
                  TrackingField(repository: widget.repository, loc: loc),
                  if (AppEnv.demo) RewardsCard(loc),
                  Row(children: [
                    for (final stat in {
                      'sent': records.where((e) => e.direction == ShipmentDirection.sent).length,
                      'received': records.where((e) => e.direction == ShipmentDirection.received).length,
                      'in_progress': records.where((e) => e.isInProgress).length,
                      'delivered': records.where((e) => e.statusKey == 'delivered').length,
                    }.entries)
                      Expanded(child: Card(child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Column(children: [
                          Text('${stat.value}', style: Theme.of(context).textTheme.titleLarge),
                          Text(tr(stat.key), textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 11)),
                        ]),
                      ))),
                  ]),
                  const SizedBox(height: 20),
                  Row(children: [
                    Expanded(child: Text(tr('nav_shipments'),
                        style: Theme.of(context).textTheme.titleLarge)),
                    IconButton.filledTonal(
                      tooltip: tr('nav_new_shipment'),
                      onPressed: widget.onNew,
                      icon: const Icon(Icons.add),
                    ),
                  ]),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(children: [
                      for (final filter in ShipmentTabFilter.values)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: ChoiceChip(
                            label: Text(tr(filters[filter.index])),
                            selected: controller.activeTab == filter,
                            onSelected: (_) => controller.setTab(filter),
                          ),
                        ),
                    ]),
                  ),
                  if (controller.busy)
                    const LinearProgressIndicator()
                  else if (items.isEmpty)
                    RequestFeedback(loc, retry: controller.failed ? controller.loadShipments : null),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class TrackingField extends StatefulWidget {
  const TrackingField({required this.repository, required this.loc, super.key});
  final ShipmentsRepository repository;
  final AppLocaleController loc;

  @override
  State<TrackingField> createState() => _TrackingFieldState();
}

class _TrackingFieldState extends State<TrackingField> {
  late final controller = ShipmentsController(widget.repository);
  final input = TextEditingController();
  String? error;

  @override
  void dispose() {
    input.dispose();
    controller.dispose();
    super.dispose();
  }

  void details(ShipmentEntity shipment) =>
      showDetails(context, shipment, widget.loc);

  Future<void> track() async {
    if (controller.tracking.busy) return;
    if (input.text.trim().isEmpty) {
      setState(() => error = 'track_placeholder');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => error = null);
    await controller.track(input.text);
    if (!mounted) return;
    final result = controller.tracking.data;
    if (result != null) {
      details(result);
    } else {
      setState(() => error = controller.tracking.failed ? 'request_failed' : 'track_not_found');
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    return ListenableBuilder(
      listenable: controller.tracking,
      builder: (context, _) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(tr('track_shipment'), style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        TextField(
          controller: input,
          textDirection: TextDirection.ltr,
          autocorrect: false,
          readOnly: controller.tracking.busy,
          onChanged: (_) {
            if (error != null) setState(() => error = null);
          },
          onSubmitted: (_) => track(),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: tr('track_placeholder'),
            errorText: error == null ? null : tr(error!),
            helperText: AppEnv.demo ? tr('track_example') : null,
            prefixIcon: const Icon(Icons.search, size: 18),
            suffixIcon: Padding(
              padding: const EdgeInsets.all(4),
              child: FilledButton(
                onPressed: controller.tracking.busy ? null : track,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF102052),
                  minimumSize: const Size(56, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                child: Text(tr(controller.tracking.busy ? 'loading' : 'track_btn')),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
void showDetails(BuildContext context, ShipmentEntity shipment, AppLocaleController loc) {
  final sheet = ShipmentDetailSheet(shipment: shipment, loc: loc);
  if (MediaQuery.sizeOf(context).width >= 640) {
    showDialog<void>(context: context, builder: (_) => Dialog(
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: sheet),
    ));
  } else {
    showModalBottomSheet<void>(context: context, useSafeArea: true,
        isScrollControlled: true, showDragHandle: true, builder: (_) => sheet);
  }
}
