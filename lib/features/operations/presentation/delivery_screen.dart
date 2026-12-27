import 'package:flutter/material.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/portal_style.dart';
import '../../account/data/account_repository.dart';
import '../data/delivery.dart';
import 'delivery_task_card.dart';
import 'work_queue.dart';

class DeliveryScreen extends StatefulWidget {
  const DeliveryScreen({
    super.key,
    required this.client,
    required this.loc,
    required this.account,
  });

  final ApiClient client;
  final AppLocaleController loc;
  final AccountProfile account;

  static String titleKey(AccountProfile account) => account.canConfirmDelivery
      ? account.canDeliver
          ? 'delivery_tasks'
          : 'delivery_confirmations'
      : 'delivery_queue';

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen>
    with WorkQueue<DeliveryScreen, DeliveryPage> {
  bool forbidden = false;
  bool confirming = false;
  String? pending;
  String tr(String key) => widget.loc.tr(key);

  @override
  Future<DeliveryPage> fetchPage(int number) =>
      DeliveryTask.load(widget.client, widget.account, number);

  @override
  bool isEmpty(DeliveryPage data) => data.items.isEmpty && !data.more && data.unavailable == 0;

  Future<void> advance(DeliveryTask task) async {
    if (pending != null || confirming) return;
    confirming = true;
    final confirmed = await confirmDeliveryStep(context, task, widget.loc);
    confirming = false;
    if (!mounted || confirmed == null) return;
    setState(() => pending = task.tracking);

    String notice;
    try {
      await task.advance(widget.client, verifiedCod: confirmed.verifiedCod);
      notice = task.next;
    } catch (e) {
      notice = switch (e is AppException ? e.statusCode : null) {
        403 => 'delivery_forbidden',
        404 || 409 || 422 => 'delivery_stale',
        _ => 'delivery_unknown',
      };
    }
    if (!mounted) return;
    pending = null;
    if (notice == 'delivery_forbidden') {
      setState(() => forbidden = true);
      return;
    }
    // Even after a lost reply, reload before offering another action.
    load(page);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(tr(notice))));
  }

  @override
  Widget build(BuildContext context) {
    final busy = pending != null;
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(
          title: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(tr(DeliveryScreen.titleKey(widget.account))),
          ),
          actions: [
            if (!forbidden)
              IconButton(
                tooltip: tr('refresh'),
                onPressed: busy ? null : () => load(page),
                icon: const Icon(Icons.refresh),
              ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: FutureBuilder(
                future: result,
                builder: (context, snapshot) {
                  final error = snapshot.error;
                  if (forbidden ||
                      error is AppException && error.statusCode == 403) {
                    return Center(
                      child: Text(tr('delivery_forbidden'),
                          textAlign: TextAlign.center),
                    );
                  }
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final data = snapshot.data;
                  return ListView(
                    key: ValueKey(page),
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (data != null && (data.unavailable > 0 || data.items.isEmpty && data.more))
                      Padding(padding: const EdgeInsets.only(bottom: 16),
                          child: Text(tr('ops_unavailable'))),
                    if (data == null) ...[
                        Text(tr('request_failed'), textAlign: TextAlign.center),
                        TextButton(
                          onPressed: () => load(page),
                          child: Text(tr('retry')),
                        ),
                      ] else if (isEmpty(data)) ...[
                        const Icon(Icons.task_alt_rounded,
                            size: 44, color: PortalStyle.blue),
                        const SizedBox(height: 12),
                        Text(tr('delivery_empty'), textAlign: TextAlign.center),
                      ] else
                        for (final task in data.items)
                          DeliveryTaskCard(
                            key: ValueKey(task.tracking),
                            task: task,
                            loc: widget.loc,
                            working: pending == task.tracking,
                            onAdvance: busy ? null : () => advance(task),
                          ),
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
}
