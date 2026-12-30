import 'dart:async';

import 'package:flutter/material.dart';
import '../../engagement/presentation/merchant_signup.dart';
import '../../engagement/presentation/merchant_access.dart';

import '../../../core/config/env.dart';
import '../../auth/presentation/phone_enrollment.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/live_scope.dart';
import '../../../core/theme/portal_style.dart';
import '../../operations/presentation/operations_screen.dart';
import '../../operations/presentation/dispatch_screen.dart';
import '../../operations/presentation/delivery_screen.dart';
import '../../../core/utils/load_state.dart';
import '../../../shared/widgets/request_feedback.dart';
import '../../shipments/presentation/booking_history_screen.dart';
import '../../shipments/domain/shipments_repository.dart';
import '../../shipments/presentation/tracking_field.dart';
import '../data/account_repository.dart';
import 'inbox_controller.dart';
import 'push_control.dart';
import 'wallet_screen.dart';

class InboxScreen extends StatefulWidget {
  const InboxScreen(
      {required this.inbox,
      required this.shipments,
      required this.loc,
      super.key});
  final InboxController inbox;
  final ShipmentsRepository shipments;
  final AppLocaleController loc;

  @override
  State<InboxScreen> createState() => _InboxScreenState();
}

class _InboxScreenState extends State<InboxScreen> {
  final profile = LoadState<AccountProfile>();
  int? tracking;
  final _readFailures = <int>{};

  @override
  void initState() {
    super.initState();
    profile.run(widget.inbox.repository.profile);
  }

  @override
  void dispose() {
    profile.dispose();
    super.dispose();
  }

  Future<void> refresh() async {
    await Future.wait(
        [widget.inbox.refresh(), profile.run(widget.inbox.repository.profile)]);
  }

  Future<void> _markRead(ShipmentAlert alert) async {
    try {
      await widget.inbox.markRead(alert);
      if (mounted && _readFailures.contains(alert.id)) {
        setState(() => _readFailures.remove(alert.id));
      }
    } on Exception {
      if (mounted) setState(() => _readFailures.add(alert.id));
    }
  }

  Future<void> open(ShipmentAlert alert) async {
    if (tracking != null) return;
    // Reading is a separate write. Tracking must work even when it fails or stalls.
    if (!alert.read && !widget.inbox.marking(alert.id)) {
      unawaited(_markRead(alert));
    }
    final shipments = widget.shipments;
    final changed = shipments is ObservableShipmentsRepository
        ? shipments.invalidateShipments
        : null;
    try {
      if (_bookingAlert(alert)) {
        final client = LiveScope.maybeOf(context);
        if (client != null) {
          await Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => BookingHistoryScreen(
                    client: client,
                    loc: widget.loc,
                    onChanged: changed,
                    batchId:
                        RegExp(r'^[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$')
                                .hasMatch(alert.body.trim())
                            ? alert.body.trim()
                            : null),
              ));
        }
        return;
      }
      if (alert.tracking == null) return;
      setState(() => tracking = alert.id);
      final result = await shipments.trackShipment(alert.tracking!);
      if (!mounted || ModalRoute.isCurrentOf(context) == false) return;
      if (result == null) {
        message('track_not_found');
      } else {
        showDetails(context, result, widget.loc, onChanged: changed);
      }
    } on Exception {
      if (mounted) message('request_failed');
    } finally {
      if (mounted) setState(() => tracking = null);
    }
  }

  void message(String key) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(widget.loc.tr(key))));

  @override
  Widget build(BuildContext context) {
    final model = widget.inbox;
    final tr = widget.loc.tr;
    return Scaffold(
      backgroundColor: PortalStyle.mist,
      appBar: AppBar(title: Text(tr('notifications')), actions: [
        IconButton(
            tooltip: tr('refresh'),
            onPressed: refresh,
            icon: const Icon(Icons.refresh_rounded)),
      ]),
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListenableBuilder(
          listenable: Listenable.merge([profile, model]),
          builder: (context, _) {
            final alerts = model.data ?? const <ShipmentAlert>[];
            return RefreshIndicator(
              onRefresh: refresh,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: 1 +
                    (alerts.isEmpty ? 1 : alerts.length) +
                    (alerts.isNotEmpty &&
                            (model.hasMore || model.failed || model.busy)
                        ? 1
                        : 0),
                itemBuilder: (context, index) {
                  if (index == 0) return _accountSection();
                  if (index <= alerts.length) return _alert(alerts[index - 1]);
                  if (model.busy) return const LinearProgressIndicator();
                  if (model.failed) {
                    return RequestFeedback(widget.loc,
                        retry: model.hasMore ? model.loadMore : model.refresh);
                  }
                  if (alerts.isEmpty) {
                    return Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(tr('inbox_empty'),
                            textAlign: TextAlign.center));
                  }
                  return TextButton(
                      onPressed: model.loadMore, child: Text(tr('load_more')));
                },
              ),
            );
          },
        ),
      ))),
    );
  }

  Widget _accountSection() {
    final account = profile.data;
    final client = LiveScope.maybeOf(context);
    if (client == null || account == null) {
      return _profile();
    }
    Widget action(IconData icon, String label, WidgetBuilder builder) => Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Icon(icon),
            title: Text(widget.loc.tr(label)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await Navigator.push(
                  context, MaterialPageRoute<void>(builder: builder));
              if (mounted) await refresh();
            },
          ),
        );
    return Column(children: [
      _profile(),
      if (account.codEnabled)
        action(Icons.account_balance_wallet_outlined, 'wallet_title',
            (_) => WalletScreen(client, widget.loc)),
      PushControl(widget.loc, client, enabled: account.pushEnabled),
      if (AppEnv.phoneLogin)
        PhoneEnrollment(widget.loc, client, profile: account),
      if (account.canReview)
        action(Icons.fact_check_outlined, 'ops_queue',
            (_) => OperationsScreen(client: client, loc: widget.loc)),
      if (account.canDispatch)
        action(Icons.local_shipping_outlined, 'dispatch_queue',
            (_) => DispatchScreen(client: client, loc: widget.loc)),
      if (account.canDeliver || account.canConfirmDelivery)
        action(
            Icons.inventory_2_outlined,
            DeliveryScreen.titleKey(account),
            (_) => DeliveryScreen(
                client: client, loc: widget.loc, account: account)),
    ]);
  }

  Widget _profile() {
    final account = profile.data;
    if (profile.busy) return const SizedBox(height: 12);
    if (account == null) {
      return RequestFeedback(widget.loc,
          retry: () => profile.run(widget.inbox.repository.profile));
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          gradient: PortalStyle.navy, borderRadius: BorderRadius.circular(22)),
      child: Row(children: [
        const CircleAvatar(
            backgroundColor: Colors.white,
            child: Icon(Icons.person_outline_rounded, color: PortalStyle.ink)),
        const SizedBox(width: 14),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(account.name,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800)),
          if (account.phone?.isNotEmpty == true)
            Text(account.phone!,
                textDirection: TextDirection.ltr,
                style: const TextStyle(color: Colors.white70)),
          if (MerchantScope.maybeOf(context)?.access case final access?) ...[
            const SizedBox(height: 8),
            MerchantAction(widget.loc, access, onDark: true),
          ] else if (account.codEnabled)
            Text(widget.loc.tr('account_cod_enabled'),
                style: const TextStyle(color: PortalStyle.gold)),
        ])),
      ]),
    );
  }

  bool _bookingAlert(ShipmentAlert alert) =>
      const {'booking_rejected', 'booking_cancelled'}.contains(alert.titleKey);

  Widget _alert(ShipmentAlert alert) {
    final loading = widget.inbox.marking(alert.id) || tracking == alert.id;
    final time = alert.created;
    final dates = MaterialLocalizations.of(context);
    final action =
        !alert.read || alert.tracking != null || _bookingAlert(alert);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        leading: Icon(
            alert.read
                ? Icons.drafts_outlined
                : Icons.mark_email_unread_outlined,
            color: alert.read ? PortalStyle.muted : PortalStyle.blue,
            semanticLabel:
                widget.loc.tr(alert.read ? 'inbox_read' : 'inbox_unread')),
        title: Text(
            alert.titleKey == null
                ? alert.title
                : widget.loc.tr(alert.titleKey!),
            style: TextStyle(
                fontWeight: alert.read ? FontWeight.w500 : FontWeight.w800)),
        subtitle:
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(alert.body),
          if (!alert.read && !loading && _readFailures.contains(alert.id))
            Semantics(
                liveRegion: true,
                child: Text(widget.loc.tr('inbox_read_failed'),
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error))),
          if (time != null)
            Text(
                '${dates.formatMediumDate(time)} · ${dates.formatTimeOfDay(TimeOfDay.fromDateTime(time))}',
                style: const TextStyle(fontSize: 12, color: PortalStyle.muted)),
        ]),
        trailing: loading
            ? const SizedBox.square(
                dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : alert.tracking == null
                ? null
                : const Icon(Icons.chevron_right_rounded),
        onTap: action ? () => open(alert) : null,
      ),
    );
  }
}
