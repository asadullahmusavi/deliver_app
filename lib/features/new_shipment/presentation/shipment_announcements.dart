import 'package:flutter/material.dart';

import '../../../core/config/env.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/live_scope.dart';
import '../../../core/theme/portal_style.dart';
import '../data/announcements_repository.dart';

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

/// Keep a separate, locale-specific request. A failed live feed must not
/// substitute demo promotions or offer actions the account cannot use.
class PlannerAnnouncements extends StatelessWidget {
  const PlannerAnnouncements(this.loc, this.onOpen, {super.key});
  final AppLocaleController loc;
  final ValueChanged<Announcement> onOpen;

  @override
  Widget build(BuildContext context) {
    final client = LiveScope.maybeOf(context);
    if (client == null) return ShipmentAnnouncements(loc, onOpen);
    return _LiveFeed(client, loc, onOpen, key: ValueKey(loc.locale));
  }
}

class _LiveFeed extends StatefulWidget {
  const _LiveFeed(this.client, this.loc, this.onOpen, {super.key});
  final ApiClient client;
  final AppLocaleController loc;
  final ValueChanged<Announcement> onOpen;

  @override
  State<_LiveFeed> createState() => _LiveFeedState();
}

class _LiveFeedState extends State<_LiveFeed> {
  Future<List<PortalNotice>> fetch() => AnnouncementsRepository(widget.client)
      .fetch(widget.loc.locale.languageCode);
  late Future<List<PortalNotice>> request = fetch();

  @override
  Widget build(BuildContext context) => FutureBuilder<List<PortalNotice>>(
        future: request,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LinearProgressIndicator();
          }
          if (snapshot.hasError) {
            return Material(
              borderRadius: BorderRadius.circular(16),
              child: TextButton.icon(
                onPressed: () {
                  final next = fetch();
                  setState(() {
                    request = next;
                  });
                },
                icon: const Icon(Icons.refresh),
                label: Text(widget.loc.tr('retry_announcements')),
              ),
            );
          }
          final actions = Announcement.values.asNameMap();
          final notices = snapshot.requireData
              .where((notice) => actions.containsKey(notice.action))
              .toList();
          if (notices.isEmpty) return const SizedBox.shrink();
          return ShipmentAnnouncements(widget.loc, widget.onOpen,
              notices: notices);
        },
      );
}

class ShipmentAnnouncements extends StatefulWidget {
  const ShipmentAnnouncements(this.loc, this.onOpen, {this.notices, super.key});
  final List<PortalNotice>? notices;
  final AppLocaleController loc;
  final ValueChanged<Announcement> onOpen;

  @override
  State<ShipmentAnnouncements> createState() => _ShipmentAnnouncementsState();
}

class _ShipmentAnnouncementsState extends State<ShipmentAnnouncements>
    with SingleTickerProviderStateMixin {
  int index = 0;
  int get count => widget.notices?.length ?? Announcement.values.length;
  PortalNotice? get notice => widget.notices?[index];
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
    if (count > 1 && enabled && !hovered && !pressed && !focused) {
      if (!clock.isAnimating) clock.forward();
    } else {
      clock.stop();
    }
  }

  void advance(int step) {
    if (count < 2) return;
    setState(() => index = (index + step) % count);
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
    final current = notice;
    final item = current == null
        ? Announcement.values[index]
        : Announcement.values.byName(current.action);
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
                                      if (count > 1)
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
                                    notice?.label ??
                                        (AppEnv.demo || item == Announcement.ai
                                            ? tr(item.label)
                                            : "${tr(item.label)} · ${tr('demo_tag')}"),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 10.5,
                                        height: 1.35,
                                        color: PortalStyle.ink,
                                        fontWeight: FontWeight.w800)))),
                        const SizedBox(height: 3),
                        Text(notice?.title ?? tr(item.title),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: ink,
                                fontSize: 14,
                                height: 1.35,
                                fontWeight: FontWeight.w900)),
                        Text(notice?.detail ?? tr(item.detail),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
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
      if (count > 1)
        Semantics(
            label: tr('notice_next'),
            value: '${index + 1} / $count',
            button: true,
            child: InkWell(
                onTap: () => advance(1),
                child: SizedBox(
                    height: 24,
                    width: 76,
                    child: count > 7
                        ? Center(
                            child: Text('${index + 1} / $count',
                                style: TextStyle(color: ink, fontSize: 11)))
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                                for (int position = 0;
                                    position < count;
                                    position++)
                                  Container(
                                      width: index == position ? 14 : 5,
                                      height: 5,
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 2),
                                      decoration: BoxDecoration(
                                          color: index == position
                                              ? ink
                                              : ink.withValues(alpha: .35),
                                          borderRadius:
                                              BorderRadius.circular(4)))
                              ])))),
    ]);
  }
}
