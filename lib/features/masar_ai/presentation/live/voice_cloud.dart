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
          painter: _CloudPainter(clock, widget.session, shader, reduced),
          size: Size.infinite));
}

class _CloudPainter extends CustomPainter {
  _CloudPainter(this.clock, this.session, this.shader, this.reduced)
      : super(repaint: clock);
  final AnimationController clock;
  final VoiceSession session;
  final ui.FragmentShader? shader;
  final bool reduced;
  double energy = 0;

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
    energy += ((reduced ? 0.0 : target) - energy) * .13;
    final center = size.center(Offset.zero);
    final paint = Paint();
    final rect = Rect.fromCenter(center: center, width: width, height: width);
    paint.shader = const RadialGradient(
            colors: [Color(0xC2448BFF), Color(0x7D317BFA), Color(0x00317BFA)],
            stops: [0, .52, 1])
        .createShader(Rect.fromCircle(center: center, radius: width * .65));
    canvas.drawCircle(center, width * .65, paint);
    if (session.phase == VoicePhase.listening ||
        session.phase == VoicePhase.speaking) {
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = const Color(0xff93c8ff).withValues(alpha: .14 + .26 * energy);
      canvas.drawCircle(center, width * (.426 + .038 * energy), ring);
      ring.color = const Color(0x187cb4ff);
      canvas.drawCircle(center, width * (.459 + .035 * energy), ring);
    }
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
      canvas.drawCircle(center, width * (.364 + energy * .026), paint);
      return;
    }
    cloud
      ..setFloat(0, width)
      ..setFloat(1, t)
      ..setFloat(2, energy)
      ..setFloat(3, session.phase == VoicePhase.speaking ? 1 : 0);
    paint.shader = cloud;
    canvas.save();
    canvas.translate(rect.left, rect.top);
    canvas.drawRect(Offset.zero & Size.square(width), paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CloudPainter old) => true;
}
