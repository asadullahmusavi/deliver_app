import 'package:flutter/material.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/load_state.dart';
import '../../../shared/widgets/oman_route_map.dart';
import '../../../shared/widgets/request_feedback.dart';
import '../../branches/data/branches_repository_impl.dart';
import '../../shipments/domain/shipments_repository.dart';
import '../../../core/config/env.dart';
import 'demo_planner.dart';
import 'new_shipment_controller.dart';

class NewShipmentScreen extends StatefulWidget {
  const NewShipmentScreen({required this.client, required this.loc, required this.branches, required this.shipments, super.key});
  final ShipmentsRepository shipments;
  final ApiClient client;
  final AppLocaleController loc;
  final BranchesRepositoryImpl branches;

  @override
  State<NewShipmentScreen> createState() => _NewShipmentScreenState();
}

class _NewShipmentScreenState extends State<NewShipmentScreen> {
  late final model = NewShipmentController(widget.client);
  final branches = LoadState<List<String>>();
  String pin = 'to';
  OmanRouteResult? route;

  @override
  void initState() {
    super.initState();
    if (!AppEnv.demo) loadBranches();
  }

  Future<void> loadBranches() => branches.run(widget.branches.fetchBranches);

  @override
  void dispose() {
    branches.dispose();
    model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = widget.loc;
    if (AppEnv.demo) return DemoPlanner(loc, widget.shipments);
    final tr = loc.tr;
    return ListenableBuilder(
      listenable: Listenable.merge([model, branches]),
      builder: (context, _) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 112),
        children: [
          Text(tr('route_title'), style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 6),
          Text(tr('map_help')),
          const SizedBox(height: 12),
          Wrap(spacing: 8, children: [
            for (final key in ['from', 'to'])
              ChoiceChip(
                label: Text(tr('${key}_label')),
                selected: pin == key,
                onSelected: (_) => setState(() => pin = key),
              ),
          ]),
          const SizedBox(height: 8),
          SizedBox(
            height: 280,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: AbsorbPointer(
                absorbing: model.busy,
                child: OmanRouteMap(
                  fromPoint: model.from,
                  toPoint: model.to,
                  fromLabel: tr('from_label'),
                  toLabel: tr('to_label'),
                  selectionMode: pin,
                  selectedPinId: pin,
                  onFromChanged: (point) {
                    if (model.from != point) route = null;
                    pin = 'to';
                    model.update(origin: point);
                  },
                  onToChanged: (point) {
                    if (model.to != point) route = null;
                    model.update(destination: point);
                  },
                  onRouteComputed: (result) => setState(() => route = result),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('${tr('from_label')}  ${NewShipmentController.coordinates(model.from)}'),
          Text('${tr('to_label')}  ${NewShipmentController.coordinates(model.to)}'),
          if (route != null)
            Text('${tr(route!.isEstimated ? 'estimate' : 'road')} · '
                '${route!.distanceKm.toStringAsFixed(1)} ${tr('km')}'),
          const SizedBox(height: 16),
          if (branches.busy)
            const LinearProgressIndicator()
          else if (branches.failed)
            RequestFeedback(loc, retry: loadBranches)
          else
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: model.branch ?? '',
              decoration: InputDecoration(labelText: tr('delivery_method')),
              items: [
                DropdownMenuItem(value: '', child: Text(tr('home_delivery'))),
                for (final name in branches.data?.toSet() ?? <String>{})
                  DropdownMenuItem(value: name,
                      child: Text('${tr('branch_pickup')} · $name', overflow: TextOverflow.ellipsis)),
              ],
              onChanged: model.busy ? null :
                  (value) => model.chooseBranch(value == '' ? null : value),
            ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: Text(tr('orders'))),
            IconButton(
              tooltip: tr('remove_order'),
              onPressed: model.busy || model.orders <= 1
                  ? null : () => model.update(count: model.orders - 1),
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text('${model.orders}', style: Theme.of(context).textTheme.titleLarge),
            IconButton(
              tooltip: tr('add_order'),
              onPressed: model.busy ? null : () => model.update(count: model.orders + 1),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ]),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: model.busy || model.from == model.to ? null : model.compare,
            child: Text(tr(model.busy ? 'loading' : 'compare')),
          ),
          const SizedBox(height: 8),
          Text(tr(model.from == model.to ? 'same_points' : 'preview_only')),
          if (model.failed || model.data?.isEmpty == true)
            RequestFeedback(loc, retry: model.failed ? model.compare : null),
          if (model.data?.isNotEmpty == true) ...[
            Wrap(spacing: 8, children: [
              for (final fastest in [false, true])
                ChoiceChip(
                  label: Text(tr(fastest ? 'fastest' : 'cheapest')),
                  selected: model.fastest == fastest,
                  onSelected: (_) => model.sort(fastest),
                ),
            ]),
            for (final quote in model.data!)
              Card(child: ListTile(
                title: Text(quote.carrier),
                subtitle: Text('${quote.hours} ${tr('hours')}'),
                trailing: Text(AppFormatters.formatOmr(quote.priceOmr,
                    localeCode: loc.locale.languageCode)),
              )),
          ],
        ],
      ),
    );
  }
}
