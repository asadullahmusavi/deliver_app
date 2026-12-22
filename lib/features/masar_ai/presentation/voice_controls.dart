import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import 'dictation.dart';

/// Keep this control mounted while switching modes so the original pointer
/// can finish a hold even after the keyboard closes or the preview grows.
class VoiceButton extends StatefulWidget {
  const VoiceButton(this.loc, this.mic, this.busy, {super.key});
  final AppLocaleController loc;
  final Dictation mic;
  final bool busy;

  @override
  State<VoiceButton> createState() => _VoiceButtonState();
}

class _VoiceButtonState extends State<VoiceButton> {
  bool holding = false;
  bool discardOnRelease = false;

  void toggle() {
    FocusScope.of(context).unfocus();
    if (widget.mic.active) {
      widget.mic.stop();
    } else {
      widget.mic.start(widget.loc.isArabic);
    }
  }

  void release({bool cancelled = false}) {
    if (!holding) return;
    widget.mic.holdHint.value = null;
    if (cancelled || discardOnRelease) {
      widget.mic.discard();
    } else {
      widget.mic.stop();
    }
    setState(() {
      holding = false;
      discardOnRelease = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final mic = widget.mic;
    final tr = widget.loc.tr;
    final enabled = !widget.busy && mic.state != MicState.stopping;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return GestureDetector(
      onLongPressStart: (_) {
        if (!enabled || mic.active) return;
        setState(() => holding = true);
        mic.holdHint.value = "voice_slide";
        toggle();
      },
      onLongPressMoveUpdate: (event) {
        if (!holding) return;
        final discard = event.offsetFromOrigin.dx * (rtl ? 1 : -1) > 72;
        if (discard != discardOnRelease) {
          setState(() => discardOnRelease = discard);
          mic.holdHint.value = discard ? 'voice_release' : 'voice_slide';
        }
      },
      onLongPressEnd: (_) => release(),
      onLongPressCancel: () => release(cancelled: true),
      child: Tooltip(
        triggerMode: TooltipTriggerMode.manual,
        message: tr(mic.active ? 'voice_stop' : 'voice_start'),
        child: IconButton.filled(
            style: IconButton.styleFrom(
                minimumSize: const Size.square(44),
                backgroundColor: mic.active
                    ? const Color(0xffc53651)
                    : const Color(0xff304e83),
                foregroundColor: Colors.white),
            onPressed: enabled ? toggle : null,
            icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 160),
                child: Icon(
                    !mic.active
                        ? Icons.mic_rounded
                        : discardOnRelease
                            ? Icons.delete_outline_rounded
                            : Icons.stop_rounded,
                    key: ValueKey((mic.active, discardOnRelease)),
                    size: 23))),
      ),
    );
  }
}

class VoicePreview extends StatelessWidget {
  const VoicePreview(this.loc, this.mic, {super.key});
  final AppLocaleController loc;
  final Dictation mic;

  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Container(
        margin: const EdgeInsetsDirectional.only(start: 20, bottom: 10),
        constraints: const BoxConstraints(maxWidth: 520),
        padding: const EdgeInsets.fromLTRB(15, 10, 15, 12),
        decoration: const BoxDecoration(
            color: PortalStyle.blue,
            borderRadius: BorderRadiusDirectional.only(
                topStart: Radius.circular(20),
                topEnd: Radius.circular(20),
                bottomStart: Radius.circular(20),
                bottomEnd: Radius.circular(5))),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.graphic_eq_rounded,
                    color: Colors.white, size: 17),
                const SizedBox(width: 6),
                Flexible(
                    child: ValueListenableBuilder(
                        valueListenable: mic.holdHint,
                        builder: (context, hint, _) => Semantics(
                            liveRegion: true,
                            child: Text(tr(hint ?? 'voice_${mic.state.name}'),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12))))),
              ]),
              ValueListenableBuilder(
                  valueListenable: mic.input,
                  builder: (context, value, _) {
                    if (value.text.isEmpty) return const SizedBox.shrink();
                    return Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: ConstrainedBox(
                            constraints: BoxConstraints(
                                maxHeight: math.min(124,
                                    MediaQuery.sizeOf(context).height * .14)),
                            child: SingleChildScrollView(
                                reverse: true,
                                child: Text(value.text,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        height: 1.5)))));
                  }),
            ]),
      ),
    );
  }
}

class VoiceMeter extends StatefulWidget {
  const VoiceMeter(this.mic, {super.key});
  final Dictation mic;
  @override
  State<VoiceMeter> createState() => _VoiceMeterState();
}

class _VoiceMeterState extends State<VoiceMeter> {
  late final Timer timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final start = widget.mic.startedAt;
    final seconds = start == null
        ? 0
        : DateTime.now().difference(start).inSeconds.clamp(0, 99);
    return Row(children: [
      const SizedBox(width: 10),
      Text('${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
          textDirection: TextDirection.ltr,
          style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontFeatures: [FontFeature.tabularFigures()])),
      const SizedBox(width: 10),
      Expanded(
          child: ValueListenableBuilder(
              valueListenable: widget.mic.levels,
              builder: (context, levels, _) => CustomPaint(
                  size: const Size(double.infinity, 32),
                  painter: _Waveform(levels, Directionality.of(context))))),
      const SizedBox(width: 10),
    ]);
  }
}

class _Waveform extends CustomPainter {
  const _Waveform(this.levels, this.direction);
  final List<double> levels;
  final TextDirection direction;
  @override
  void paint(Canvas canvas, Size size) {
    final count = (size.width / 5).floor().clamp(1, 72);
    final paint = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < count; i++) {
      final index = levels.length - 1 - i;
      final height =
          index < 0 ? 0.0 : math.sqrt(levels[index].clamp(0.0, 1.0)) * 13;
      final x = (i + .5) * size.width / count;
      final dx = direction == TextDirection.rtl ? x : size.width - x;
      paint.color =
          index < 0 ? const Color(0xff364872) : const Color(0xff8ab8ff);
      canvas.drawLine(Offset(dx, size.height / 2 - height),
          Offset(dx, size.height / 2 + height), paint);
    }
  }

  @override
  bool shouldRepaint(_Waveform old) =>
      old.levels != levels || old.direction != direction;
}
