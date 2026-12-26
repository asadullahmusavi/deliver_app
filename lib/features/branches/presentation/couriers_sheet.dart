import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../../../core/utils/load_state.dart';
import '../../../shared/widgets/request_feedback.dart';
import '../data/branches_repository_impl.dart';

/// Services are supplied by the active rate directory. Availability for a
/// specific destination is always rechecked by the quote endpoint.
class CouriersSheet extends StatefulWidget {
  const CouriersSheet(this.repository, this.loc, {super.key});
  final BranchesRepositoryImpl repository;
  final AppLocaleController loc;

  @override
  State<CouriersSheet> createState() => _CouriersSheetState();
}

class _CouriersSheetState extends State<CouriersSheet> {
  final model = LoadState<List<Courier>>();

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() => model.run(widget.repository.couriers);

  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    return SafeArea(
        child: ListenableBuilder(
      listenable: model,
      builder: (context, _) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
        children: [
          Row(children: [
            Expanded(
                child: Text(tr('couriers'),
                    style: Theme.of(context).textTheme.titleLarge)),
            IconButton(
                onPressed: () => Navigator.pop(context),
                tooltip: tr('close'),
                icon: const Icon(Icons.close)),
          ]),
          if (model.busy)
            const LinearProgressIndicator()
          else if (model.data?.isNotEmpty != true)
            RequestFeedback(widget.loc, retry: model.failed ? load : null)
          else
            for (final courier in model.data!)
              Card(
                  child: ListTile(
                leading: const Icon(Icons.local_shipping_outlined,
                    color: PortalStyle.blue),
                title: Text(courier.name,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(courier.labels.isEmpty
                    ? tr('courier_none')
                    : courier.labels.map((key) => tr(key)).join(' · ')),
              )),
        ],
      ),
    ));
  }
}
