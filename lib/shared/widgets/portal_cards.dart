import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/localization/app_locale_controller.dart';
import '../../core/theme/app_palette.dart';
import 'masar_widgets.dart';

class RewardsCard extends StatelessWidget {
  const RewardsCard({
    required this.locale,
    required this.points,
    required this.stamps,
    required this.freeCredits,
    required this.invited,
    required this.onAwardInvite,
    required this.onNotify,
    this.compact = false,
    super.key,
  });

  final AppLocaleController locale;
  final int points;
  final int stamps;
  final int freeCredits;
  final bool invited;
  final VoidCallback onAwardInvite;
  final void Function(String message) onNotify;
  final bool compact;

  void _openInviteSheet(BuildContext context) {
    const String code = 'TRNDS-RUH-4710';
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext c) => Directionality(
        textDirection: locale.textDirection,
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(c).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppPalette.line,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 16),
                const Icon(Icons.person_add_alt_1, color: AppPalette.orange, size: 30),
                const SizedBox(height: 8),
                Text(
                  locale.tr('invite_title'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppPalette.navy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  locale.tr('invite_subtitle'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: AppPalette.sub),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppPalette.orangeSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppPalette.orange.withValues(alpha: 0.40)),
                  ),
                  child: const Text(
                    code,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppPalette.orangeDeep,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(const ClipboardData(text: code));
                      final bool firstTime = !invited;
                      if (firstTime) onAwardInvite();
                      if (c.mounted) Navigator.pop(c);
                      final String bonus = firstTime
                          ? ' · +30 ${locale.tr('points_suffix')}'
                          : '';
                      onNotify('${locale.tr('code_copied')}$bonus');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppPalette.orange,
                    foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.copy, size: 16),
                    label: Text(
                      locale.tr('copy_code'),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int clampedStamps = stamps.clamp(0, 10);
    final int remaining = 10 - clampedStamps;

    return Container(
      padding: EdgeInsets.all(compact ? 13 : 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppPalette.navy2, AppPalette.navy3],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppPalette.navy.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            right: -30,
            top: -30,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppPalette.orange.withValues(alpha: 0.08),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  const Icon(Icons.card_giftcard, color: AppPalette.orange, size: 17),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      locale.tr('rewards_title'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TweenAnimationBuilder<int>(
                    tween: IntTween(begin: 0, end: points),
                    duration: const Duration(milliseconds: 650),
                    curve: Curves.easeOutCubic,
                    builder: (BuildContext c, int v, Widget? _) => Text(
                      '$v',
                      style: const TextStyle(
                        color: AppPalette.orange,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    locale.tr('points_suffix'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.70),
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                freeCredits > 0
                    ? locale.tr('free_ready', params: <String, String>{'count': '$freeCredits'})
                    : locale.tr('rewards_next_free', params: <String, String>{'count': '$remaining'}),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.88),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (BuildContext c, BoxConstraints cons) {
                  final double s = min(compact ? 30.0 : 62.0, (cons.maxWidth - 9 * 8) / 10);
                  return Row(
                    children: List.generate(10, (int i) {
                      final bool filled = i < clampedStamps;
                      final bool isGift = i == 9;
                      Widget cell;
                      if (isGift) {
                        cell = Container(
                          width: s,
                          height: s,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppPalette.orange, width: 1.6),
                          ),
                          child: Icon(Icons.card_giftcard, color: AppPalette.orange, size: s * 0.52),
                        );
                      } else if (filled) {
                        cell = Container(
                          width: s,
                          height: s,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppPalette.orange,
                          ),
                          child: Icon(Icons.check, color: AppPalette.navy, size: s * 0.58),
                        );
                      } else {
                        cell = DashedCircle(size: s, color: Colors.white.withValues(alpha: 0.35));
                      }
                      return Padding(
                        padding: EdgeInsets.only(right: i == 9 ? 0 : 8),
                        child: cell,
                      );
                    }),
                  );
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.inventory_2_outlined,
                          size: 13,
                          color: Colors.white.withValues(alpha: 0.80),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${locale.tr('each_shipment')} +10',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 34,
                      child: ElevatedButton.icon(
                        onPressed: () => _openInviteSheet(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppPalette.orange,
                          foregroundColor: AppPalette.navy,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        icon: Icon(
                          invited ? Icons.check : Icons.person_add_alt_1,
                          size: 14,
                        ),
                        label: FittedBox(
                          child: Text(
                            invited
                                ? locale.tr('invite_sent')
                                : '${locale.tr('invite_friend')} +30',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class TrackCard extends StatefulWidget {
  const TrackCard({
    required this.locale,
    required this.onLookup,
    super.key,
  });

  final AppLocaleController locale;
  final void Function(String trackingNumber, void Function(String? error) setError) onLookup;

  @override
  State<TrackCard> createState() => _TrackCardState();
}

class _TrackCardState extends State<TrackCard> {
  final TextEditingController _ctrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit([String? preset]) {
    if (preset != null) _ctrl.text = preset;
    final String raw = _ctrl.text.trim();
    if (raw.isEmpty) {
      setState(() => _error = null);
      return;
    }
    widget.onLookup(raw, (String? err) {
      if (!mounted) return;
      setState(() => _error = err);
      if (err != null) {
        HapticFeedback.lightImpact();
      } else {
        HapticFeedback.selectionClick();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocaleController loc = widget.locale;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppPalette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppPalette.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.inventory_2_outlined, size: 16, color: AppPalette.orange),
              const SizedBox(width: 6),
              Text(
                loc.tr('track_shipment'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppPalette.navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppPalette.field,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppPalette.line),
                  ),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: TextField(
                      controller: _ctrl,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _submit(),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppPalette.ink,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        hintText: loc.tr('track_placeholder'),
                        hintStyle: const TextStyle(fontSize: 12.5, color: AppPalette.faint),
                        prefixIcon: const Icon(Icons.search, size: 18, color: AppPalette.blue),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 13),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 44,
                child: ElevatedButton(
                  onPressed: () => _submit(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppPalette.orange,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                  ),
                  child: Text(
                    loc.tr('track_btn'),
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Text(
                '${loc.tr('track_example')} ',
                style: const TextStyle(fontSize: 11, color: AppPalette.sub),
              ),
              GestureDetector(
                onTap: () => _submit('MSR-2612-4710'),
                child: const Text(
                  'MSR-2612-4710',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppPalette.blue,
                    fontWeight: FontWeight.w700,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
          if (_error != null) ...<Widget>[
            const SizedBox(height: 6),
            Row(
              children: <Widget>[
                const Icon(Icons.error_outline, size: 13, color: AppPalette.red),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppPalette.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}