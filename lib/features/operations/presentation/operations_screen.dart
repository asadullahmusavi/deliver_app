import 'package:flutter/material.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/portal_style.dart';
import '../data/booking_review.dart';
import 'review_screen.dart';
import 'work_queue.dart';

class OperationsScreen extends StatefulWidget {
  const OperationsScreen({super.key, required this.client, required this.loc});

  final ApiClient client;
  final AppLocaleController loc;

  @override
  State<OperationsScreen> createState() => _OperationsScreenState();
}

class _OperationsScreenState extends State<OperationsScreen>
    with WorkQueue<OperationsScreen, ReviewPage> {
  @override
  Future<ReviewPage> fetchPage(int number) =>
      PendingBooking.load(widget.client, number);

  @override
  bool isEmpty(ReviewPage data) => data.items.isEmpty && !data.more && data.unavailable == 0;

  Future<void> review(PendingBooking booking) async {
    final changed = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => ReviewScreen(
          client: widget.client, loc: widget.loc, booking: booking),
    ));
    if (mounted && changed == true) load(page);
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    return Scaffold(
      appBar: AppBar(title: Text(tr('ops_queue')), actions: [
        IconButton(
            tooltip: tr('refresh'),
            icon: const Icon(Icons.refresh),
            onPressed: () => load(page)),
      ]),
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: FutureBuilder(
            future: result,
            builder: (_, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final data = snapshot.data;
              final error = snapshot.error;
              final forbidden =
                  error is AppException && error.statusCode == 403;
              return ListView(
                  key: ValueKey(page),
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (data != null && (data.unavailable > 0 || data.items.isEmpty && data.more))
                      Padding(padding: const EdgeInsets.only(bottom: 16),
                          child: Text(tr('ops_unavailable'))),
                    if (data == null) ...[
                      Text(tr(forbidden ? 'ops_forbidden' : 'booking_error'),
                          textAlign: TextAlign.center),
                      if (!forbidden)
                        TextButton(
                            onPressed: () => load(page),
                            child: Text(tr('retry'))),
                    ] else if (isEmpty(data)) ...[
                      const Icon(Icons.task_alt_rounded,
                          size: 44, color: PortalStyle.blue),
                      const SizedBox(height: 10),
                      Text(tr('ops_empty'), textAlign: TextAlign.center),
                    ] else
                      for (final item in data.items) _card(item),
                    Wrap(alignment: WrapAlignment.spaceBetween, children: [
                      if (page > 1)
                        TextButton(
                            onPressed: () => load(page - 1),
                            child: Text(tr('booking_previous'))),
                      if (data?.more == true)
                        TextButton(
                            onPressed: () => load(page + 1),
                            child: Text(tr('booking_next'))),
                    ]),
                  ]);
            }),
      ))),
    );
  }

  Widget _card(PendingBooking item) {
    final tr = widget.loc.tr;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => review(item),
        child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      children: [
                        Text('${item.total} OMR',
                            textDirection: TextDirection.ltr,
                            style: Theme.of(context).textTheme.titleLarge),
                        Text(item.date, textDirection: TextDirection.ltr),
                      ]),
                  const SizedBox(height: 10),
                  Text(item.origin,
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  Text("${tr('quote_parcels')} · ${item.orders.length}",
                      style: const TextStyle(color: PortalStyle.muted)),
                  const Divider(height: 24),
                  Row(children: [
                    Expanded(
                        child: Text(tr('ops_review'),
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: PortalStyle.blue))),
                    const Icon(Icons.arrow_forward, color: PortalStyle.blue),
                  ]),
                ])),
      ),
    );
  }
}
