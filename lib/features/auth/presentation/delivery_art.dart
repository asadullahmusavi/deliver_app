import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';

/// Contract the header while the keyboard is open without moving the form
/// between different scroll views.
class LoginBanner extends StatelessWidget {
  const LoginBanner(
      {required this.loc,
      required this.compact,
      required this.wide,
      super.key});
  final AppLocaleController loc;
  final bool compact;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final height = compact
        ? 108.0
        : wide
            ? 190.0
            : (MediaQuery.sizeOf(context).height * .33).clamp(194.0, 310.0);
    return Container(
      decoration: const BoxDecoration(gradient: PortalStyle.navy),
      child: SafeArea(
          top: !wide,
          bottom: false,
          child: SizedBox(
            height: height.roundToDouble(),
            child: Stack(fit: StackFit.expand, children: [
              if (!compact) const CustomPaint(painter: _FlightPath()),
              Align(
                  alignment: compact
                      ? AlignmentDirectional.centerStart
                      : const Alignment(0, .03),
                  child: Padding(
                      padding: EdgeInsetsDirectional.only(
                          start: compact ? 20 : 12,
                          end: compact ? 130 : 12,
                          bottom: compact ? 24 : 0),
                      child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            const CustomPaint(
                                size: Size(46, 48), painter: _Layers()),
                            const SizedBox(width: 12),
                            Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(loc.tr('sub_brand'),
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 38,
                                          fontWeight: FontWeight.w900,
                                          height: 1.2)),
                                  Text(loc.tr('app_name'),
                                      style: const TextStyle(
                                          color: Color(0xFFCDDDFF),
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600)),
                                ]),
                          ])))),
              PositionedDirectional(
                  top: compact ? 16 : 10,
                  end: 14,
                  child: TextButton.icon(
                      style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: const Color(0x18FFFFFF),
                          minimumSize: const Size(78, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 14)),
                      icon: const Icon(Icons.translate_rounded, size: 18),
                      onPressed: loc.toggleLocale,
                      label: Text(loc.isArabic ? 'English' : 'العربية'))),
              const Align(
                  alignment: Alignment.bottomCenter,
                  child: DecoratedBox(
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(28))),
                      child: SizedBox(height: 28, width: double.infinity))),
            ]),
          )),
    );
  }
}

class _Layers extends CustomPainter {
  const _Layers();
  @override
  void paint(Canvas canvas, Size size) {
    const colors = [PortalStyle.gold, Color(0xFF72ABFF), Colors.white];
    for (int i = 0; i < 3; i++) {
      final y = 20.0 - i * 10;
      canvas.drawPath(
          Path()
            ..moveTo(1, y + 12)
            ..lineTo(23, y)
            ..lineTo(45, y + 12)
            ..lineTo(23, y + 24)
            ..close(),
          Paint()
            ..color = colors[i]
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.fill);
    }
  }

  @override
  bool shouldRepaint(_Layers oldDelegate) => false;
}

class _FlightPath extends CustomPainter {
  const _FlightPath();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height - 28;
    canvas.clipRect(Offset.zero & size);
    final brush = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = const Color(0x204EA1FF);
    for (int i = 0; i < 5; i++) {
      canvas.drawCircle(
          Offset(w * 1.06, h * 1.25), w * (.25 + i * .044), brush);
      canvas.drawCircle(Offset(-w * .1, -h * .3), w * (.25 + i * .044), brush);
    }
    final path = Path()
      ..moveTo(-8, h * .73)
      ..cubicTo(w * .23, h * .48, w * .44, h * 1.27, w * .79, h * .77)
      ..quadraticBezierTo(w * .9, h * .6, w + 8, h * .64);
    final metric = path.computeMetrics().first;
    brush.color = const Color(0x9894BBFF);
    for (double d = 0; d < metric.length; d += 9) {
      canvas.drawPath(metric.extractPath(d, d + 4), brush);
    }
    for (final t in [.17, .83]) {
      final point = metric.getTangentForOffset(metric.length * t)!.position;
      canvas.drawCircle(point, 8, Paint()..color = const Color(0x22FFFFFF));
      canvas.drawCircle(
          point, 4, Paint()..color = t < .5 ? Colors.white : PortalStyle.gold);
    }
  }

  @override
  bool shouldRepaint(_FlightPath oldDelegate) => false;
}
