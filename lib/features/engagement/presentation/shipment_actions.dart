import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import 'merchant_signup.dart';
import 'rating_dialog.dart';

class ShipmentActions extends StatefulWidget {
  const ShipmentActions(this.loc, {super.key});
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
    final value = await showDialog<int>(
        context: context,
        builder: (_) => RatingDialog(widget.loc, initial: score));
    if (!mounted || value == null) return;
    setState(() => score = value);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(widget.loc.tr('rating_done'))));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final tr = widget.loc.tr;
    Widget banner(
            IconData icon, String title, String action, VoidCallback tap) =>
        Container(
            decoration: BoxDecoration(
                gradient: PortalStyle.navy,
                borderRadius: BorderRadius.circular(18)),
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Icon(icon, color: PortalStyle.gold),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w700))),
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
          final width = c.maxWidth >= 740 ? (c.maxWidth - 12) / 2 : c.maxWidth;
          return Wrap(spacing: 12, runSpacing: 12, children: [
            SizedBox(
                width: width,
                child: banner(
                    Icons.storefront_outlined,
                    tr('cod_banner_title'),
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
                    rate))
          ]);
        }));
  }
}
