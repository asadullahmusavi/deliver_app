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
    super.key,
  });
  final AppLocaleController loc;
  final RewardsBalance balance;
  final bool preview;
  final ValueChanged<bool>? open;
  final VoidCallback? refresh;
  static const gold = Color(0xffff9b1d);

  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    final b = balance;
    final remaining = math.max(0, b.threshold - b.points);
    final earning = b.active && b.perShipment > 0;
    final steps = earning ? (b.threshold / b.perShipment).ceil() : 0;
    final complete = earning ? b.points ~/ b.perShipment : 0;
    final subtitle = !b.active
        ? tr('rewards_history_only')
        : earning && remaining > 0
        ? tr(
            'rewards_next_free',
            params: {'count': '${(remaining / b.perShipment).ceil()}'},
          )
        : tr('rewards_available', params: {'n': '${b.freeShipments}'});
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: PortalStyle.navy,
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
                    if (preview && open != null)
                      PreviewBadge(loc, compact: true),
                    const SizedBox(width: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 100),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: preview
                            ? Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '${b.points} ',
                                      style: const TextStyle(
                                        fontSize: 25,
                                        fontWeight: FontWeight.w900,
                                        color: gold,
                                      ),
                                    ),
                                    TextSpan(text: tr('points_suffix')),
                                  ],
                                ),
                              )
                            : Text(
                                '${b.points} ${tr("points_suffix")}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: gold,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                    if (refresh != null)
                      IconButton(
                        onPressed: refresh,
                        tooltip: tr('refresh'),
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(
                          Icons.refresh,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(subtitle),
                if (b.freeShipments > 0 && remaining > 0 && earning)
                  Text(
                    tr(
                      'rewards_available',
                      params: {'n': '${b.freeShipments}'},
                    ),
                  ),
                if (b.active && b.threshold > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: steps > 0 && steps <= 12
                        ? Row(
                            children: [
                              for (var i = 0; i < steps; i++)
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                    ),
                                    child: Center(
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: 42,
                                        ),
                                        child: AspectRatio(
                                          aspectRatio: 1,
                                          child: DecoratedBox(
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: i < complete
                                                  ? gold
                                                  : Colors.transparent,
                                              border: Border.all(
                                                color: i < complete
                                                    ? gold
                                                    : Colors.white24,
                                              ),
                                            ),
                                            child: Padding(
                                              padding: const EdgeInsets.all(5),
                                              child: FittedBox(
                                                child: Icon(
                                                  i == steps - 1
                                                      ? Icons.card_giftcard
                                                      : Icons.check_rounded,
                                                  color: i < complete
                                                      ? PortalStyle.ink
                                                      : i == steps - 1
                                                      ? gold
                                                      : Colors.transparent,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          )
                        : LinearProgressIndicator(
                            value: (b.points / b.threshold).clamp(0.0, 1.0),
                            color: gold,
                            backgroundColor: Colors.white24,
                          ),
                  ),
                if (earning || b.invitationsEnabled)
                  Row(
                    children: [
                      if (earning)
                        action(
                          false,
                          Icons.inventory_2_outlined,
                          preview
                              ? tr('each_shipment_bonus')
                              : tr(
                                  'reward_ship',
                                  params: {'n': '${b.perShipment}'},
                                ),
                        ),
                      if (earning && b.invitationsEnabled)
                        const SizedBox(width: 6),
                      if (b.invitationsEnabled)
                        action(
                          true,
                          Icons.person_add_alt_1_outlined,
                          preview
                              ? tr('invite_friend_bonus')
                              : b.referralBonus > 0
                              ? tr(
                                  'referral_bonus',
                                  params: {'n': '${b.referralBonus}'},
                                )
                              : tr('referral_invite'),
                        ),
                    ],
                  ),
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
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          child: FittedBox(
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
