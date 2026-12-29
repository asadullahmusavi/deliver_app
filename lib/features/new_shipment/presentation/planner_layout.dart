import 'package:flutter/material.dart';

import '../../../core/theme/portal_style.dart';

/// Desktop has a floating inspector. Phones share the same content, with
/// separate snap positions for pin placement and comparing delivery options.
class PlannerLayout extends StatelessWidget {
  const PlannerLayout(
      {required this.map,
      required this.content,
      required this.expanded,
      this.overview = false,
      required this.onExpand,
      this.footer,
      super.key});
  final Widget Function(EdgeInsets insets) map;
  final Widget Function(bool inlineFooter) content;
  final Widget? footer;
  final bool expanded, overview;
  final ValueChanged<bool> onExpand;

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final wide = PortalStyle.sidePanel(MediaQuery.sizeOf(context));
    return LayoutBuilder(builder: (context, constraints) {
      final h = constraints.maxHeight;
      final panelWidth = (constraints.maxWidth * .42)
          .clamp(330.0, PortalStyle.panelWidth)
          .toDouble();
      final drawer = !wide && !keyboard;
      final showOverview = overview && !keyboard && !expanded && h >= 430;
      final top = wide
          ? (keyboard
              ? 8.0
              : h > 520
                  ? 146.0
                  : 64.0)
          : keyboard
              ? 0.0
              : expanded
                  ? 76.0
                  : showOverview
                      ? (h - 234).clamp(220.0, h).toDouble()
                      : (h * .38).clamp(175.0, 420.0).toDouble();
      final sheetTop = top.clamp(0.0, (h - 110).clamp(0.0, h)).toDouble();
      // Keep the pin and zoom controls usable on short screens and at large type sizes.
      final mapInsets = wide
          ? EdgeInsetsDirectional.fromSTEB(0, showOverview ? 146 : 58,
                  panelWidth + 36, h > 530 ? 88 : 12)
              .resolve(Directionality.of(context))
          : EdgeInsets.only(top: showOverview && sheetTop >= 325 ? 146 : 46);
      // When the keyboard or a short landscape viewport leaves too little room,
      // keep all controls reachable through one scrollable area.
      // At larger text sizes the review summary and button stack vertically.
      final textSize = MediaQuery.textScalerOf(context).scale(16);
      final footerSpace = textSize > 21 ? 148 + 8 * textSize : 212;
      final fixedFooter =
          !keyboard && !showOverview && h - sheetTop > footerSpace;
      return Stack(children: [
        Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: wide
                ? h
                : showOverview
                    ? sheetTop
                    : (h * .38).clamp(220.0, 420.0).toDouble() + 18,
            child: map(mapInsets)),
        PositionedDirectional(
          key: const ValueKey('planner-sheet'),
          top: sheetTop,
          start: wide ? null : 0,
          end: wide ? 20 : 0,
          width: wide ? panelWidth : null,
          bottom: wide ? (h > 520 ? 82 : 18) : 0,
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
                  if (wide && showOverview)
                    Center(
                        child: Container(
                            width: 38,
                            height: 5,
                            margin: const EdgeInsets.symmetric(vertical: 9),
                            decoration: BoxDecoration(
                                color: const Color(0xffd7dbe1),
                                borderRadius: BorderRadius.circular(5)))),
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
                ])),
          ),
        ),
      ]);
    });
  }
}
