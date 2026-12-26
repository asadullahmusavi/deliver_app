import 'package:flutter/material.dart';

import '../../core/localization/app_locale_controller.dart';
import '../../core/network/live_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/portal_style.dart';
import '../../features/engagement/presentation/account_rewards.dart';
import 'preview_badge.dart';

class PortalWordmark extends StatelessWidget {
  const PortalWordmark(this.loc, {super.key});
  final AppLocaleController loc;

  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.layers_rounded, color: PortalStyle.blue, size: 25),
        const SizedBox(width: 7),
        Text(loc.tr('app_name'),
            style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18,
                color: PortalStyle.ink)),
        Container(
            width: 1,
            height: 18,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            color: PortalStyle.line),
        Text(loc.tr('sub_brand'),
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: PortalStyle.ink)),
      ]);
}

class MasarOrb extends StatelessWidget {
  const MasarOrb({this.size = 50, super.key});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(
            center: Alignment(.52, -.76),
            radius: 1.12,
            stops: [0, .25, .54, .86, 1],
            colors: [
              Color(0xFFFFDB85),
              Color(0xFFFFA42B),
              Color(0xFFB0C8FF),
              Color(0xFF317BFA),
              Color(0xFF1348D9)
            ],
          ),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [
            BoxShadow(color: Color(0x634682FF), blurRadius: 24, spreadRadius: 2)
          ],
        ),
        child: Icon(Icons.auto_awesome, size: size * .36, color: Colors.white),
      );
}

class RewardsCard extends StatelessWidget {
  const RewardsCard(this.loc, {this.previewOnly = false, super.key});
  final bool previewOnly;
  final AppLocaleController loc;

  @override
  Widget build(BuildContext context) {
    final client = previewOnly ? null : LiveScope.maybeOf(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(21),
        gradient: const LinearGradient(
            colors: [Color(0xFF071437), Color(0xFF182E70)]),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white, fontSize: 13),
        child: client == null
            ? sampleRewards()
            : AccountRewards(loc, client, key: ObjectKey(client)),
      ),
    );
  }

  Widget sampleRewards() {
    const orange = Color(0xFFFFA023);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Icon(Icons.card_giftcard, color: orange, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(loc.tr('rewards_title'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 15)),
              PreviewBadge(loc),
            ],
          ),
        ),
        const SizedBox(width: 6),
        const Text('70 ',
            style: TextStyle(
                fontSize: 24, fontWeight: FontWeight.w900, color: orange)),
        Text(loc.tr('points_suffix')),
      ]),
      const SizedBox(height: 8),
      Text(loc.tr('rewards_next_free', params: const {'count': '3'})),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(children: [
          for (int i = 0; i < 10; i++)
            Expanded(
                child: Center(
                    child: Container(
              constraints: const BoxConstraints(maxWidth: 32, maxHeight: 32),
              margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < 7 ? orange : Colors.transparent,
                border: Border.all(color: i < 7 ? orange : Colors.white30),
              ),
              child: AspectRatio(
                  aspectRatio: 1,
                  child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: FittedBox(
                        child: Icon(i == 9 ? Icons.card_giftcard : Icons.check,
                            color: i < 7
                                ? AppColors.navy
                                : i == 9
                                    ? orange
                                    : Colors.transparent),
                      ))),
            ))),
        ]),
      ),
      const Divider(color: Colors.white12, height: 14),
      Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 18,
          runSpacing: 6,
          children: [
            Text(loc.tr('each_shipment_bonus')),
            Text(loc.tr('invite_friend_bonus'),
                style: const TextStyle(color: orange)),
          ]),
    ]);
  }
}
