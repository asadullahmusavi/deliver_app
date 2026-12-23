import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/config/env.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../data/cloud_chat.dart';
import 'dictation.dart';

TextDirection? voiceDirection(String text) {
  final first = RegExp(r'[a-zA-Z\u0621-\u064a]').firstMatch(text);
  if (first == null) return null;
  return first.group(0)!.codeUnitAt(0) > 127
      ? TextDirection.rtl
      : TextDirection.ltr;
}

/// Live conversation is separate from recording an editable message.
class TalkButton extends StatelessWidget {
  const TalkButton(this.loc, this.onPressed, {super.key});
  final AppLocaleController loc;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final label = loc.tr('ai_talk');
    final compact = MediaQuery.sizeOf(context).width < 540 ||
        MediaQuery.textScalerOf(context).scale(14) > 18;
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xff539aff),
                  Color(0xff2467ed),
                  Color(0xff1945bd)
                ]),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x503379fa),
                  blurRadius: 16,
                  offset: Offset(0, 4))
            ]),
        child: FilledButton(
          style: FilledButton.styleFrom(
              minimumSize: const Size.square(54),
              padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 18),
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
              shape: const StadiumBorder()),
          onPressed: onPressed,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.graphic_eq_rounded,
                size: 27, semanticLabel: compact ? label : null),
            if (!compact) ...[
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
            ],
          ]),
        ),
      ),
    );
  }
}

/// Keep this control mounted while switching modes so the original pointer
/// can finish a hold even after the keyboard closes or the preview grows.
class VoiceButton extends StatefulWidget {
  const VoiceButton(this.loc, this.mic, this.busy, this.generate, {super.key});
  final VoidCallback generate;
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
      widget.mic.start(widget.mic.arabic ?? widget.loc.isArabic);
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
      child: ValueListenableBuilder(
          valueListenable: mic.input,
          builder: (context, value, _) {
            final text = value.text.trim();
            final send = !mic.active && text.isNotEmpty;
            final valid =
                !send || !AppEnv.useChat || text.length <= CloudChat.maxInput;
            final icon = widget.busy || mic.state == MicState.stopping
                ? Icons.more_horiz_rounded
                : discardOnRelease
                    ? Icons.delete_outline_rounded
                    : mic.active
                        ? Icons.stop_rounded
                        : send
                            ? Icons.send_rounded
                            : Icons.mic_rounded;
            final label = send
                ? (AppEnv.useChat ? 'ai_send' : 'ai_generate_btn')
                : mic.active
                    ? 'voice_stop'
                    : 'voice_start';
            final color =
                mic.active ? const Color(0xffc53651) : PortalStyle.blue;
            return Tooltip(
                triggerMode: TooltipTriggerMode.manual,
                message: tr(label),
                child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    decoration:
                        BoxDecoration(shape: BoxShape.circle, boxShadow: [
                      BoxShadow(
                          color: color.withValues(
                              alpha: send || mic.active ? .25 : 0),
                          blurRadius: 16,
                          offset: const Offset(0, 4))
                    ]),
                    child: IconButton.filled(
                        style: IconButton.styleFrom(
                            minimumSize: const Size.square(44),
                            fixedSize: const Size.square(44),
                            padding: EdgeInsets.zero,
                            backgroundColor: send || mic.active
                                ? color
                                : const Color(0xff263c64),
                            foregroundColor: Colors.white),
                        onPressed: !enabled || !valid
                            ? null
                            : send
                                ? widget.generate
                                : toggle,
                        icon: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 160),
                            transitionBuilder: (child, animation) =>
                                ScaleTransition(scale: animation, child: child),
                            child: Icon(icon,
                                key: ValueKey(icon), size: send ? 21 : 23)))));
          }),
    );
  }
}

/// Speech language is independent of the language of the navigation.
class VoiceToolbar extends StatelessWidget {
  const VoiceToolbar(this.loc, this.mic, this.busy, {super.key});
  final AppLocaleController loc;
  final Dictation mic;
  final bool busy;

  Future<void> _history(BuildContext context) async {
    final items = mic.history.reversed.toSet().toList();
    final text = await showModalBottomSheet<String>(
        context: context,
        backgroundColor: const Color(0xff111e40),
        showDragHandle: true,
        useSafeArea: true,
        builder: (context) => Column(mainAxisSize: MainAxisSize.min, children: [
              Text(loc.tr('voice_history'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      color: Colors.white)),
              Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(loc.tr('voice_restore'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xffacccff)))),
              Flexible(
                  child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: items.length,
                      separatorBuilder: (_, __) =>
                          const Divider(color: Colors.white12),
                      itemBuilder: (context, i) => ListTile(
                          leading: const Icon(Icons.graphic_eq_rounded,
                              color: Color(0xff8ab8ff)),
                          title: Text(items[i],
                              style: const TextStyle(color: Colors.white)),
                          trailing: const Icon(Icons.restore_rounded,
                              color: Colors.white70),
                          onTap: () => Navigator.pop(context, items[i]))))
            ]));
    if (context.mounted && text != null) mic.restore(text);
  }

  @override
  Widget build(BuildContext context) {
    final arabic = mic.arabic ?? loc.isArabic;
    return Row(children: [
      Expanded(
          child: FittedBox(
              alignment: AlignmentDirectional.centerStart,
              fit: BoxFit.scaleDown,
              child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                      color: const Color(0xff111e40),
                      borderRadius: BorderRadius.circular(22)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    for (final ar in [false, true])
                      Semantics(
                          selected: arabic == ar,
                          button: true,
                          child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: busy ? null : () => mic.selectLanguage(ar),
                              child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 13, vertical: 8),
                                  decoration: BoxDecoration(
                                      color: arabic == ar
                                          ? const Color(0xff304e83)
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(20)),
                                  child: Row(children: [
                                    if (arabic == ar)
                                      const Padding(
                                          padding: EdgeInsetsDirectional.only(
                                              end: 5),
                                          child: Icon(Icons.graphic_eq_rounded,
                                              size: 16,
                                              color: Color(0xffacccff))),
                                    Text(ar ? 'العربية' : 'English',
                                        style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                            color: arabic == ar
                                                ? Colors.white
                                                : const Color(0xffacccff))),
                                  ]))))
                  ])))),
      if (mic.history.isNotEmpty)
        IconButton(
            tooltip: loc.tr('voice_history'),
            onPressed: busy ? null : () => _history(context),
            icon: const Icon(Icons.history_rounded,
                color: Color(0xffacccff), size: 22)),
      IconButton(
          tooltip: loc.tr(mic.sound ? 'voice_mute' : 'voice_unmute'),
          onPressed: mic.toggleSound,
          icon: Icon(
              mic.sound ? Icons.volume_up_outlined : Icons.volume_off_outlined,
              color: const Color(0xffacccff),
              size: 21))
    ]);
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
                            child: Text(
                                tr(hint ??
                                    (mic.state == MicState.listening
                                        ? (mic.arabic == true
                                            ? 'voice_listen_ar'
                                            : 'voice_listen_en')
                                        : 'voice_${mic.state.name}')),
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
                                    textDirection: voiceDirection(value.text),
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
        : DateTime.now().difference(start).inSeconds.clamp(0, 120);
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
