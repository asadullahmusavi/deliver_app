import 'package:flutter/material.dart';
import '../../../core/config/env.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/app_colors.dart';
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
  final input = TextEditingController();
  String? error;

  @override
  void dispose() {
    input.dispose();
    controller.dispose();
    super.dispose();
  }

  void details(ShipmentEntity shipment) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ShipmentDetailSheet(shipment: shipment, loc: widget.loc),
    );
  }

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
    final loc = widget.loc;
    final tr = loc.tr;
    const filters = ['tab_all', 'tab_sent', 'tab_received', 'tab_in_progress'];
    return ListenableBuilder(
      listenable: Listenable.merge([controller, controller.tracking]),
      builder: (context, _) {
        final items = controller.filteredItems;
        final busy = controller.tracking.busy;
        return RefreshIndicator(
          onRefresh: controller.loadShipments,
          child: ListView.builder(
            key: const PageStorageKey<String>('shipments'),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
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
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(
                        colors: [AppColors.navyDeep, Color(0xFF164DA7)],
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tr('track_shipment'), style: const TextStyle(
                          color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800,
                        )),
                        const SizedBox(height: 16),
                        TextField(
                          controller: input,
                          textDirection: TextDirection.ltr,
                          autocorrect: false,
                          readOnly: busy,
                          onChanged: (_) {
                            if (error != null) setState(() => error = null);
                          },
                          onSubmitted: (_) => track(),
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: tr('track_placeholder'),
                            suffixIcon: busy
                                ? const Padding(padding: EdgeInsets.all(14),
                                    child: CircularProgressIndicator(strokeWidth: 2))
                                : IconButton.filled(
                                    tooltip: tr('track_btn'),
                                    onPressed: track,
                                    icon: const Icon(Icons.search),
                                  ),
                          ),
                        ),
                        if (error != null || AppEnv.demo)
                          Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text(tr(error ?? 'track_example'),
                                style: const TextStyle(color: Colors.white)),
                          ),
                      ],
                    ),
                  ),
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
