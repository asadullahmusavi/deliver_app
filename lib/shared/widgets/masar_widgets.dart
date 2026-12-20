import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../core/localization/app_locale_controller.dart';
import '../../core/theme/app_palette.dart';

Future<T?> showBlurredDialog<T>(
  BuildContext context,
  AppLocaleController locale,
  Widget child,
) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (BuildContext c, Animation<double> a, Animation<double> s) {
      return Directionality(
        textDirection: locale.textDirection,
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: GestureDetector(
                onTap: () => Navigator.of(c).pop(),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(color: AppPalette.navy.withValues(alpha: 0.30)),
                ),
              ),
            ),
            Positioned.fill(child: SafeArea(child: Center(child: child))),
          ],
        ),
      );
    },
    transitionBuilder: (
      BuildContext c,
      Animation<double> a,
      Animation<double> s,
      Widget ch,
    ) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.95, end: 1.0)
              .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
          child: ch,
        ),
      );
    },
  );
}

class TreendsLogo extends StatelessWidget {
  const TreendsLogo({super.key});

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(size: Size(86, 30), painter: _LogoPainter());
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final TextPainter tp = TextPainter(
      text: const TextSpan(
        text: 'Treends',
        style: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: AppPalette.navy,
          letterSpacing: -0.3,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, const Offset(0, 2));

    final List<TextBox> boxes =
        tp.getBoxesForSelection(const TextSelection(baseOffset: 2, extentOffset: 4));
    if (boxes.isNotEmpty) {
      final Rect arcRect = Rect.fromLTRB(
        boxes.first.left + 1,
        14,
        boxes.last.right - 1,
        27,
      );
      canvas.drawArc(
        arcRect,
        0.12 * pi,
        0.76 * pi,
        false,
        Paint()
          ..color = AppPalette.orange
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LogoPainter oldDelegate) => false;
}

class DemoBadge extends StatelessWidget {
  const DemoBadge({required this.label, super.key});
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: AppPalette.orangeSoft,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: AppPalette.orange.withValues(alpha: 0.45)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            color: AppPalette.orangeDeep,
          ),
        ),
      );
}

class SparkAvatar extends StatelessWidget {
  const SparkAvatar({this.size = 34, super.key});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFF7A21B), Color(0xFF3D7BFF)],
          ),
        ),
        child: Icon(Icons.auto_awesome, color: Colors.white, size: size * 0.5),
      );
}

class CompanyAvatar extends StatelessWidget {
  const CompanyAvatar({
    required this.companyIndex,
    this.size = 40,
    this.square = false,
    super.key,
  });

  final int companyIndex;
  final double size;
  final bool square;

  @override
  Widget build(BuildContext context) {
    final CarrierSpec c = AppPalette.carrierAt(companyIndex);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.color,
        borderRadius: square ? BorderRadius.circular(size * 0.3) : null,
        shape: square ? BoxShape.rectangle : BoxShape.circle,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: c.color.withValues(alpha: 0.30),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: Text(
          c.letter,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: size * 0.42,
          ),
        ),
      ),
    );
  }
}

class DirBadge extends StatelessWidget {
  const DirBadge({required this.incoming, required this.label, super.key});
  final bool incoming;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
        decoration: BoxDecoration(
          color: incoming ? AppPalette.orangeSoft : AppPalette.blueSoft,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
            color: incoming ? AppPalette.orangeDeep : AppPalette.blue,
          ),
        ),
      );
}

class IconLine extends StatelessWidget {
  const IconLine({required this.icon, required this.text, super.key});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
        children: <Widget>[
          Icon(icon, size: 12, color: AppPalette.faint),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: AppPalette.sub),
            ),
          ),
        ],
      );
}

class DashedCircle extends StatelessWidget {
  const DashedCircle({
    required this.size,
    this.color = AppPalette.faint,
    this.child,
    super.key,
  });

  final double size;
  final Color color;
  final Widget? child;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size(size, size),
        painter: _DashPainter(color),
        child: SizedBox(width: size, height: size, child: Center(child: child)),
      );
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path()
      ..addOval(Rect.fromLTWH(1, 1, size.width - 2, size.height - 2));
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final ui.PathMetric m in path.computeMetrics()) {
      double d = 0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, min(d + 4, m.length)), paint);
        d += 7.5;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter oldDelegate) => oldDelegate.color != color;
}

class CircleIconBtn extends StatelessWidget {
  const CircleIconBtn({
    required this.icon,
    required this.onTap,
    this.child,
    super.key,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Widget? child;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppPalette.surface,
            shape: BoxShape.circle,
            border: Border.all(color: AppPalette.line),
          ),
          child: Center(
            child: child ?? Icon(icon, size: 18, color: AppPalette.navy),
          ),
        ),
      );
}