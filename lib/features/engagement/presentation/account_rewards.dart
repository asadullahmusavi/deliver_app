import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/theme/portal_style.dart';
import '../../../core/utils/load_state.dart';
import '../data/engagement_repository.dart';

class AccountRewards extends StatefulWidget {
  const AccountRewards(this.loc, this.client, {super.key});
  final AppLocaleController loc;
  final ApiClient client;

  @override
  State<AccountRewards> createState() => _AccountRewardsState();
}

class _AccountRewardsState extends State<AccountRewards> {
  late final repository = EngagementRepository(widget.client);
  final balance = LoadState<RewardsBalance>();
  bool inviting = false;
  bool inviteFailed = false;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() => balance.run(repository.rewards);

  @override
  void dispose() {
    balance.dispose();
    super.dispose();
  }

  Future<void> invite() async {
    if (inviting) return;
    setState(() {
      inviting = true;
      inviteFailed = false;
    });
    try {
      final result = await repository.invite();
      if (!mounted) return;
      final tr = widget.loc.tr;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: Text(tr('referral_code')),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            SelectableText(result.code, textDirection: TextDirection.ltr),
            if (result.link case final link?) ...[
              const SizedBox(height: 8),
              SelectableText(link, textDirection: TextDirection.ltr),
            ],
          ]),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(tr('close')),
            ),
            FilledButton.icon(
              icon: const Icon(Icons.copy, size: 18),
              label: Text(tr(result.link == null
                  ? 'copy_referral_code'
                  : 'copy_referral_link')),
              onPressed: () async {
                try {
                  await Clipboard.setData(
                      ClipboardData(text: result.link ?? result.code));
                  if (context.mounted) Navigator.pop(context);
                } on PlatformException {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(tr('referral_copy_failed'))));
                }
              },
            ),
          ],
        ),
      );
    } on Exception {
      inviteFailed = true;
    } finally {
      if (mounted) setState(() => inviting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    return ListenableBuilder(
      listenable: balance,
      builder: (context, _) {
        final rewards = balance.data;
        final bonus = rewards?.referralBonus ?? 0;
        return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                const Icon(Icons.card_giftcard,
                    color: PortalStyle.gold, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(tr('rewards_title'),
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15)),
                ),
                IconButton(
                  tooltip: tr(balance.failed ? 'retry' : 'refresh'),
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  onPressed: balance.busy ? null : refresh,
                ),
              ]),
              if (balance.busy)
                const LinearProgressIndicator()
              else if (balance.failed)
                Text(tr('request_failed'))
              else if (rewards != null) ...[
                Wrap(
                    spacing: 18,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('${rewards.points} ${tr('points_suffix')}',
                          style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: PortalStyle.gold)),
                      Text(tr('rewards_available',
                          params: {'n': '${rewards.freeShipments}'})),
                    ]),
                if (!rewards.active) Text(tr('rewards_history_only')),
                if (rewards.active && rewards.threshold > 0) ...[
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: (rewards.points / rewards.threshold)
                        .clamp(0.0, 1.0)
                        .toDouble(),
                    backgroundColor: Colors.white24,
                    color: PortalStyle.gold,
                  ),
                  const SizedBox(height: 6),
                  Text(tr('rewards_threshold',
                      params: {'n': '${rewards.threshold}'})),
                ],
              ],
              if (rewards != null &&
                  (rewards.invitationsEnabled || rewards.perShipment > 0)) ...[
                const Divider(color: Colors.white24, height: 20),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  children: [
                    if (rewards.active && rewards.perShipment > 0)
                      Text(tr('rewards_earning',
                          params: {'n': '${rewards.perShipment}'})),
                    if (rewards.invitationsEnabled) FilledButton.icon(
                      style: FilledButton.styleFrom(
                          backgroundColor: PortalStyle.gold,
                          foregroundColor: PortalStyle.ink),
                      icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
                      label: Text(inviting
                          ? tr('loading')
                          : bonus > 0
                              ? tr('referral_bonus', params: {'n': '$bonus'})
                              : tr('referral_invite')),
                      onPressed: inviting ? null : invite,
                    ),
                  ],
                ),
              ],
              if (inviteFailed)
                Semantics(liveRegion: true, child: Text(tr('request_failed'))),
            ]);
      },
    );
  }
}
