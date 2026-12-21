import 'package:flutter/material.dart';

import '../../../core/theme/portal_style.dart';

/// Desktop has a floating inspector. Phones share the same content, with
/// separate snap positions for pin placement and comparing delivery options.
class PlannerLayout extends StatelessWidget {
  const PlannerLayout(
      {required this.map,
      required this.content,
      required this.expanded,
      required this.onExpand,
      required this.promo,
      this.footer,
      super.key});
  final Widget Function(EdgeInsets insets) map;
  final Widget Function(bool inlineFooter) content;
  final Widget? footer;
  final Widget promo;
  final bool expanded;
  final ValueChanged<bool> onExpand;

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final wide = PortalStyle.sidePanel(MediaQuery.sizeOf(context));
    return LayoutBuilder(builder: (context, constraints) {
      final h = constraints.maxHeight;
      final dock = keyboard || MediaQuery.sizeOf(context).height < 300
          ? 0.0
          : PortalStyle.dockSpace;
      final panelWidth = (constraints.maxWidth * .42)
          .clamp(330.0, PortalStyle.panelWidth)
          .toDouble();
      final drawer = !wide && !keyboard;
      final top = wide
          ? (keyboard ? 8.0 : PortalStyle.header + 4)
          : keyboard
              ? 0.0
              : expanded
                  ? 76.0
                  : (h * .38).clamp(175.0, 420.0).toDouble();
      final sheetTop = top.clamp(0.0, (h - 110).clamp(0.0, h)).toDouble();
      final mapInsets = wide
          ? EdgeInsetsDirectional.fromSTEB(
                  0, h > 530 ? 138 : 58, panelWidth + 36, h > 530 ? 88 : 12)
              .resolve(Directionality.of(context))
          : const EdgeInsets.only(top: 46);
      // When the keyboard or a short landscape viewport leaves too little room,
      // keep all controls reachable through one scrollable area.
      final fixedFooter = !keyboard && h - sheetTop - (wide ? 0 : dock) > 212;
      return Stack(children: [
        Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: wide ? h : (h * .38).clamp(220.0, 420.0).toDouble() + 18,
            child: map(mapInsets)),
        if (wide && h > 530 && !keyboard)
          PositionedDirectional(start: 20, top: 84, width: 368, child: promo),
        PositionedDirectional(
          top: sheetTop,
          start: wide ? null : 0,
          end: wide ? 20 : 0,
          width: wide ? panelWidth : null,
          bottom: wide ? 18 : 0,
          child: Container(
            decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: PortalStyle.shadow,
                borderRadius: wide
                    ? BorderRadius.circular(26)
                    : const BorderRadius.vertical(top: Radius.circular(26))),
            clipBehavior: Clip.antiAlias,
            child: Material(
                color: Colors.transparent,
                child: Column(children: [
                  if (drawer)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onExpand(!expanded),
                      onVerticalDragEnd: (event) {
                        final velocity = event.primaryVelocity ?? 0;
                        onExpand(
                            velocity.abs() < 40 ? !expanded : velocity < 0);
                      },
                      child: Semantics(
                          button: true,
                          label:
                              MaterialLocalizations.of(context).showMenuTooltip,
                          child: Center(
                              child: expanded
                                  ? const SizedBox(
                                      height: 34,
                                      child: Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          color: PortalStyle.muted))
                                  : Container(
                                      width: 42,
                                      height: 5,
                                      margin: const EdgeInsets.symmetric(
                                          vertical: 10),
                                      decoration: BoxDecoration(
                                          color: const Color(0xFFD4DBEA),
                                          borderRadius:
                                              BorderRadius.circular(4))))),
                    ),
                  Expanded(child: content(!fixedFooter)),
                  if (fixedFooter && footer != null) footer!,
                  if (!wide && fixedFooter) SizedBox(height: dock),
                ])),
          ),
        ),
      ]);
    });
  }
}

class RoutePromo extends StatelessWidget {
  const RoutePromo(this.title, this.subtitle, this.action, {super.key});
  final String title;
  final String subtitle;
  final VoidCallback action;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
            gradient: PortalStyle.navy,
            borderRadius: BorderRadius.circular(20),
            boxShadow: PortalStyle.shadow),
        child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: action,
              child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Row(children: [
                    Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                            color: Colors.white12,
                            borderRadius: BorderRadius.circular(14)),
                        child: const Icon(Icons.bolt_rounded,
                            color: PortalStyle.gold, size: 28)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(title,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800)),
                          Text(subtitle,
                              style: const TextStyle(
                                  color: Color(0xFFCDDBFA), fontSize: 12)),
                        ])),
                    const Icon(Icons.arrow_forward_rounded,
                        color: Colors.white, size: 21),
                  ])),
            )),
      );
}
