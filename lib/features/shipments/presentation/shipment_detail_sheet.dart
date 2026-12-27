import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show Bidi;

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/live_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/preview_badge.dart';
import '../data/shipments_api.dart';
import '../domain/shipment_entity.dart';
import 'shipment_progress.dart';
import 'shipment_summary.dart';

class ShipmentCard extends StatelessWidget {
  const ShipmentCard(
      {required this.item, required this.loc, required this.onTap, super.key});
  final ShipmentEntity item;
  final AppLocaleController loc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = shipmentDate(context, item);
    final incoming = item.direction == ShipmentDirection.received;
    final delivered = item.statusKey == 'delivered';
    final cities =
        [item.fromCity, item.toCity].where((city) => city.isNotEmpty);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFEAF2FF),
                  child: Icon(incoming ? Icons.south_west : Icons.north_east,
                      color: AppColors.navy),
                ),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(spacing: 6, runSpacing: 4, children: [
                      Text(item.trackingNumber,
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      if (item.isSample) PreviewBadge(loc, compact: true),
                    ]),
                    Text([
                      loc.tr(incoming ? 'received' : 'sent'),
                      if (item.carrier.isNotEmpty) item.carrier,
                    ].join(' · ')),
                  ],
                )),
                const Icon(Icons.arrow_forward_ios_rounded,
                    size: 15, color: AppColors.textMuted),
              ]),
              const Divider(height: 26),
              if (cities.isNotEmpty) ...[
                Text(cities.join(loc.isArabic ? ' ← ' : ' → '),
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
              ],
              Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 10,
                  children: [
                    Text(loc.tr(item.statusKey),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: delivered
                              ? const Color(0xFF147342)
                              : AppColors.navy,
                        )),
                    Text(date,
                        textDirection: Bidi.hasAnyRtl(date)
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textMuted)),
                  ]),
            ],
          ),
        ),
      ),
    );
  }
}

class ShipmentDetailSheet extends StatefulWidget {
  const ShipmentDetailSheet(
      {required this.shipment, required this.loc, this.onChanged, super.key});
  final ShipmentEntity shipment;
  final AppLocaleController loc;
  final VoidCallback? onChanged;

  @override
  State<ShipmentDetailSheet> createState() => _ShipmentDetailSheetState();
}

class _ShipmentDetailSheetState extends State<ShipmentDetailSheet> {
  late ShipmentEntity shipment = widget.shipment;
  AppLocaleController get loc => widget.loc;
  ShipmentsApi? api;
  Timer? timer;
  bool busy = false;
  bool stale = false;
  bool showTimes = false;
  String? notice;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (shipment.isSample || api != null) return;
    final client = LiveScope.maybeOf(context);
    if (client == null) return;
    api = ShipmentsApi(client);
    if (shipment.history == null) refresh();
    timer = Timer.periodic(const Duration(seconds: 45), (_) {
      if (shipment.isInProgress &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
          ModalRoute.of(context)?.isCurrent == true) {
        refresh();
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> confirmCancellation() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(loc.tr('cancel_shipment')),
        content: Text(
            '${shipment.trackingNumber}\n${loc.tr('shipment_cancel_confirm')}'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(loc.tr('shipment_cancel_keep'))),
          FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(loc.tr('cancel_shipment'))),
        ],
      ),
    );
    if (mounted && confirmed == true) await refresh(cancel: true);
  }

  Future<void> refresh({bool cancel = false}) async {
    final live = api;
    if (busy || live == null) return;
    setState(() {
      busy = true;
      notice = null;
    });
    if (cancel) {
      // The user may close the sheet while the server is processing the POST.
      // Capture the parent callback before awaiting, independently of this route.
      final changed = widget.onChanged;
      try {
        await live.cancelShipment(shipment.trackingNumber);
        shipment = shipment.asCancelled();
        notice = 'shipment_cancel_success';
      } on Exception {
        notice = 'shipment_cancel_error';
      }
      // A timed-out cancellation may already have reached the server.
      changed?.call();
      if (!mounted) return;
    }
    try {
      final latest = await live.trackShipment(shipment.trackingNumber);
      if (!mounted) return;
      if (latest == null) {
        throw const FormatException('Missing shipment');
      }
      if (!cancel && latest.statusKey != shipment.statusKey) {
        widget.onChanged?.call();
      }
      if (shipment.statusKey == 'cancelled' && latest.statusKey != 'cancelled') {
        throw const FormatException('Cancellation has not propagated');
      }
      shipment = latest;
      stale = false;
      if (cancel && latest.statusKey == 'cancelled') {
        notice = 'shipment_cancel_success';
      }
    } on Exception {
      stale = true;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.sizeOf(context).width < 400 ? 16.0 : 22.0;
    final history = api != null ||
        shipment.history != null ||
        (shipment.isSample && shipment.stepIndex >= 0);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(inset, 12, inset, 22),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (shipment.isSample)
            Align(
                alignment: AlignmentDirectional.centerStart,
                child: PreviewBadge(loc)),
          LayoutBuilder(builder: (context, box) {
            final badge = ShipmentStatusBadge(shipment.statusKey, loc);
            final length = shipment.trackingNumber.length;
            final scale = MediaQuery.textScalerOf(context);
            final inline = length <= 16 &&
                box.maxWidth >= scale.scale(length <= 10 ? 350 : 440);
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                        child: Row(children: [
                      Flexible(
                          child: SelectableText(shipment.trackingNumber,
                              textDirection: TextDirection.ltr,
                              style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.navy))),
                      IconButton(
                          tooltip:
                              MaterialLocalizations.of(context).copyButtonLabel,
                          onPressed: () => Clipboard.setData(
                              ClipboardData(text: shipment.trackingNumber)),
                          icon: const Icon(Icons.copy_outlined, size: 18)),
                    ])),
                    if (inline)
                      ConstrainedBox(
                          constraints:
                              BoxConstraints(maxWidth: box.maxWidth * .42),
                          child: badge),
                    const CloseButton(),
                  ]),
                  if (!inline) badge,
                ]);
          }),
          const SizedBox(height: 12),
          ShipmentSummary(shipment, loc),
          if (history) ...[
            const Divider(height: 24),
            Row(children: [
              Expanded(
                  child: Text(loc.tr('shipment_history'),
                      style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 17,
                          fontWeight: FontWeight.w800))),
              if (shipment.history?.any((event) => event.occurredAt != null) ==
                  true)
                IconButton(
                    tooltip: loc.tr(
                        showTimes ? 'shipment_hide_times' : 'shipment_times'),
                    isSelected: showTimes,
                    selectedIcon: const Icon(Icons.schedule_rounded, size: 20),
                    icon: const Icon(Icons.schedule_outlined, size: 20),
                    onPressed: () => setState(() => showTimes = !showTimes)),
              if (api != null)
                IconButton(
                    tooltip: loc.tr('refresh'),
                    onPressed: busy ? null : refresh,
                    icon: const Icon(Icons.refresh_rounded, size: 21)),
            ]),
            if (busy) const LinearProgressIndicator(),
            if (notice case final key?) Text(loc.tr(key)),
            if (stale) Text(loc.tr('shipment_history_error')),
            const SizedBox(height: 6),
            if (shipment.history != null ||
                shipment.isSample ||
                (!busy && !stale))
              ShipmentProgress(shipment, loc, showTimes: showTimes),
            if (shipment.canCancel &&
                api != null &&
                !stale &&
                shipment.isInProgress)
              Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: OutlinedButton(
                      onPressed: busy ? null : confirmCancellation,
                      child: Text(loc.tr('cancel_shipment')))),
          ],
        ]),
      ),
    );
  }
}
