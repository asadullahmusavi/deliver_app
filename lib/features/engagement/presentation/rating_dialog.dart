import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import 'action_dialog.dart';

class RatingDialog extends StatefulWidget {
  const RatingDialog(this.loc, {this.initial = 0, super.key});
  final AppLocaleController loc;
  final int initial;
  @override
  State<RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<RatingDialog> {
  late int score = widget.initial;
  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    return ActionDialog(widget.loc,
        title: 'rate_experience_title',
        icon: Icons.star_rounded,
        action: 'send_rating',
        submit: score == 0 ? null : () => Navigator.pop(context, score),
        content: Column(children: [
          Text(tr('rate_experience_sub'), textAlign: TextAlign.center),
          const SizedBox(height: 14),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (int i = 1; i <= 5; i++)
              Flexible(
                  child: IconButton(
                      key: ValueKey('star-$i'),
                      tooltip: tr('star_score', params: {'n': '$i'}),
                      isSelected: i == score,
                      padding: const EdgeInsets.all(3),
                      onPressed: () => setState(() => score = i),
                      icon: Icon(Icons.star_rounded,
                          size: 40,
                          color: i <= score
                              ? PortalStyle.gold
                              : const Color(0xFFCBD4E2))))
          ]),
          const SizedBox(height: 12),
          Semantics(
              liveRegion: true,
              child: Text(
                  score == 0
                      ? tr('choose_rating')
                      : tr('star_score', params: {'n': '$score'}),
                  style: const TextStyle(fontWeight: FontWeight.w700)))
        ]));
  }
}
