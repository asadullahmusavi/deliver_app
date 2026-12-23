import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'voice_session.dart';

/// The evolving texture is rendered in a single GPU pass. Redraw the cloud
/// independently of the captions and controls, including on microphone ticks.
class VoiceCloud extends StatefulWidget {
  const VoiceCloud(this.session, {super.key});
  final VoiceSession session;

  @override
  State<VoiceCloud> createState() => _VoiceCloudState();
}

class _VoiceCloudState extends State<VoiceCloud>
    with SingleTickerProviderStateMixin {
  late final clock =
      AnimationController(vsync: this, duration: const Duration(minutes: 30));
  ui.FragmentShader? shader;
  bool reduced = false;
  final motion = _CloudMotion();

  @override
  void initState() {
    super.initState();
    widget.session.addListener(_syncMotion);
    _load();
  }

  Future<void> _load() async {
    try {
      final program =
          await ui.FragmentProgram.fromAsset('shaders/voice_cloud.frag');
      if (mounted) setState(() => shader = program.fragmentShader());
    } catch (_) {
      // A gradient fallback supports renderers without runtime shaders.
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    reduced = MediaQuery.disableAnimationsOf(context);
    _syncMotion();
  }

  void _syncMotion() {
    if (reduced || widget.session.phase == VoicePhase.paused) {
      clock.stop();
    } else if (!clock.isAnimating) {
      clock.repeat();
    }
  }

  @override
  void dispose() {
    widget.session.removeListener(_syncMotion);
    clock.dispose();
    shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
      child: CustomPaint(
          painter:
              _CloudPainter(clock, widget.session, shader, reduced, motion),
          size: Size.infinite));
}

/// Preserve the motion envelope across caption rebuilds. A time-based decay
/// makes the microphone response consistent on 60 Hz and 120 Hz displays.
class _CloudMotion {
  double energy = 0;
  double speech = 0;
  double previous = 0;

  void update(double t, double target, bool speaking) {
    final dt = (t - previous).clamp(0.0, .08);
    previous = t;
    final blend = 1 - math.exp(-dt * 9);
    energy += (target - energy) * blend;
    speech += ((speaking ? 1.0 : 0.0) - speech) * blend;
  }
}

class _CloudPainter extends CustomPainter {
  _CloudPainter(
      this.clock, this.session, this.shader, this.reduced, this.motion)
      : super(repaint: clock);
  final AnimationController clock;
  final VoiceSession session;
  final ui.FragmentShader? shader;
  final bool reduced;
  final _CloudMotion motion;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.shortestSide;
    if (width <= 0) return;
    final t = reduced ? 0.0 : clock.value * 1800;
    final levels = session.mic.levels.value;
    final target = switch (session.phase) {
      VoicePhase.listening => levels.isEmpty ? 0.0 : math.sqrt(levels.last),
      VoicePhase.speaking =>
        .56 + .24 * math.sin(t * 9) + .18 * math.sin(t * 14.1),
      VoicePhase.thinking => .30 + .23 * math.cos(t * 4),
      _ => 0.0
    };
    motion.update(t, target, session.phase == VoicePhase.speaking);
    final energy = reduced ? 0.0 : motion.energy;
    final center = size.center(Offset.zero);
    final paint = Paint();
    final rect = Rect.fromCenter(center: center, width: width, height: width);
    paint.shader = const RadialGradient(
            colors: [Color(0xC2448BFF), Color(0x7D317BFA), Color(0x00317BFA)],
            stops: [0, .52, 1])
        .createShader(Rect.fromCircle(center: center, radius: width * .65));
    canvas.drawCircle(center, width * .65, paint);
    final cloud = shader;
    if (cloud == null) {
      paint.shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xffffb957),
            Color(0xff82d5ff),
            Colors.white,
            Color(0xff3378ff),
            Color(0xff172e9c)
          ]).createShader(rect);
      // Keep the soft moving silhouette even without runtime shader support.
      final path = Path();
      for (var i = 0; i <= 96; i++) {
        final angle = math.pi * 2 * i / 96;
        final radius = width *
            (.364 +
                energy * .026 +
                .016 * math.sin(angle * 3 + t * 1.78) +
                .014 * math.cos(angle * 2 - t * 1.27));
        final point = center + Offset.fromDirection(angle, radius);
        if (i == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      canvas.drawPath(path..close(), paint);
      return;
    }
    cloud
      ..setFloat(0, width)
      ..setFloat(1, t)
      ..setFloat(2, energy)
      ..setFloat(3, reduced ? 0 : motion.speech);
    paint.shader = cloud;
    canvas.save();
    canvas.translate(rect.left, rect.top);
    canvas.drawRect(Offset.zero & Size.square(width), paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CloudPainter old) => true;
}
