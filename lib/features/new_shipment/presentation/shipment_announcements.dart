import 'package:flutter/material.dart';
import '../../engagement/presentation/merchant_signup.dart';
import '../../engagement/presentation/merchant_access.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/live_scope.dart';
import '../../../core/theme/portal_style.dart';
import '../data/announcements_repository.dart';

enum Announcement {
  start('notice_brand', 'home_platform', 'home_platform_detail', 'notice_start',
      Icons.local_shipping_outlined, 0xff091540, 0xff16296b),
  charity('kindness', 'notice_kind', 'notice_donation', 'notice_more',
      Icons.favorite_rounded, 0xff091540, 0xff1b2f78),
  merchant('notice_new', 'notice_cod', 'notice_merchant', 'sign_up',
      Icons.credit_card_rounded, 0xff16296b, 0xff326fe0),
  ai('home_ai_badge', 'home_ai_title', 'notice_ai', 'home_open_ai',
      Icons.auto_awesome, 0xff2f74f5, 0xffa58dad),
  rewards('rewards_title', 'notice_rewards', 'notice_points', 'my_points',
      Icons.card_giftcard_rounded, 0xffe07b00, 0xffffb347),
  vip('notice_vip', 'notice_same_day', 'notice_muscat', 'home_vip_action',
      Icons.bolt_rounded, 0xff050b24, 0xff0f1e52),
  partners('our_partners', 'notice_carriers', 'partners_subtitle', 'branches',
      Icons.storefront_outlined, 0xffffffff, 0xffeef4ff);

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
      AnimationController(vsync: this, duration: const Duration(seconds: 5))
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
    final dark = item != Announcement.partners;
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
                            child: Stack(children: [
                              Positioned.fill(
                                  child: DecoratedBox(
                                      decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: [
                                    Color(item.startColor),
                                    if (item == Announcement.ai)
                                      const Color(0xff3a86ff),
                                    if (item == Announcement.rewards)
                                      const Color(0xfff7931e),
                                    Color(item.endColor)
                                  ])))),
                              if (dark)
                                const Positioned.fill(
                                    child: DecoratedBox(
                                        decoration: BoxDecoration(
                                            gradient: RadialGradient(
                                                center: Alignment(.8, -1.2),
                                                radius: 1.45,
                                                colors: [
                                      Colors.white24,
                                      Colors.transparent
                                    ])))),
                              if ([
                                Announcement.start,
                                Announcement.charity,
                                Announcement.merchant,
                                Announcement.vip
                              ].contains(item))
                                Positioned.fill(
                                    child: DecoratedBox(
                                        decoration: BoxDecoration(
                                            gradient: RadialGradient(
                                                center: item == Announcement.vip
                                                    ? const Alignment(1, 1.4)
                                                    : const Alignment(-1, 1.4),
                                                radius: 1.85,
                                                colors: const [
                                      Color(0x88f7931e),
                                      Colors.transparent
                                    ])))),
                              if (item == Announcement.start)
                                Positioned(
                                    left: MediaQuery.sizeOf(context)
                                            .width
                                            .clamp(0, 560) *
                                        .3,
                                    bottom: -16,
                                    child: const CustomPaint(
                                        size: Size(150, 40),
                                        painter: _TreendsSmile())),
                              if (!enabled)
                                _message(item, ink, accent, dark)
                              else
                                AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 550),
                                    transitionBuilder: (child, animation) =>
                                        FadeTransition(
                                            opacity: animation,
                                            child: SlideTransition(
                                                position: Tween(
                                                        begin: Offset(
                                                            rtl ? .09 : -.09,
                                                            0),
                                                        end: Offset.zero)
                                                    .animate(CurvedAnimation(
                                                        parent: animation,
                                                        curve: Curves
                                                            .easeOutCubic)),
                                                child: child)),
                                    layoutBuilder: (current, previous) => Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              for (final old in previous)
                                                IgnorePointer(
                                                    child: ExcludeSemantics(
                                                        child: old)),
                                              if (current != null) current,
                                            ]),
                                    child: KeyedSubtree(
                                        key: ValueKey(index),
                                        child:
                                            _message(item, ink, accent, dark))),
                              if (count > 1)
                                Positioned(
                                    left: 0,
                                    right: 0,
                                    bottom: 0,
                                    child: RepaintBoundary(
                                        child: AnimatedBuilder(
                                            animation: clock,
                                            builder: (_, child) =>
                                                LinearProgressIndicator(
                                                    value: clock.value,
                                                    minHeight: 3,
                                                    backgroundColor: dark
                                                        ? Colors.white12
                                                        : Colors.black12,
                                                    color: const Color(
                                                        0xfff7931e))))),
                            ])))))));
  }

  Widget _message(Announcement item, Color ink, Color accent, bool dark) {
    final tr = widget.loc.tr;
    // The live feed may include generic acquisition copy. Replace the whole
    // merchant slide so both its text and tap target reflect the current user.
    if (item == Announcement.merchant) {
      final access = MerchantScope.maybeOf(context)?.access;
      if (access != null) {
        final retry = access == MerchantAccess.unavailable;
        final action = switch (access) {
          MerchantAccess.none => 'merchant_create',
          MerchantAccess.pending => 'merchant_edit',
          MerchantAccess.rejected => 'merchant_reapply',
          MerchantAccess.unavailable => 'wallet_retry',
          _ => null,
        };
        // Keep the whole slide tappable without stacking two full-height controls
        // over the map hint on narrow screens.
        return InkWell(
          onTap: retry
              ? MerchantScope.maybeOf(context)?.refresh
              : access.editable
                  ? () => showMerchantSignup(context, widget.loc)
                  : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: 74),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            alignment: AlignmentDirectional.centerStart,
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MerchantBadge(widget.loc, access),
                  if (action != null)
                    Padding(
                      padding:
                          const EdgeInsetsDirectional.only(start: 8, top: 3),
                      child: Text(tr(action),
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13)),
                    ),
                ]),
          ),
        );
      }
    }
    final logo = item == Announcement.start;
    final orange = [
      Announcement.charity,
      Announcement.merchant,
      Announcement.vip
    ].contains(item);
    return InkWell(
        onTap: () => widget.onOpen(item),
        child: LayoutBuilder(builder: (context, box) {
          final small = box.maxWidth < 360;
          return Padding(
              padding: EdgeInsets.symmetric(horizontal: small ? 9 : 14),
              child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 74),
                  child: Row(children: [
                    Container(
                        width: small ? 34 : 46,
                        height: small ? 36 : 46,
                        decoration: BoxDecoration(
                            color:
                                logo || !dark ? Colors.white : Colors.white12,
                            border: Border.all(color: Colors.white24),
                            borderRadius: BorderRadius.circular(14)),
                        alignment: Alignment.center,
                        child: logo
                            ? Image.asset('assets/brand/treends.png',
                                width: 38, semanticLabel: 'Treends')
                            : Icon(item.icon,
                                size: small ? 19 : 24,
                                color: item == Announcement.charity
                                    ? const Color(0xffffb347)
                                    : ink)),
                    SizedBox(width: small ? 6 : 11),
                    Expanded(
                        child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 1),
                              decoration: BoxDecoration(
                                  color: orange
                                      ? accent
                                      : dark
                                          ? Colors.white24
                                          : const Color(0xffeaf2ff),
                                  borderRadius: BorderRadius.circular(12)),
                              child: Text(notice?.label ?? tr(item.label),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontSize: 10.5,
                                      height: 1.35,
                                      fontWeight: FontWeight.w700,
                                      color: orange
                                          ? const Color(0xff2a1600)
                                          : dark
                                              ? ink
                                              : PortalStyle.blue))),
                          const SizedBox(height: 3),
                          Text(notice?.title ?? tr(item.title),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 14,
                                  height: 1.3,
                                  fontWeight: FontWeight.w700,
                                  color: ink)),
                          const SizedBox(height: 1),
                          Text(notice?.detail ?? tr(item.detail),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 11.5,
                                  height: 1.3,
                                  color: ink.withValues(alpha: .85))),
                        ])),
                    const SizedBox(width: 6),
                    ConstrainedBox(
                        constraints:
                            BoxConstraints(maxWidth: box.maxWidth * .31),
                        child: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: _actions(item, ink))),
                  ])));
        }));
  }

  Widget _actions(Announcement item, Color ink) {
    final tr = widget.loc.tr;
    return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: item == Announcement.partners
                      ? PortalStyle.ink
                      : Colors.white,
                  foregroundColor: item == Announcement.partners
                      ? Colors.white
                      : PortalStyle.ink,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: const Size(48, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12))),
              onPressed: () => widget.onOpen(item),
              child: Text(tr(item.action),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w800))),
          if (count > 1)
            Semantics(
                label: tr('notice_next'),
                value: '${index + 1} / $count',
                button: true,
                child: InkWell(
                    onTap: () => advance(1),
                    child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: SizedBox(
                            height: 20,
                            width: 74,
                            child: count > 7
                                ? Center(
                                    child: Text('${index + 1} / $count',
                                        style: TextStyle(
                                            color: ink, fontSize: 11)))
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                        for (int position = 0;
                                            position < count;
                                            position++)
                                          Container(
                                              width: index == position ? 14 : 5,
                                              height: 5,
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 1.75),
                                              decoration: BoxDecoration(
                                                  color: index == position
                                                      ? ink
                                                      : ink.withValues(
                                                          alpha: .35),
                                                  borderRadius:
                                                      BorderRadius.circular(4)))
                                      ]))))),
        ]);
  }
}

class _TreendsSmile extends CustomPainter {
  const _TreendsSmile();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x59f7931e)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
        Path()
          ..moveTo(4, 6)
          ..cubicTo(30, 30, 80, 38, 132, 16),
        paint);
    canvas.drawCircle(
        const Offset(139, 13), 5, paint..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(_TreendsSmile oldDelegate) => false;
}
