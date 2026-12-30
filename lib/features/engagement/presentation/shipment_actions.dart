import 'package:flutter/material.dart';
import 'merchant_access.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/live_scope.dart';
import '../../../core/theme/portal_style.dart';
import '../../../shared/widgets/preview_badge.dart';
import '../data/engagement_repository.dart';
import 'merchant_signup.dart';
import 'rating_dialog.dart';

/// The shell owns this value. Both tabs share a confirmed score, and logging
/// out destroys it so another customer never sees the previous user's rating.
class RatingScope extends InheritedNotifier<ValueNotifier<int>> {
  const RatingScope(
      {required ValueNotifier<int> score, required super.child, super.key})
      : super(notifier: score);

  static ValueNotifier<int>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RatingScope>()?.notifier;
}

class ShipmentActions extends StatefulWidget {
  const ShipmentActions(this.loc, {this.ratingOnly = false, super.key});
  final bool ratingOnly;
  final AppLocaleController loc;

  @override
  State<ShipmentActions> createState() => _ShipmentActionsState();
}

class _ShipmentActionsState extends State<ShipmentActions> {
  int _standaloneScore = 0;
  bool _showing = false;

  Future<void> rate() async {
    if (_showing) return;
    final client = LiveScope.maybeOf(context);
    final shared = RatingScope.maybeOf(context);
    _showing = true;
    try {
      final value = await showDialog<int>(
          context: context,
          builder: (_) => RatingDialog(widget.loc,
              initial: shared?.value ?? _standaloneScore,
              repository:
                  client == null ? null : EngagementRepository(client)));
      if (!mounted || value == null) return;
      if (shared != null) {
        shared.value = value;
      } else {
        setState(() => _standaloneScore = value);
      }
    } finally {
      _showing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    final score = RatingScope.maybeOf(context)?.value ?? _standaloneScore;
    final preview = LiveScope.maybeOf(context) == null;
    final rated = score > 0;
    final action = tr(rated ? 'rate_again' : 'rate_now');
    if (widget.ratingOnly) {
      return Semantics(
        liveRegion: true,
        child: TextButton.icon(
          key: const ValueKey('planner-rating'),
          onPressed: rate,
          icon: Icon(rated ? Icons.star_rounded : Icons.star_outline_rounded,
              color: rated ? PortalStyle.gold : PortalStyle.ink, size: 20),
          style: TextButton.styleFrom(
              foregroundColor: PortalStyle.ink,
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: 8)),
          label: Text(
              rated ? tr('rating_value', params: {'n': '$score'}) : action,
              textAlign: TextAlign.center),
        ),
      );
    }
    final feedback = _ActionCard(
      key: const ValueKey('rating-card'),
      loc: widget.loc,
      preview: preview,
      icon: Icons.star_rounded,
      title: rated
          ? tr('star_score', params: {'n': '$score'})
          : tr('rate_experience_title'),
      action: action,
      detail: rated ? tr(preview ? 'rating_done' : 'rating_saved') : null,
      onTap: rate,
    );
    final access = MerchantScope.maybeOf(context)?.access;
    final merchant = access != null
        ? Card(
            child: Padding(
                padding: const EdgeInsets.all(12),
                child: MerchantAction(widget.loc, access)))
        : _ActionCard(
            loc: widget.loc,
            preview: preview,
            icon: Icons.storefront_outlined,
            title: tr(preview ? 'cod_banner_title' : 'merchant_title'),
            action: tr('sign_up'),
            onTap: () => showMerchantSignup(context, widget.loc),
          );
    return LayoutBuilder(builder: (context, c) {
      final wide =
          c.maxWidth >= MediaQuery.textScalerOf(context).scale(14) * 45;
      if (wide) {
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: feedback),
          const SizedBox(width: 12),
          Expanded(child: merchant),
        ]);
      }
      return Column(children: [feedback, const SizedBox(height: 8), merchant]);
    });
  }
}

/// A single focusable target includes both the label and the action.
class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.loc,
    required this.icon,
    required this.title,
    required this.action,
    required this.preview,
    required this.onTap,
    this.detail,
    super.key,
  });

  final AppLocaleController loc;
  final IconData icon;
  final String title, action;
  final String? detail;
  final bool preview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final label =
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (preview) ...[
        PreviewBadge(loc, compact: true),
        const SizedBox(height: 4),
      ],
      Text(title,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w800)),
    ]);
    final status = detail == null
        ? null
        : Text(detail!,
            style: const TextStyle(color: Colors.white, fontSize: 12));
    final cta = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Text(action,
          style: const TextStyle(
              color: PortalStyle.ink, fontWeight: FontWeight.w700)),
    );
    return Semantics(
      button: true,
      liveRegion: detail != null,
      child: Material(
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: const BoxDecoration(gradient: PortalStyle.navy),
          child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: LayoutBuilder(builder: (context, box) {
                  final stacked = box.maxWidth <
                      MediaQuery.textScalerOf(context).scale(14) * 17;
                  return Row(children: [
                    Icon(icon, color: PortalStyle.gold),
                    const SizedBox(width: 10),
                    Expanded(
                        child: stacked
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                    label,
                                    const SizedBox(height: 8),
                                    cta,
                                    if (status != null) ...[
                                      const SizedBox(height: 6),
                                      status
                                    ],
                                  ])
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [label, if (status != null) status])),
                    if (!stacked) ...[const SizedBox(width: 8), cta],
                  ]);
                }),
              )),
        ),
      ),
    );
  }
}
