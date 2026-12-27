import 'package:flutter/material.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/portal_style.dart';
import '../data/dispatch.dart';
import 'work_queue.dart';

class DispatchScreen extends StatefulWidget {
  const DispatchScreen({super.key, required this.client, required this.loc});
  final ApiClient client;
  final AppLocaleController loc;

  @override
  State<DispatchScreen> createState() => _DispatchScreenState();
}

class _DispatchScreenState extends State<DispatchScreen>
    with WorkQueue<DispatchScreen, DispatchPage> {
  String? pending;
  bool forbidden = false;
  String tr(String key) => widget.loc.tr(key);

  @override
  Future<DispatchPage> fetchPage(int number) =>
      DispatchPage.load(widget.client, number);

  @override
  bool isEmpty(DispatchPage data) => data.items.isEmpty && !data.more;

  Future<void> assign(DispatchItem item, DispatchPage data) async {
    if (pending != null) return;
    int? driver;
    int? branch = item.branchId;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          scrollable: true,
          title: Text(tr('dispatch_assign')),
          content: SizedBox(
            width: 380,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _destination(item),
                  const SizedBox(height: 20),
                  if (item.branchId != null)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.lock_outline),
                      title: Text(data.branches[item.branchId]!),
                      subtitle: Text(tr('dispatch_branch')),
                    )
                  else
                    _choice('dispatch_branch', data.branches,
                        (id) => update(() => branch = id)),
                  const SizedBox(height: 12),
                  _choice('dispatch_driver', item.eligibleDrivers(data.drivers),
                      (id) => update(() => driver = id)),
                  if (item.quoteFor(driver) case final price?)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text("${tr(price['default'] == true ? 'dispatch_default_rate' : 'dispatch_area_rate')} · ${price['rate']} OMR"),
                    ),
                ]),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: Text(tr('ops_back'))),
            FilledButton(
              onPressed: driver == null || branch == null
                  ? null
                  : () => Navigator.pop(dialog, true),
              child: Text(tr('dispatch_confirm')),
            ),
          ],
        ),
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => pending = item.tracking);
    String message;
    try {
      await item.assign(widget.client, driver: driver!, branch: branch!);
      message = 'assigned_to_driver';
    } catch (e) {
      message = switch (e is AppException ? e.statusCode : null) {
        403 => 'dispatch_forbidden',
        404 || 409 || 422 => 'dispatch_stale',
        _ => 'dispatch_unknown',
      };
    }
    if (!mounted) return;
    pending = null;
    if (message == 'dispatch_forbidden') {
      setState(() => forbidden = true);
      return;
    }
    // Refresh even after a lost response. Never repeat an assignment automatically.
    load(page);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(tr(message))));
  }

  Widget _choice(
          String label, Map<int, String> options, ValueChanged<int?> change) =>
      DropdownButtonFormField<int>(
        isExpanded: true,
        decoration: InputDecoration(labelText: tr(label)),
        items: [
          for (final entry in options.entries)
            DropdownMenuItem(
                value: entry.key,
                child: Text(entry.value, overflow: TextOverflow.ellipsis)),
        ],
        onChanged: change,
      );

  @override
  Widget build(BuildContext context) {
    final busy = pending != null;
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(title: Text(tr('dispatch_queue')), actions: [
          if (!forbidden)
            IconButton(
              tooltip: tr('refresh'),
              onPressed: busy ? null : () => load(page),
              icon: const Icon(Icons.refresh),
            ),
        ]),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: FutureBuilder(
                future: result,
                builder: (context, snapshot) {
                  final error = snapshot.error;
                  if (forbidden ||
                      error is AppException && error.statusCode == 403) {
                    return Center(
                        child: Text(tr('dispatch_forbidden'),
                            textAlign: TextAlign.center));
                  }
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final data = snapshot.data;
                  return ListView(
                    key: ValueKey(page),
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (data == null) ...[
                        Text(tr('request_failed'), textAlign: TextAlign.center),
                        TextButton(
                            onPressed: () => load(page),
                            child: Text(tr('retry'))),
                      ] else if (data.items.isEmpty) ...[
                        const Icon(Icons.task_alt_rounded,
                            size: 44, color: PortalStyle.blue),
                        const SizedBox(height: 10),
                        Text(tr(data.more ? 'ops_unavailable' : 'dispatch_empty'), textAlign: TextAlign.center),
                      ] else
                        for (final item in data.items) _card(item, data),
                      Wrap(alignment: WrapAlignment.spaceBetween, children: [
                        if (page > 1)
                          TextButton(
                            onPressed: busy ? null : () => load(page - 1),
                            child: Text(tr('booking_previous')),
                          ),
                        if (data?.more == true)
                          TextButton(
                            onPressed: busy ? null : () => load(page + 1),
                            child: Text(tr('booking_next')),
                          ),
                      ]),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _destination(DispatchItem item) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.tracking,
              textDirection: TextDirection.ltr,
              style: Theme.of(context).textTheme.titleMedium),
          Text([item.city, item.area].where((v) => v.isNotEmpty).join(' · ')),
        ],
      );

  Widget _card(DispatchItem item, DispatchPage data) {
    final branch = data.branches[item.branchId];
    final blocked = item.eligibleDrivers(data.drivers).isEmpty
        ? 'dispatch_drivers_missing'
        : data.branches.isEmpty || item.branchId != null && branch == null
            ? 'dispatch_branch_missing'
            : null;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _destination(item),
          Text(
              [
                if (item.service == 'vip' || item.service == 'standard')
                  tr('quote_${item.service}'),
                if (branch != null) branch,
              ].join(' · '),
              style: const TextStyle(color: PortalStyle.muted)),
          const SizedBox(height: 12),
          if (blocked != null)
            Text(tr(blocked))
          else if (pending == item.tracking)
            const LinearProgressIndicator()
          else
            FilledButton.icon(
              onPressed: pending == null ? () => assign(item, data) : null,
              icon: const Icon(Icons.local_shipping_outlined),
              label: Text(tr('dispatch_assign')),
            ),
        ]),
      ),
    );
  }
}
