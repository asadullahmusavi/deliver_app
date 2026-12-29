import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../../../shared/widgets/preview_badge.dart';
import '../data/engagement_repository.dart';

const sampleBalance = RewardsBalance(
  points: 70,
  freeShipments: 0,
  perShipment: 10,
  threshold: 100,
  referralBonus: 30,
);

class RewardsSummary extends StatelessWidget {
  const RewardsSummary(
    this.loc,
    this.balance, {
    required this.preview,
    this.open,
    this.refresh,
    this.loading = false,
    this.insideDialog = false,
    super.key,
  });
  final AppLocaleController loc;
  final RewardsBalance? balance;
  final bool preview, loading, insideDialog;
  final ValueChanged<bool>? open;
  final VoidCallback? refresh;
  // Structural placeholder only. Never display an unconfirmed balance.
  static const _unloaded = RewardsBalance(
      points: 0,
      freeShipments: 0,
      perShipment: 0,
      threshold: 0,
      referralBonus: 0,
      active: false,
      invitationsEnabled: false);
  static const gold = Color(0xffff9b1d);

  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    final unavailable = balance == null;
    final b = balance ?? _unloaded;
    final remaining = math.max(0, b.threshold - b.points);
    final earning = b.active && b.perShipment > 0;
    final steps = earning ? (b.threshold / b.perShipment).ceil() : 0;
    final complete = earning ? b.points ~/ b.perShipment : 0;
    final needed = earning ? (remaining / b.perShipment).ceil() : 0;
    final shipmentCount = needed == 1
        ? tr('reward_one')
        : tr('reward_count', params: {'n': '$needed'});
    final progress = tr('reward_progress').split('{shipments}');
    final canInvite = b.active && b.invitationsEnabled;
    final showProgress = earning && needed > 0;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff0b153e), Color(0xff182b69)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: PortalStyle.shadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: DefaultTextStyle(
            style: Theme.of(
              context,
            ).textTheme.bodySmall!.copyWith(color: Colors.white, fontSize: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.card_giftcard, color: gold, size: 18),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        tr('rewards_title'),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (preview && !insideDialog)
                      PreviewBadge(loc, compact: true),
                    const SizedBox(width: 6),
                    if (!unavailable)
                      _RewardPoints(balance: b, suffix: tr('points_suffix')),
                    if (refresh != null)
                      IconButton(
                        onPressed: loading ? null : refresh,
                        tooltip: tr(unavailable ? 'retry' : 'refresh'),
                        constraints: const BoxConstraints.tightFor(
                            width: 34, height: 34),
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.refresh,
                            color: Colors.white, size: 17),
                      ),
                  ],
                ),
                const SizedBox(height: 5),
                if (loading)
                  const LinearProgressIndicator(color: gold)
                else if (unavailable)
                  Text(tr('request_failed'))
                else if (!b.active)
                  Text(tr('rewards_history_only'))
                else if (showProgress)
                  Text.rich(TextSpan(children: [
                    TextSpan(text: progress.first),
                    TextSpan(
                        text: shipmentCount,
                        style: const TextStyle(
                            color: gold, fontWeight: FontWeight.bold)),
                    TextSpan(text: progress.last),
                  ]))
                else if (!earning)
                  Text(tr('reward_no_rate')),
                if (!unavailable &&
                    (b.freeShipments > 0 || (earning && !showProgress)))
                  Text(tr('rewards_available',
                      params: {'n': '${b.freeShipments}'})),
                if (!unavailable && b.active && b.threshold > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: steps > 0 && steps <= 12
                        ? Row(
                            children: [
                              for (var i = 0; i < steps; i++)
                                _RewardStep(
                                  earned: i < complete,
                                  gift: i == steps - 1,
                                ),
                            ],
                          )
                        : LinearProgressIndicator(
                            value: (b.points / b.threshold).clamp(0.0, 1.0),
                            color: gold,
                            backgroundColor: Colors.white24,
                          ),
                  ),
                if (unavailable || !b.active || b.threshold == 0)
                  const SizedBox(height: 12),
                Row(children: [
                  action(
                      false,
                      Icons.inventory_2_outlined,
                      earning
                          ? tr('reward_ship', params: {'n': '${b.perShipment}'})
                          : tr('reward_each')),
                  const SizedBox(width: 6),
                  action(
                      true,
                      Icons.person_add_alt_1_outlined,
                      canInvite && b.referralBonus > 0
                          ? tr('referral_bonus',
                              params: {'n': '${b.referralBonus}'})
                          : tr('referral_invite')),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget action(bool invite, IconData icon, String text) => Expanded(
        child: Material(
          color: invite ? gold : Colors.white.withValues(alpha: .04),
          borderRadius: BorderRadius.circular(11),
          child: InkWell(
            borderRadius: BorderRadius.circular(11),
            onTap: open == null ? null : () => open!(invite),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              child: FittedBox(
                alignment: AlignmentDirectional.centerStart,
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      size: 15,
                      color: invite ? PortalStyle.ink : Colors.lightBlueAccent,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      text,
                      style: TextStyle(
                        color: invite ? PortalStyle.ink : Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _RewardPoints extends StatelessWidget {
  const _RewardPoints({required this.balance, required this.suffix});
  final RewardsBalance balance;
  final String suffix;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 108),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text.rich(TextSpan(children: [
            TextSpan(
                text: '${balance.points}',
                style: const TextStyle(
                    color: RewardsSummary.gold,
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                    height: 1.2)),
            TextSpan(text: ' $suffix'),
          ])),
        ),
      );
}

class _RewardStep extends StatelessWidget {
  const _RewardStep({required this.earned, required this.gift});
  final bool earned;
  final bool gift;

  @override
  Widget build(BuildContext context) {
    const gold = RewardsSummary.gold;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 42),
            child: AspectRatio(
              aspectRatio: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: earned ? gold : Colors.transparent,
                  border:
                      Border.all(color: earned || gift ? gold : Colors.white12),
                ),
                child: earned || gift
                    ? Padding(
                        padding: const EdgeInsets.all(6),
                        child: FittedBox(
                            child: Icon(
                          gift ? Icons.card_giftcard : Icons.check_rounded,
                          color: earned ? PortalStyle.ink : gold,
                        )),
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
