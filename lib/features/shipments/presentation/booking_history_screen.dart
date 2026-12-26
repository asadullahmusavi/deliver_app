import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../new_shipment/data/cash_checkout.dart';

class BookingHistoryScreen extends StatefulWidget {
  const BookingHistoryScreen(
      {required this.client, required this.loc, super.key});
  final ApiClient client;
  final AppLocaleController loc;

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> {
  int page = 1;
  late var result = BookingRequest.load(widget.client, page);
  String? submitting;

  void load(int number) {
    setState(() {
      page = number;
      result = BookingRequest.load(widget.client, page);
    });
  }

  Future<void> collect(BookingRequest item) async {
    if (submitting != null || !item.canCollect) return;
    setState(() => submitting = item.id);
    String message;
    try {
      await createCashReference(widget.client, item.id);
      message = 'booking_created';
    } catch (_) {
      message = 'checkout_retry';
    }
    if (!mounted) return;
    submitting = null;
    // Reconcile timeouts as well as successes with the authoritative receipt.
    load(page);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(widget.loc.tr(message))));
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    final busy = submitting != null;
    return Scaffold(
      appBar: AppBar(title: Text(tr('booking_history')), actions: [
        IconButton(
            tooltip: tr('refresh'),
            icon: const Icon(Icons.refresh),
            onPressed: busy ? null : () => load(page)),
      ]),
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: FutureBuilder(
            future: result,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              final data = snapshot.data;
              if (data == null) {
                return Center(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(tr('booking_error')),
                  TextButton(
                      onPressed: () => load(page), child: Text(tr('retry'))),
                  if (page > 1)
                    TextButton(
                        onPressed: () => load(page - 1),
                        child: Text(tr('booking_previous'))),
                ]));
              }
              return ListView(
                  key: ValueKey(page),
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (data.items.isEmpty && page == 1)
                      Text(tr('booking_empty')),
                    for (final item in data.items) receipt(item),
                    Wrap(alignment: WrapAlignment.spaceBetween, children: [
                      if (page > 1)
                        TextButton(
                            onPressed: busy ? null : () => load(page - 1),
                            child: Text(tr('booking_previous'))),
                      if (data.more)
                        TextButton(
                            onPressed: busy ? null : () => load(page + 1),
                            child: Text(tr('booking_next'))),
                    ]),
                  ]);
            }),
      ))),
    );
  }

  Widget receipt(BookingRequest item) {
    final tr = widget.loc.tr;
    final busy = submitting != null;
    return Card(
        key: ValueKey(item.id),
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Wrap(alignment: WrapAlignment.spaceBetween, spacing: 8, children: [
              Text('${item.total} OMR',
                  textDirection: TextDirection.ltr,
                  style: Theme.of(context).textTheme.titleLarge),
              Text(item.date, textDirection: TextDirection.ltr),
            ]),
            const SizedBox(height: 8),
            Text(tr(item.status == 'pending_review'
                ? 'booking_review'
                : 'booking_unknown')),
            const Divider(height: 24),
            Text(tr('booking_id')),
            SelectableText(item.id, textDirection: TextDirection.ltr),
            const SizedBox(height: 12),
            Text(tr(switch (item.paymentStatus) {
              'pending' => 'booking_unpaid',
              'awaiting_collection' => 'checkout_awaiting',
              _ => 'booking_unknown',
            })),
            if (item.paymentId case final id?) ...[
              Text(tr('checkout_reference')),
              SelectableText(id, textDirection: TextDirection.ltr),
            ],
            if (item.canCollect) ...[
              const SizedBox(height: 8),
              Text(tr('checkout_collection_hint')),
              FilledButton(
                  onPressed: busy ? null : () => collect(item),
                  child: submitting == item.id
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(tr('checkout_collection'))),
            ],
          ]),
        ));
  }
}
