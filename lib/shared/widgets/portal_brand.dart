import 'package:flutter/material.dart';

import '../../core/localization/app_locale_controller.dart';
import '../../core/network/live_scope.dart';
import '../../features/engagement/presentation/rewards_dialog.dart';
import '../../features/engagement/presentation/account_rewards.dart';
import '../../features/engagement/presentation/rewards_summary.dart';

class PortalWordmark extends StatelessWidget {
  const PortalWordmark(this.loc, {super.key});
  final AppLocaleController loc;

  @override
  Widget build(BuildContext context) => Image.asset(
        'assets/brand/masar_app_icon.png',
        width: 50,
        height: 50,
        fit: BoxFit.contain,
        semanticLabel: loc.tr('sub_brand'),
      );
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
  const RewardsCard(this.loc,
      {this.previewOnly = false, this.onDonation, super.key});
  final ValueChanged<String?>? onDonation;
  final bool previewOnly;
  final AppLocaleController loc;

  @override
  Widget build(BuildContext context) {
    final client = previewOnly ? null : LiveScope.maybeOf(context);
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: client == null
            ? RewardsSummary(loc, sampleBalance,
                preview: true,
                open: (_) => showRewards(context, loc, sampleBalance))
            : AccountRewards(loc, client,
                onDonation: onDonation, key: ObjectKey(client)));
  }
}
