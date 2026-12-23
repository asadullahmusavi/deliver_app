import 'package:flutter/material.dart';

import '../../../../core/localization/app_locale_controller.dart';
import '../voice_controls.dart';
import 'voice_actions.dart';
import 'voice_session.dart';

class VoiceCaptions extends StatelessWidget {
  const VoiceCaptions(this.loc, this.session, this.visible, {super.key});
  final AppLocaleController loc;
  final VoiceSession session;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    final phase = session.phase;
    final listening = phase == VoicePhase.listening;
    final paused = phase == VoicePhase.paused;
    final review = paused && session.draft.isNotEmpty;
    final status = tr(phase == VoicePhase.finishing
        ? 'voice_stopping'
        : review
            ? 'live_review_title'
            : 'live_${phase.name}');
    final motion = !MediaQuery.disableAnimationsOf(context);
    return ValueListenableBuilder(
        valueListenable: session.mic.input,
        builder: (context, value, _) {
          final text = listening || phase == VoicePhase.finishing
              ? value.text
              : review
                  ? session.draft
                  : session.caption;
          final editable = (listening && text.isNotEmpty) || review;
          final issue = session.problem ??
              (paused && session.audioUnavailable ? 'live_no_audio' : null);
          final hint = paused
              ? 'live_ready'
              : session.reviewFirst
                  ? 'live_review_hint'
                  : 'live_auto';
          final showText = (visible || review || session.audioUnavailable) &&
              text.isNotEmpty;
          final last = listening &&
              text.isEmpty &&
              visible &&
              session.chat.turns.isNotEmpty &&
              session.lastReply.isNotEmpty;
          return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: SingleChildScrollView(
                      reverse: listening && text.isNotEmpty,
                      child: Column(children: [
                        AnimatedSwitcher(
                            duration: Duration(milliseconds: motion ? 190 : 0),
                            child: Row(
                                key: ValueKey(status),
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (listening) ...[
                                    _Meter(session),
                                    const SizedBox(width: 10)
                                  ] else if (phase == VoicePhase.thinking) ...[
                                    const SizedBox.square(
                                        dimension: 18,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Color(0xff91bcff))),
                                    const SizedBox(width: 10)
                                  ],
                                  Flexible(
                                      child: Semantics(
                                          liveRegion: true,
                                          child: Text(status,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 21,
                                                  color: Colors.white)))),
                                ])),
                        const SizedBox(height: 10),
                        if (issue != null)
                          Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(tr(issue),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: Color(0xffffcc8a), height: 1.55))),
                        if (last)
                          Text(session.lastReply,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              textDirection: voiceDirection(session.lastReply),
                              style: const TextStyle(
                                  fontSize: 16,
                                  height: 1.45,
                                  color: Color(0xffccdefb))),
                        if (showText)
                          Text(text,
                              textAlign: TextAlign.center,
                              textDirection: voiceDirection(text),
                              style: const TextStyle(
                                  fontSize: 18,
                                  height: 1.55,
                                  color: Color(0xffe2ebff)))
                        else if ((listening || paused) && issue == null)
                          Padding(
                              padding: EdgeInsets.only(top: last ? 10 : 0),
                              child: Text(tr(hint),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: Color(0xffa7bde1),
                                      fontSize: 14,
                                      height: 1.5))),
                        if (editable)
                          Wrap(alignment: WrapAlignment.center, children: [
                            TextButton.icon(
                                style: TextButton.styleFrom(
                                    foregroundColor: const Color(0xff96c7ff)),
                                onPressed: () =>
                                    editTranscript(context, loc, session),
                                icon: const Icon(Icons.edit_outlined, size: 17),
                                label: Text(tr('live_edit'))),
                            if (review)
                              IconButton(
                                  tooltip: tr('live_discard'),
                                  onPressed: session.clearDraft,
                                  icon: const Icon(Icons.delete_outline_rounded,
                                      size: 20))
                          ])
                      ]))));
        });
  }
}

/// Use measured input levels so a silent mic looks different from active speech.
class _Meter extends StatelessWidget {
  const _Meter(this.session);
  final VoiceSession session;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return SizedBox(
        height: 26,
        child: ValueListenableBuilder(
            valueListenable: session.mic.levels,
            builder: (context, levels, _) =>
                Row(mainAxisSize: MainAxisSize.min, children: [
                  for (var i = 5; i > 0; i--)
                    AnimatedContainer(
                        duration: Duration(milliseconds: reduce ? 0 : 85),
                        width: 3.5,
                        margin: const EdgeInsets.symmetric(horizontal: 1.6),
                        height: levels.length < i || reduce
                            ? 5
                            : 5 +
                                levels[levels.length - i]
                                        .clamp(0.0, 1.0)
                                        .toDouble() *
                                    20,
                        decoration: BoxDecoration(
                            color: const Color(0xff82caff),
                            borderRadius: BorderRadius.circular(4)))
                ])));
  }
}
