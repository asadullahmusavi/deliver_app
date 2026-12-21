import 'package:flutter/material.dart';
import '../../core/localization/app_locale_controller.dart';
import '../../core/theme/app_colors.dart';

class MasarOrb extends StatelessWidget {
  const MasarOrb({this.size = 50, super.key});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: const SweepGradient(
        colors: [Color(0xFFFFA32B), Color(0xFF418AFF), Color(0xFFABC8F9), Color(0xFFFFA32B)],
      ),
      border: Border.all(color: Colors.white, width: 3),
      boxShadow: const [BoxShadow(color: Color(0x634682FF), blurRadius: 22)],
    ),
    child: Icon(Icons.auto_awesome, size: size * .36, color: Colors.white),
  );
}

class RewardsCard extends StatelessWidget {
  const RewardsCard(this.loc, {super.key});
  final AppLocaleController loc;

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFFFA023);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(21),
        gradient: const LinearGradient(colors: [Color(0xFF071437), Color(0xFF182E70)]),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white, fontSize: 13),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.card_giftcard, color: orange, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(loc.tr('rewards_title'),
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15))),
            const Text('70 ', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: orange)),
            Text(loc.tr('points_suffix')),
          ]),
          const SizedBox(height: 8),
          Text(loc.tr('rewards_next_free', params: const {'count': '3'})),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(children: [
              for (int i = 0; i < 10; i++)
                Expanded(child: Center(child: Container(
                  constraints: const BoxConstraints(maxWidth: 40, maxHeight: 40),
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < 7 ? orange : Colors.transparent,
                    border: Border.all(color: i < 7 ? orange : Colors.white30),
                  ),
                  child: AspectRatio(aspectRatio: 1, child: FittedBox(
                    child: Icon(i == 9 ? Icons.card_giftcard : Icons.check,
                        color: i < 7 ? AppColors.navy : i == 9 ? orange : Colors.transparent),
                  )),
                ))),
            ]),
          ),
          Wrap(spacing: 12, runSpacing: 6, children: [
            Text(loc.tr('each_shipment_bonus')),
            Text(loc.tr('invite_friend_bonus'), style: const TextStyle(color: orange)),
          ]),
        ]),
      ),
    );
  }
}
