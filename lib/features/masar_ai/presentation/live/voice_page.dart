import 'package:flutter/material.dart';

import '../../../../core/localization/app_locale_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/portal_style.dart';
import '../voice_controls.dart';
import 'voice_cloud.dart';
import 'voice_session.dart';

class VoicePage extends StatefulWidget {
  const VoicePage(this.loc, this.session, {super.key});
  final AppLocaleController loc;
  final VoiceSession session;
  @override
  State<VoicePage> createState() => _VoicePageState();
}

class _VoicePageState extends State<VoicePage> with WidgetsBindingObserver {
  VoiceSession get session => widget.session;
  bool captions = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    session.begin();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      session.pause();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    return PopScope<void>(
        onPopInvokedWithResult: (popped, _) {
          if (popped) session.end();
        },
        child: Theme(
            data: AppTheme.assistant(),
            child: Scaffold(
                backgroundColor: PortalStyle.night,
                body: DecoratedBox(
                    decoration: const BoxDecoration(
                        gradient: RadialGradient(
                            center: Alignment(0, -.26),
                            radius: .85,
                            colors: [
                          Color(0xff122c5f),
                          Color(0xff091634),
                          PortalStyle.night
                        ])),
                    child: SafeArea(
                        child: Center(
                            child: ConstrainedBox(
                                constraints:
                                    const BoxConstraints(maxWidth: 720),
                                child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 18),
                                    child: Column(children: [
                                      SizedBox(
                                          height: 66,
                                          child: Row(children: [
                                            const Icon(Icons.graphic_eq_rounded,
                                                color: Color(0xff91beff)),
                                            const SizedBox(width: 9),
                                            Expanded(
                                                child: Text(tr('ai_title'),
                                                    style: const TextStyle(
                                                        fontSize: 19,
                                                        fontWeight:
                                                            FontWeight.w800))),
                                            Text(
                                                session.arabic
                                                    ? 'العربية'
                                                    : 'English',
                                                style: const TextStyle(
                                                    color: Color(0xffaec3e9),
                                                    fontSize: 13)),
                                            const SizedBox(width: 8),
                                            IconButton(
                                                tooltip: tr(captions
                                                    ? 'live_hide'
                                                    : 'live_show'),
                                                onPressed: () => setState(
                                                    () => captions = !captions),
                                                icon: Icon(
                                                    captions
                                                        ? Icons
                                                            .closed_caption_rounded
                                                        : Icons
                                                            .closed_caption_off_outlined,
                                                    color: captions
                                                        ? Colors.white
                                                        : Colors.white54)),
                                          ])),
                                      Expanded(
                                          child: ListenableBuilder(
                                              listenable: Listenable.merge(
                                                  [session, session.chat]),
                                              builder: (context, _) => _Stage(
                                                  widget.loc,
                                                  session,
                                                  captions))),
                                    ])))))))));
  }
}

class _Stage extends StatelessWidget {
  const _Stage(this.loc, this.session, this.captions);
  final AppLocaleController loc;
  final VoiceSession session;
  final bool captions;

  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    final phase = session.phase;
    final speaking = phase == VoicePhase.speaking;
    final paused = phase == VoicePhase.paused;
    final listening = phase == VoicePhase.listening;
    final thinking = phase == VoicePhase.thinking || session.chat.busy;
    final primary = paused
        ? 'live_resume'
        : speaking
            ? 'live_interrupt'
            : 'live_pause';
    final canHear = !session.audioUnavailable;
    final status = phase == VoicePhase.finishing ? tr('voice_stopping') : tr('live_${phase.name}');
    final action = thinking
        ? null
        : paused || speaking
            ? session.listen
            : session.pause;
    final controls =
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Flexible(
          child: FilledButton.icon(
              style: FilledButton.styleFrom(
                  backgroundColor:
                      paused ? PortalStyle.blue : const Color(0xff1a315b),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(144, 58),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  side: const BorderSide(color: Color(0xff345282))),
              onPressed: action,
              icon: Icon(paused
                  ? Icons.mic_rounded
                  : speaking
                      ? Icons.front_hand_outlined
                      : Icons.mic_off_outlined),
              label: Text(tr(primary),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15)))),
      const SizedBox(width: 16),
      IconButton.filled(
          tooltip: tr('live_end'),
          style: IconButton.styleFrom(
              backgroundColor: const Color(0xffc53651),
              foregroundColor: Colors.white,
              minimumSize: const Size.square(58)),
          onPressed: () {
            session.end();
            Navigator.of(context).pop();
          },
          icon: const Icon(Icons.call_end_rounded, size: 26))
    ]);
    return LayoutBuilder(builder: (context, box) {
      final compact = box.maxHeight < 420;
      final extent = (box.maxHeight * .56).clamp(0.0, 420.0).toDouble();
      final cloud = GestureDetector(
          onTap: speaking
              ? session.listen
              : paused && !thinking
                  ? session.listen
                  : listening
                      ? session.finishTurn
                      : null,
          child: ExcludeSemantics(
              child: AspectRatio(aspectRatio: 1, child: VoiceCloud(session))));
      final detail = Column(children: [
        Semantics(
            liveRegion: true,
            child: Text(status,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: compact ? 19 : 24))),
        const SizedBox(height: 10),
        Expanded(
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: ValueListenableBuilder(
                    valueListenable: session.mic.input,
                    builder: (context, value, _) {
                      final words = listening ? value.text : session.caption;
                      final issue = session.problem ??
                          (!canHear ? 'live_no_audio' : null);
                      final visible = captions || !canHear || issue != null;
                      return Align(alignment: Alignment.topCenter, child: SingleChildScrollView(
                          key: ValueKey(phase == VoicePhase.speaking ? words : phase),
                          reverse: listening,
                          child: Column(children: [
                            if (issue != null)
                              Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Text(tr(issue),
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          color: Color(0xffffcc8a),
                                          height: 1.5))),
                            if (visible && words.isNotEmpty)
                              Text(words,
                                  textAlign: TextAlign.center,
                                  textDirection: voiceDirection(words),
                                  style: const TextStyle(
                                      color: Color(0xffd7e6ff),
                                      fontSize: 17,
                                      height: 1.55))
                            else if (listening)
                              Text(tr('live_auto'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: Color(0xffa7bde1),
                                      fontSize: 14,
                                      height: 1.5))
                          ])));
                    }))),
        const SizedBox(height: 12),
        controls,
        SizedBox(height: compact ? 8 : 30)
      ]);
      if (compact && box.maxWidth > 500) {
        return Row(children: [
          Expanded(flex: 4, child: Center(child: cloud)),
          Expanded(flex: 6, child: detail)
        ]);
      }
      return Column(children: [
        SizedBox(height: extent, child: Center(child: cloud)),
        Expanded(child: detail),
      ]);
    });
  }
}
