import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/app_palette.dart';
import '../../../shared/widgets/masar_widgets.dart';
import 'masar_ai_controller.dart';

class MasarAiScreen extends StatefulWidget {
  const MasarAiScreen({
    required this.controller,
    required this.localeController,
    super.key,
  });

  final MasarAiController controller;
  final AppLocaleController localeController;

  @override
  State<MasarAiScreen> createState() => _MasarAiScreenState();
}

class _MasarAiScreenState extends State<MasarAiScreen>
    with TickerProviderStateMixin {
  final TextEditingController _input = TextEditingController();
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  )..repeat();

  static const List<String> _examples = [
    'I\'m in Al Amerat, send 3 orders: first to Al Maabilah via Wasalli clothes, second to Salalah via Daleeli perfume, third to Saham via Asyad incense',
    'Send clothes to Al Khoudh home delivery for Salem 92345678 cash on delivery 18 OMR',
    '5 clothing orders from Al Maabilah: Al Qurum, Ruwi, Seeb, Sohar, Ibri — pick the cheapest',
  ];

  @override
  void dispose() {
    _spin.dispose();
    _input.dispose();
    super.dispose();
  }

  void _runPrompt(String text) {
    final String trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _input.text = trimmed;
    widget.controller.generateDrafts(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocaleController loc = widget.localeController;
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (BuildContext context, Widget? _) {
        return Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -0.35),
              radius: 1.15,
              colors: [
                Color(0xFF15275E),
                Color(0xFF0A1434),
                Color(0xFF050A1B),
              ],
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    const SparkAvatar(size: 38),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.tr('ai_title'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          loc.isArabic
                              ? 'من تريندز · مساعد الشحن الذكي'
                              : 'From Treends · Smart shipping assistant',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                      child: Text(
                        loc.isArabic ? 'وضع تجريبي محلي' : 'Local demo mode',
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: loc.toggleLanguage,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.08),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            loc.isArabic ? 'EN' : 'ع',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                  children: [
                    Center(
                      child: SizedBox(
                        width: 118,
                        height: 118,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 116,
                              height: 116,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppPalette.blue.withValues(
                                      alpha: 0.34,
                                    ),
                                    blurRadius: 34,
                                    spreadRadius: 2,
                                  ),
                                  BoxShadow(
                                    color: AppPalette.orange.withValues(
                                      alpha: 0.22,
                                    ),
                                    blurRadius: 26,
                                    offset: const Offset(-8, -6),
                                  ),
                                ],
                              ),
                            ),
                            RotationTransition(
                              turns: _spin,
                              child: CustomPaint(
                                size: const Size(116, 116),
                                painter: _OrbSpinnerRingPainter(),
                              ),
                            ),
                            Container(
                              width: 96,
                              height: 96,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  center: Alignment(-0.35, -0.38),
                                  radius: 0.85,
                                  colors: [
                                    Color(0xFFFFFFFF),
                                    Color(0xFF9EC0F2),
                                    Color(0xFF365999),
                                    Color(0xFF14224A),
                                  ],
                                  stops: [0.0, 0.35, 0.78, 1.0],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Center(
                      child: Text(
                        'Hi! What are you sending today?',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Center(
                      child: CustomPaint(
                        size: const Size(120, 14),
                        painter: _SmileArcPainter(),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: Text(
                          'Tell me how many orders, where to, via which company and what\'s inside — and I\'ll prepare the orders for you. You can send locations with the pin button.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.72),
                            fontSize: 12.5,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: ElevatedButton.icon(
                        onPressed: () => _runPrompt(_examples.first),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppPalette.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        icon: const Icon(Icons.mic_none, size: 18),
                        label: const Text(
                          'Talk to Masar AI',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Or try an example:',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ..._examples.map(
                      (String ex) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _runPrompt(ex),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.12),
                              ),
                            ),
                            child: Text(
                              ex,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    ...widget.controller.drafts.map(
                      (String d) => Container(
                        margin: const EdgeInsets.only(top: 6),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppPalette.navy2,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppPalette.orange.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          d,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 96),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.07),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.14),
                        ),
                      ),
                      child: const Icon(
                        Icons.location_on_outlined,
                        color: Colors.white70,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [AppPalette.orange, AppPalette.blue],
                        ),
                      ),
                      child: const Icon(
                        Icons.mic,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.07),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.14),
                          ),
                        ),
                        child: TextField(
                          controller: _input,
                          onSubmitted: _runPrompt,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                          decoration: InputDecoration(
                            hintText: loc.isArabic
                                ? 'اكتب طلباتك...'
                                : 'Type your orders...',
                            hintStyle: TextStyle(
                              color: Colors.white.withValues(alpha: 0.50),
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _runPrompt(_input.text),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppPalette.blue,
                        ),
                        child: const Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OrbSpinnerRingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;
    final SweepGradient sweep = SweepGradient(
      colors: [
        AppPalette.orange.withValues(alpha: 0.0),
        AppPalette.orange,
        AppPalette.sky,
        AppPalette.blue,
        AppPalette.orange.withValues(alpha: 0.0),
      ],
      stops: const [0.0, 0.22, 0.52, 0.78, 1.0],
    );
    final Paint paint = Paint()
      ..shader = sweep.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect.deflate(3), 0, 2 * pi, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SmileArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Rect.fromLTWH(8, -14, size.width - 16, 26);
    canvas.drawArc(
      r,
      0.15 * pi,
      0.70 * pi,
      false,
      Paint()
        ..color = AppPalette.orange
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      const Offset(10, 2),
      3.5,
      Paint()..color = AppPalette.orange,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}