import 'package:flutter/material.dart';

import '../../../../core/localization/app_locale_controller.dart';
import '../../../../core/theme/portal_style.dart';
import '../../data/cloud_chat.dart';
import '../voice_controls.dart';
import 'voice_session.dart';

/// Editing always suspends recognition before the keyboard appears. Cancelling
/// the sheet keeps the captured words and leaves the microphone paused.
Future<void> editTranscript(
    BuildContext context, AppLocaleController loc, VoiceSession session) async {
  session.pause();
  final result = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: const Color(0xff122448),
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => _Editor(loc, session.draft),
  );
  if (result != null && context.mounted) await session.submit(result);
}

class _Editor extends StatefulWidget {
  const _Editor(this.loc, this.draft);
  final AppLocaleController loc;
  final String draft;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late final input = TextEditingController(text: widget.draft);

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
        child: SafeArea(
            top: false,
            child: ValueListenableBuilder(
                valueListenable: input,
                builder: (context, value, _) {
                  final text = value.text.trim();
                  final valid =
                      text.isNotEmpty && text.length <= CloudChat.maxInput;
                  return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(tr('live_edit'),
                            style: const TextStyle(
                                fontSize: 19, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 16),
                        TextField(
                            controller: input,
                            autofocus: true,
                            minLines: 2,
                            maxLines: 5,
                            textDirection: voiceDirection(value.text),
                            decoration: InputDecoration(
                                filled: true,
                                fillColor: PortalStyle.night,
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16)),
                                errorText: text.length > CloudChat.maxInput
                                    ? tr('voice_limit')
                                    : null)),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                            style: FilledButton.styleFrom(
                                backgroundColor: PortalStyle.blue,
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(50)),
                            onPressed: valid
                                ? () => Navigator.pop(context, text)
                                : null,
                            icon: const Icon(Icons.send_rounded),
                            label: Text(tr('ai_send')))
                      ]);
                })));
  }
}

class VoiceActions extends StatelessWidget {
  const VoiceActions(this.loc, this.session, {super.key});
  final AppLocaleController loc;
  final VoiceSession session;

  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    final paused = session.phase == VoicePhase.paused;
    final speaking = session.phase == VoicePhase.speaking;
    final ready = paused && session.draft.isNotEmpty;
    final waiting = paused && session.chat.busy;
    final label = ready
        ? 'live_send'
        : paused
            ? 'live_resume'
            : speaking
                ? 'live_interrupt'
                : 'live_pause';
    final primary = ready
        ? Icons.send_rounded
        : paused || speaking
            ? Icons.mic_rounded
            : Icons.pause_rounded;
    final blocked =
        waiting || (ready && session.draft.length > CloudChat.maxInput);
    void activate() {
      if (ready) {
        session.submit(session.draft);
      } else if (paused || speaking) {
        session.listen();
      } else {
        session.pause();
      }
    }

    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton.filled(
              tooltip: tr(ready ? 'live_again' : 'live_replay'),
              style: IconButton.styleFrom(
                  backgroundColor: const Color(0xff1a315b),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.square(54),
                  side: const BorderSide(color: Color(0xff354f78))),
              onPressed: waiting || session.chat.busy
                  ? null
                  : ready
                      ? session.listen
                      : session.lastReply.isEmpty
                          ? null
                          : session.replay,
              icon: Icon(ready ? Icons.mic_rounded : Icons.replay_rounded)),
          const SizedBox(width: 12),
          Flexible(
              child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                      backgroundColor: paused || speaking
                          ? Colors.white
                          : const Color(0xff2462da),
                      foregroundColor:
                          paused || speaking ? PortalStyle.ink : Colors.white,
                      minimumSize: const Size(148, 56),
                      padding: const EdgeInsets.symmetric(horizontal: 14)),
                  onPressed: blocked ? null : activate,
                  icon: Icon(primary),
                  label: Text(tr(label),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w800)))),
          const SizedBox(width: 12),
          IconButton.filled(
              tooltip: tr('live_end'),
              style: IconButton.styleFrom(
                  backgroundColor: const Color(0xffd03953),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.square(54)),
              onPressed: () {
                session.end();
                Navigator.pop(context);
              },
              icon: const Icon(Icons.call_end_rounded, size: 26)),
        ]));
  }
}
