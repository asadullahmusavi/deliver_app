import 'package:flutter/material.dart';
import '../../../core/theme/portal_style.dart';

/// Decorative map only. No location access or tile requests before sign-in.
class DeliveryArt extends StatelessWidget {
  const DeliveryArt({super.key});

  @override
  Widget build(BuildContext context) => const RepaintBoundary(
        child: CustomPaint(painter: _RoutePainter()),
      );
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawPaint(Paint()..color = const Color(0xFFE5EDFC));
    canvas.translate(size.width / 2, size.height / 2);
    final tall = size.height > size.width;
    final scale = size.width / 360;
    canvas.scale(scale);
    _streets(canvas);
    final end = Offset(112, tall ? -125 : -9);
    final start = Offset(-116, tall ? 122 : 13);
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(-45, start.dy + 44, -117, -40, 0, 2)
      ..cubicTo(120, 45, 40, end.dy - 30, end.dx, end.dy);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3
      ..color = PortalStyle.blue;
    final metric = path.computeMetrics().first;
    for (double d = 0; d < metric.length; d += 11) {
      canvas.drawPath(metric.extractPath(d, d + 5), line);
    }
    canvas.drawCircle(start, 13, Paint()..color = Colors.white);
    canvas.drawCircle(start, 10, Paint()..color = PortalStyle.ink);
    canvas.drawCircle(start, 4, Paint()..color = Colors.white);
    canvas.save();
    canvas.translate(end.dx, end.dy);
    canvas.drawOval(const Rect.fromLTWH(-13, -4, 26, 9),
        Paint()..color = const Color(0x332563EB));
    final pin = Path()
      ..moveTo(0, 0)
      ..cubicTo(-5, -4, -18, -18, -18, -27)
      ..arcToPoint(const Offset(18, -27), radius: const Radius.circular(18))
      ..cubicTo(18, -18, 5, -4, 0, 0);
    canvas.drawShadow(pin, PortalStyle.ink, 6, false);
    canvas.drawPath(pin, Paint()..color = PortalStyle.blue);
    canvas.drawCircle(const Offset(0, -27), 7, Paint()..color = Colors.white);
    canvas.restore();
    canvas.scale(tall ? 1.55 : 0.93);
    _parcel(canvas);
  }

  void _streets(Canvas canvas) {
    canvas.save();
    canvas.rotate(-0.38);
    final road = Paint()..color = const Color(0xBFFFFFFF);
    for (int i = -8; i <= 8; i++) {
      final major = i % 3 == 0;
      road.strokeWidth = major ? 7 : 2;
      final x = 60.0 * i + 23;
      canvas.drawLine(Offset(x, -500), Offset(x, 500), road);
      canvas.drawLine(Offset(-500, x), Offset(500, x), road);
    }
    final coast = Path()
      ..moveTo(-420, -315)
      ..quadraticBezierTo(10, -85, 250, -160)
      ..lineTo(450, -500)
      ..lineTo(-420, -500)
      ..close();
    canvas.drawPath(coast, Paint()..color = const Color(0xFFC6DCFF));
    canvas.restore();
  }

  void _parcel(Canvas canvas) {
    final shadow = Paint()
      ..color = const Color(0x44213D80)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    canvas.drawOval(const Rect.fromLTWH(-50, 36, 100, 14), shadow);
    void face(List<Offset> points, Color color) {
      canvas.drawPath(Path()..addPolygon(points, true), Paint()..color = color);
    }

    const top = Offset(0, -55),
        left = Offset(-48, -33),
        right = Offset(48, -33),
        front = Offset(0, -11),
        base = Offset(0, 44);
    face([left, front, base, const Offset(-48, 22)], PortalStyle.gold);
    face([right, front, base, const Offset(48, 22)], const Color(0xFFE97914));
    face([left, top, right, front], const Color(0xFFFFCE61));
    face(const [
      Offset(-31, -25),
      Offset(17, -47),
      Offset(31, -41),
      Offset(-17, -19)
    ], const Color(0xFFFFF0C1));
    face(const [
      Offset(-31, -25),
      Offset(-17, -19),
      Offset(-17, 0),
      Offset(-31, -6)
    ], const Color(0xFFFFDA86));
    face(const [Offset(9, -6), Offset(37, -19), Offset(37, 1), Offset(9, 14)],
        Colors.white);
    for (double i = 13; i < 34; i += 3) {
      final y = -3 - (i - 13) * .46;
      canvas.drawLine(
          Offset(i, y),
          Offset(i, y + 11),
          Paint()
            ..color = PortalStyle.ink
            ..strokeWidth = i.toInt().isEven ? 1 : 2);
    }
  }

  @override
  bool shouldRepaint(_RoutePainter oldDelegate) => false;
}
