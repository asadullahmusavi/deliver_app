import 'package:flutter/material.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../new_shipment/data/cash_checkout.dart';
import '../data/shipments_api.dart';
import 'booking_request_card.dart';
import 'tracking_field.dart';

class BookingHistoryScreen extends StatefulWidget {
  const BookingHistoryScreen(
      {required this.client, required this.loc, this.onChanged, this.batchId, super.key});
  final String? batchId;
  final ApiClient client;
  final AppLocaleController loc;
  final VoidCallback? onChanged;

  @override
  State<BookingHistoryScreen> createState() => _BookingHistoryScreenState();
}

class _BookingHistoryScreenState extends State<BookingHistoryScreen> {
  int page = 1;
  late var result = BookingRequest.load(widget.client, page, batchId: widget.batchId);
  String? pending;
  String tr(String key) => widget.loc.tr(key);

  void load(int number) {
    setState(() {
      page = number;
      result = BookingRequest.load(widget.client, page, batchId: widget.batchId);
    });
  }

  void notify(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(tr(message))));

  Future<void> track(BookingRequest item, String code) async {
    if (pending != null) return;
    setState(() => pending = item.id);
    try {
      final shipment = await ShipmentsApi(widget.client).trackShipment(code);
      if (!mounted) return;
      if (shipment == null) {
        notify('track_not_found');
      } else {
        final changed = widget.onChanged;
        showDetails(context, shipment, widget.loc, onChanged: () {
          changed?.call();
          if (mounted) load(page);
        });
      }
    } catch (_) {
      if (mounted) notify('request_failed');
    } finally {
      if (mounted) setState(() => pending = null);
    }
  }

  Future<void> cancel(BookingRequest item) async {
    if (pending != null || !item.canCancel) return;
    final destinations = <BookingParcel, int>{};
    for (final parcel in item.parcels) {
      destinations[parcel] = (destinations[parcel] ?? 0) + 1;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: Text(tr('booking_cancel_title')),
        content:
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (item.parcels.isNotEmpty) ...[
            Text("${tr('booking_parcels')} · ${item.parcels.length}",
                style: Theme.of(dialog).textTheme.titleSmall),
            for (final group in destinations.entries) ...[
              const SizedBox(height: 8),
              Text(
                  group.value > 1
                      ? '${group.key.recipient} × ${group.value}'
                      : group.key.recipient,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(group.key.destination),
            ],
          ] else
            Text(tr('booking_parcels_unavailable')),
          const Divider(height: 24),
          Text(tr('booking_id'), style: Theme.of(dialog).textTheme.labelMedium),
          Text(item.id, textDirection: TextDirection.ltr),
          const SizedBox(height: 12),
          Text(tr('booking_cancel_detail')),
        ]),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(tr('booking_keep')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialog).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(tr('booking_cancel')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final changed = widget.onChanged;
    await update(item, 'booking_cancelled', () => item.cancel(widget.client));
    changed?.call();
  }

  Future<void> update(
    BookingRequest item,
    String success,
    Future<void> Function() action,
  ) async {
    if (pending != null) return;
    setState(() => pending = item.id);
    String message;
    try {
      await action();
      message = success;
    } on AppException catch (e) {
      message = e.statusCode == 409 ? 'booking_changed' : 'action_unconfirmed';
    } catch (_) {
      message = 'action_unconfirmed';
    }
    if (!mounted) return;
    pending = null;
    // An operator can approve or dispatch a request while this page is open.
    // Reconcile successes, conflicts and lost responses with the server.
    load(page);
    notify(message);
  }

  @override
  Widget build(BuildContext context) {
    final busy = pending != null;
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
                          onPressed: () => load(page),
                          child: Text(tr('retry'))),
                      if (page > 1)
                        TextButton(
                            onPressed: () => load(page - 1),
                            child: Text(tr('booking_previous'))),
                    ]),
                  );
                }
                return ListView(
                  key: PageStorageKey('booking-page-$page'),
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (data.unavailable > 0)
                      Text(tr('booking_unavailable')),
                    if (data.items.isEmpty && page == 1 && data.unavailable == 0 && !data.more)
                      Text(tr('booking_empty')),
                    for (final item in data.items)
                      BookingRequestCard(
                        key: ValueKey(item.id),
                        item: item,
                        loc: widget.loc,
                        busy: busy,
                        working: pending == item.id,
                        onCancel: () => cancel(item),
                        onCollect: () =>
                            update(item, 'booking_created', () async {
                          await createCashReference(widget.client, item.id);
                        }),
                        onTrack: (code) => track(item, code),
                      ),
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
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
