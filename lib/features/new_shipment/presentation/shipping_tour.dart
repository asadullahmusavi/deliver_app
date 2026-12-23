import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';

enum ShippingStep { location, courier, review, multiple }

/// One set per planner. The same controls can move between the phone drawer
/// and desktop panel without duplicating the tour or storing screen offsets.
class ShippingTargets {
  final keys = {for (final step in ShippingStep.values) step: GlobalKey()};
  GlobalKey operator [](ShippingStep step) => keys[step]!;
}

Future<void> showShippingTour(BuildContext context, AppLocaleController loc,
    ShippingTargets targets, VoidCallback showExample) {
  return showGeneralDialog<void>(
    context: context,
    barrierColor: Colors.transparent,
    transitionDuration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 160),
    pageBuilder: (_, animation, secondary) => _Tour(loc, targets, showExample),
  );
}

class _Tour extends StatefulWidget {
  const _Tour(this.loc, this.targets, this.showExample);
  final AppLocaleController loc;
  final ShippingTargets targets;
  final VoidCallback showExample;

  @override
  State<_Tour> createState() => _TourState();
}

class _TourState extends State<_Tour> {
  ShippingStep step = ShippingStep.location;
  Rect? focus;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.of(context);
    measure();
  }

  // Let the new sample, drawer and footer lay out before scrolling. The
  // viewport applies its new paint transform on the following frame.
  void measure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final target = widget.targets[step].currentContext;
      if (target == null) return;
      Scrollable.ensureVisible(target, alignment: .15);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final box = widget.targets[step].currentContext?.findRenderObject();
        if (box is! RenderBox || !box.hasSize) return;
        final rect = box.localToGlobal(Offset.zero) & box.size;
        if (rect != focus) setState(() => focus = rect);
      });
      WidgetsBinding.instance.scheduleFrame();
    });
  }

  void next() {
    if (step == ShippingStep.multiple) {
      Navigator.pop(context);
      return;
    }
    if (step == ShippingStep.location) widget.showExample();
    setState(() {
      focus = null;
      step = ShippingStep.values[step.index + 1];
    });
    measure();
  }

  @override
  Widget build(BuildContext context) {
    final screen = Offset.zero & MediaQuery.sizeOf(context);
    final safe = MediaQuery.paddingOf(context).deflateRect(screen).deflate(12);
    final hole = focus?.inflate(6).intersect(screen.deflate(3));
    final area = _cardArea(safe, hole);
    return Stack(fit: StackFit.expand, children: [
      CustomPaint(painter: _Spotlight(hole)),
      Positioned.fromRect(
          rect: area,
          child: Align(
            alignment: Alignment.center,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: _StepCard(widget.loc, step, next),
            ),
          )),
    ]);
  }
}

// Prefer the map beside the panel. On phones use whichever side of the
// highlighted control has more room, including after a rotation.
Rect _cardArea(Rect safe, Rect? hole) {
  if (hole == null || hole.isEmpty) return safe;
  final gap = hole.inflate(14);
  if (gap.left - safe.left >= 320) {
    return Rect.fromLTRB(safe.left, safe.top, gap.left, safe.bottom);
  }
  if (safe.right - gap.right >= 320) {
    return Rect.fromLTRB(gap.right, safe.top, safe.right, safe.bottom);
  }
  final above = gap.top - safe.top;
  final below = safe.bottom - gap.bottom;
  if (math.max(above, below) < 112) return safe;
  return above > below
      ? Rect.fromLTRB(safe.left, safe.top, safe.right, gap.top)
      : Rect.fromLTRB(safe.left, gap.bottom, safe.right, safe.bottom);
}

class _Spotlight extends CustomPainter {
  const _Spotlight(this.hole);
  final Rect? hole;

  @override
  void paint(Canvas canvas, Size size) {
    final mask = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size);
    final rect = hole;
    if (rect != null && !rect.isEmpty) {
      final cutout = RRect.fromRectAndRadius(rect, const Radius.circular(20));
      mask.addRRect(cutout);
      canvas.drawRRect(
          cutout,
          Paint()
            ..color = PortalStyle.gold
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4);
    }
    canvas.drawPath(mask, Paint()..color = const Color(0xAD09122C));
  }

  @override
  bool shouldRepaint(_Spotlight oldDelegate) => hole != oldDelegate.hole;
}

class _StepCard extends StatelessWidget {
  const _StepCard(this.loc, this.step, this.next);
  final AppLocaleController loc;
  final ShippingStep step;
  final VoidCallback next;

  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    final last = step == ShippingStep.multiple;
    return Material(
      elevation: 12,
      shadowColor: Colors.black38,
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        key: ValueKey(step),
        padding: const EdgeInsets.all(18),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Semantics(
              liveRegion: true,
              header: true,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        tr('guide_progress', params: {
                          'n': '${step.index + 1}',
                          'total': '${ShippingStep.values.length}'
                        }),
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF985000),
                            fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(tr('tour_${step.name}_title'),
                        style: const TextStyle(
                            fontWeight: FontWeight.w900, fontSize: 19)),
                    const SizedBox(height: 6),
                    Text(tr('tour_${step.name}_body'),
                        style: const TextStyle(
                            fontSize: 15,
                            height: 1.5,
                            color: Color(0xFF45536F))),
                  ])),
          const SizedBox(height: 16),
          Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 10,
              children: [
                Row(mainAxisSize: MainAxisSize.min, spacing: 5, children: [
                  for (final item in ShippingStep.values)
                    AnimatedContainer(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 160),
                        height: 8,
                        width: item == step ? 21 : 8,
                        decoration: BoxDecoration(
                            color: item == step
                                ? PortalStyle.gold
                                : PortalStyle.line,
                            borderRadius: BorderRadius.circular(6))),
                ]),
                Wrap(spacing: 8, children: [
                  if (!last)
                    TextButton(
                        style: TextButton.styleFrom(
                            backgroundColor: PortalStyle.mist,
                            foregroundColor: PortalStyle.muted),
                        onPressed: () => Navigator.pop(context),
                        child: Text(tr('guide_skip'))),
                  FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: PortalStyle.ink),
                      onPressed: next,
                      child: Text(tr(last ? 'guide_done' : 'guide_next'))),
                ]),
              ]),
        ]),
      ),
    );
  }
}
