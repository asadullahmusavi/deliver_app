import 'package:flutter/material.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/theme/portal_style.dart';
import '../data/wallet_statement.dart';

/// Read-only statement. Funding and booking amounts are controlled by Laravel.
class WalletScreen extends StatefulWidget {
  const WalletScreen(this.client, this.loc, {super.key});
  final ApiClient client;
  final AppLocaleController loc;
  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  WalletStatement? statement;
  bool loading = false, failed = false, loadingOlder = false;
  String tr(String key) => widget.loc.tr('wallet_$key');

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load({bool older = false}) async {
    if (loading) return;
    setState(() {
      loading = true;
      failed = false;
      loadingOlder = older;
    });
    try {
      // Never merge a refreshed first page with stale entries from a previous visit.
      final data = await widget.client.getJson(ApiEndpoints.wallet,
          queryParameters: older ? {'before': statement!.before} : null);
      final page = WalletStatement.fromJson(data);
      if (!mounted) return;
      if (older && page.status != null) {
        statement!.entries.addAll(page.entries);
        statement!.before = page.before;
      } else {
        statement = page;
      }
    } catch (_) {
      if (mounted) failed = true;
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Widget summary(WalletStatement wallet) => Container(
      decoration: BoxDecoration(
          gradient: PortalStyle.navy, borderRadius: BorderRadius.circular(22)),
      padding: const EdgeInsets.all(20),
      child: DefaultTextStyle(
          style:
              const TextStyle(color: Colors.white, fontSize: 15, height: 1.5),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 10, children: [
              const Icon(Icons.account_balance_wallet_outlined,
                  color: Colors.white),
              Text(tr(wallet.status!))
            ]),
            const SizedBox(height: 20),
            Text(tr('available')),
            Text(wallet.available!,
                textDirection: TextDirection.ltr,
                style:
                    const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            const Divider(color: Colors.white30, height: 28),
            Wrap(spacing: 10, children: [
              Text(tr('reserved')),
              Text(wallet.reserved!, textDirection: TextDirection.ltr)
            ]),
            if (!wallet.canPay)
              Text(tr('restricted'),
                  style: const TextStyle(color: Color(0xFFFFCF82))),
          ])));

  Widget transaction(WalletEntry entry) {
    final locale = MaterialLocalizations.of(context);
    final incoming = entry.amount.startsWith('+');
    return Card(
        margin: const EdgeInsets.only(bottom: 10),
        child: Padding(
            padding: const EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(spacing: 12, runSpacing: 4, children: [
                Text(
                    tr(entry.reference.startsWith('opening:')
                        ? 'opening'
                        : entry.type),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: PortalStyle.ink)),
                Text(entry.amount,
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: incoming
                            ? const Color(0xFF08704F)
                            : PortalStyle.ink)),
              ]),
              const SizedBox(height: 6),
              Text(
                  "${tr(entry.status)} · ${locale.formatMediumDate(entry.date)} ${entry.date.year} · ${locale.formatTimeOfDay(TimeOfDay.fromDateTime(entry.date))}",
                  style: const TextStyle(color: PortalStyle.muted)),
              Wrap(spacing: 8, children: [
                Text(tr('balance')),
                Text(entry.balance, textDirection: TextDirection.ltr)
              ]),
              const SizedBox(height: 6),
              SelectableText(entry.reference,
                  textDirection: TextDirection.ltr,
                  style:
                      const TextStyle(fontSize: 13, color: PortalStyle.muted)),
            ])));
  }

  Widget retry() => Column(children: [
        Text(tr('error'), textAlign: TextAlign.center),
        TextButton.icon(
            onPressed: () => load(older: loadingOlder),
            icon: const Icon(Icons.refresh),
            label: Text(tr('retry')))
      ]);

  @override
  Widget build(BuildContext context) {
    final wallet = statement;
    return Scaffold(
        backgroundColor: PortalStyle.mist,
        appBar: AppBar(title: Text(tr('title')), actions: [
          IconButton(
              tooltip: tr('refresh'),
              onPressed: loading ? null : () => load(),
              icon: const Icon(Icons.refresh))
        ]),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: RefreshIndicator(
                        onRefresh: () => load(),
                        child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(16),
                            children: [
                              if (loading && !loadingOlder)
                                const LinearProgressIndicator(),
                              if (failed && !loadingOlder) retry(),
                              if (wallet != null)
                                if (wallet.status == null)
                                  Text(tr('missing'),
                                      textAlign: TextAlign.center)
                                else ...[
                                  summary(wallet),
                                  Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 18),
                                      child: Text(tr('history'),
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge)),
                                  if (wallet.entries.isEmpty) Text(tr('empty')),
                                  ...wallet.entries.map(transaction),
                                  if (loadingOlder && failed)
                                    retry()
                                  else if (loadingOlder && loading)
                                    const LinearProgressIndicator()
                                  else if (wallet.before != null)
                                    OutlinedButton(
                                        onPressed: loading
                                            ? null
                                            : () => load(older: true),
                                        child: Text(tr('older'))),
                                ]
                            ]))))));
  }
}
