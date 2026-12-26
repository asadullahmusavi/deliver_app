import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/live_scope.dart';
import '../../../core/theme/portal_style.dart';
import '../../../shared/widgets/preview_badge.dart';
import '../data/engagement_repository.dart';
import 'merchant_signup.dart';
import 'rating_dialog.dart';

class ShipmentActions extends StatefulWidget {
  const ShipmentActions(this.loc, {this.ratingOnly = false, super.key});
  final bool ratingOnly;
  final AppLocaleController loc;
  @override
  State<ShipmentActions> createState() => _ShipmentActionsState();
}

class _ShipmentActionsState extends State<ShipmentActions>
    with AutomaticKeepAliveClientMixin {
  int score = 0;
  @override
  bool get wantKeepAlive => true;
  Future<void> rate() async {
    final client = LiveScope.maybeOf(context);
    final value = await showDialog<int>(
        context: context,
        builder: (_) => RatingDialog(widget.loc,
            initial: score,
            repository: client == null ? null : EngagementRepository(client)));
    if (!mounted || value == null) return;
    setState(() => score = value);
    final message = client == null ? 'rating_done' : 'rating_saved';
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(widget.loc.tr(message))));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final tr = widget.loc.tr;
    final preview = LiveScope.maybeOf(context) == null;
    Widget banner(IconData icon, String title, String action, VoidCallback tap,
            {String? detail}) =>
        Container(
            decoration: BoxDecoration(
                gradient: PortalStyle.navy,
                borderRadius: BorderRadius.circular(18)),
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Icon(icon, color: PortalStyle.gold),
              const SizedBox(width: 10),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    if (preview) ...[
                      PreviewBadge(widget.loc, compact: true),
                      const SizedBox(height: 4),
                    ],
                    Text(title,
                        style: const TextStyle(
                            color: Colors.white, fontWeight: FontWeight.w800)),
                    if (detail != null)
                      Text(detail,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12)),
                  ])),
              const SizedBox(width: 8),
              FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: PortalStyle.ink,
                      padding: const EdgeInsets.symmetric(horizontal: 12)),
                  onPressed: tap,
                  child: Text(action))
            ]));
    return Padding(
        padding: const EdgeInsets.only(top: 14),
        child: LayoutBuilder(builder: (context, c) {
          final width = !widget.ratingOnly && c.maxWidth >= 740
              ? (c.maxWidth - 12) / 2
              : c.maxWidth;
          return Wrap(spacing: 12, runSpacing: 12, children: [
            if (!widget.ratingOnly)
              SizedBox(
                  width: width,
                  child: banner(
                      Icons.storefront_outlined,
                      tr(preview ? 'cod_banner_title' : 'merchant_title'),
                      tr('sign_up'),
                      () => showMerchantSignup(context, widget.loc))),
            SizedBox(
                width: width,
                child: banner(
                    Icons.star_rounded,
                    score == 0
                        ? tr('rate_experience_title')
                        : tr('star_score', params: {'n': '$score'}),
                    tr('rate_now'),
                    rate,
                    detail:
                        widget.ratingOnly ? tr('rate_experience_sub') : null))
          ]);
        }));
  }
}
