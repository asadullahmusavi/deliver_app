import 'package:flutter/material.dart';

import '../../../core/config/env.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';

enum Announcement {
  start('notice_brand', 'try_route', 'route_subtitle', 'notice_start',
      Icons.local_shipping_outlined, 0xff101d47, 0xff324b86),
  charity('kindness', 'notice_kind', 'notice_donation', 'notice_more',
      Icons.favorite_rounded, 0xff0a1740, 0xff233d7f),
  merchant('notice_new', 'notice_cod', 'notice_merchant', 'sign_up',
      Icons.credit_card_rounded, 0xff142653, 0xff2463cc),
  ai('notice_new', 'nav_masar_ai', 'notice_ai', 'notice_try',
      Icons.auto_awesome, 0xff124ac4, 0xff4074d3),
  rewards('rewards_title', 'notice_rewards', 'notice_points', 'my_points',
      Icons.card_giftcard_rounded, 0xffff9816, 0xffffc25a),
  vip('notice_vip', 'notice_same_day', 'notice_muscat', 'try_btn',
      Icons.bolt_rounded, 0xff050e28, 0xff142751),
  partners('our_partners', 'notice_carriers', 'partners_subtitle', 'branches',
      Icons.storefront_outlined, 0xffffffff, 0xffe4eeff);

  const Announcement(this.label, this.title, this.detail, this.action,
      this.icon, this.startColor, this.endColor);
  final String label, title, detail, action;
  final IconData icon;
  final int startColor, endColor;
}

class ShipmentAnnouncements extends StatefulWidget {
  const ShipmentAnnouncements(this.loc, this.onOpen, {super.key});
  final AppLocaleController loc;
  final ValueChanged<Announcement> onOpen;

  @override
  State<ShipmentAnnouncements> createState() => _ShipmentAnnouncementsState();
}

class _ShipmentAnnouncementsState extends State<ShipmentAnnouncements>
    with SingleTickerProviderStateMixin {
  int index = 0;
  bool hovered = false, pressed = false, focused = false;
  bool enabled = false;
  late final clock =
      AnimationController(vsync: this, duration: const Duration(seconds: 7))
        ..addStatusListener((status) {
          if (status == AnimationStatus.completed) advance(1);
        });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final media = MediaQuery.of(context);
    enabled = TickerMode.of(context) &&
        !media.disableAnimations &&
        !media.accessibleNavigation &&
        (ModalRoute.isCurrentOf(context) ?? true);
    syncClock();
  }

  // Freeze the message while it is being read or tapped, including on desktop.
  void syncClock() {
    if (enabled && !hovered && !pressed && !focused) {
      if (!clock.isAnimating) clock.forward();
    } else {
      clock.stop();
    }
  }

  void advance(int step) {
    setState(() => index = (index + step) % Announcement.values.length);
    clock.reset();
    syncClock();
  }

  @override
  void dispose() {
    clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = Announcement.values[index];
    final dark = item != Announcement.partners && item != Announcement.rewards;
    final ink = dark ? Colors.white : PortalStyle.ink;
    final accent =
        item == Announcement.partners ? PortalStyle.blue : PortalStyle.gold;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final radius = BorderRadius.circular(20);
    return Focus(
        canRequestFocus: false,
        onFocusChange: (value) {
          focused = value;
          syncClock();
        },
        child: MouseRegion(
            onEnter: (_) {
              hovered = true;
              syncClock();
            },
            onExit: (_) {
              hovered = false;
              syncClock();
            },
            child: Listener(
                onPointerDown: (_) {
                  pressed = true;
                  syncClock();
                },
                onPointerUp: (_) {
                  pressed = false;
                  syncClock();
                },
                onPointerCancel: (_) {
                  pressed = false;
                  syncClock();
                },
                child: GestureDetector(
                    onHorizontalDragEnd: (event) {
                      final velocity = event.primaryVelocity ?? 0;
                      if (velocity != 0) {
                        advance((velocity < 0) != rtl ? 1 : -1);
                      }
                    },
                    child: DecoratedBox(
                        decoration: BoxDecoration(
                            borderRadius: radius,
                            boxShadow: PortalStyle.shadow),
                        child: Material(
                            clipBehavior: Clip.antiAlias,
                            borderRadius: radius,
                            child: Ink(
                                decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                        begin: AlignmentDirectional.centerStart,
                                        end: AlignmentDirectional.centerEnd,
                                        colors: [
                                      Color(item.startColor),
                                      Color(item.endColor)
                                    ])),
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _message(item, ink, accent, dark),
                                      AnimatedBuilder(
                                          animation: clock,
                                          builder: (_, child) =>
                                              LinearProgressIndicator(
                                                  value: clock.value,
                                                  minHeight: 3,
                                                  backgroundColor:
                                                      Colors.transparent,
                                                  color: dark
                                                      ? accent
                                                      : PortalStyle.ink)),
                                    ]))))))));
  }

  Widget _message(Announcement item, Color ink, Color accent, bool dark) {
    final tr = widget.loc.tr;
    return Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 10, 6),
        child: Row(children: [
          if (MediaQuery.sizeOf(context).width >= 360) ...[
            Container(
                width: 40,
                height: 42,
                decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: dark ? 0.13 : 0.45),
                    border: Border.all(color: Colors.white30),
                    borderRadius: BorderRadius.circular(13)),
                child: Icon(item.icon,
                    color: item == Announcement.charity ? accent : ink,
                    size: 22)),
            const SizedBox(width: 10),
          ],
          Expanded(
              child: InkWell(
                  onTap: () => widget.onOpen(item),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DecoratedBox(
                            decoration: BoxDecoration(
                                color: dark ? PortalStyle.gold : Colors.white60,
                                borderRadius: BorderRadius.circular(12)),
                            child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 1),
                                child: Text(
                                    AppEnv.demo || item == Announcement.ai
                                        ? tr(item.label)
                                        : "${tr(item.label)} · ${tr('demo_tag')}",
                                    style: const TextStyle(
                                        fontSize: 10.5,
                                        height: 1.35,
                                        color: PortalStyle.ink,
                                        fontWeight: FontWeight.w800)))),
                        const SizedBox(height: 3),
                        Text(tr(item.title),
                            style: TextStyle(
                                color: ink,
                                fontSize: 14,
                                height: 1.35,
                                fontWeight: FontWeight.w900)),
                        Text(tr(item.detail),
                            style: TextStyle(
                                color: ink, fontSize: 12, height: 1.4)),
                      ]))),
          const SizedBox(width: 6),
          _actions(item, ink),
        ]));
  }

  Widget _actions(Announcement item, Color ink) {
    final tr = widget.loc.tr;
    return Column(children: [
      FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: item == Announcement.partners
                  ? PortalStyle.ink
                  : Colors.white,
              foregroundColor: item == Announcement.partners
                  ? Colors.white
                  : PortalStyle.ink,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              minimumSize: const Size(68, 34),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12))),
          onPressed: () => widget.onOpen(item),
          child: Text(tr(item.action),
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w800))),
      Semantics(
          label: tr('notice_next'),
          value: '${index + 1} / ${Announcement.values.length}',
          button: true,
          child: InkWell(
              onTap: () => advance(1),
              child: SizedBox(
                  height: 24,
                  width: 76,
                  child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (final entry in Announcement.values)
                          Container(
                              width: index == entry.index ? 14 : 5,
                              height: 5,
                              margin: const EdgeInsets.symmetric(horizontal: 2),
                              decoration: BoxDecoration(
                                  color: index == entry.index
                                      ? ink
                                      : ink.withValues(alpha: .35),
                                  borderRadius: BorderRadius.circular(4)))
                      ])))),
    ]);
  }
}
