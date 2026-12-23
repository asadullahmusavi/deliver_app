import 'package:flutter/material.dart';

import '../../../../core/localization/app_locale_controller.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/portal_style.dart';
import 'voice_actions.dart';
import 'voice_captions.dart';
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
    const background = BoxDecoration(
        gradient: RadialGradient(
            center: Alignment(0, -.26),
            radius: .85,
            colors: [Color(0xff122c5f), Color(0xff091634), PortalStyle.night]));
    final content = Column(children: [
      ListenableBuilder(
          listenable: Listenable.merge([session, session.chat]),
          builder: (context, _) => _header()),
      Expanded(
          child: ListenableBuilder(
              listenable: Listenable.merge([session, session.chat]),
              builder: (context, _) => _Stage(widget.loc, session, captions))),
    ]);
    return PopScope<void>(
        onPopInvokedWithResult: (popped, _) {
          if (popped) session.end();
        },
        child: Theme(
            data: AppTheme.assistant(),
            child: Scaffold(
                backgroundColor: PortalStyle.night,
                body: DecoratedBox(
                    decoration: background,
                    child: SafeArea(
                        child: Center(
                            child: Container(
                                constraints:
                                    const BoxConstraints(maxWidth: 720),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 18),
                                child: content)))))));
  }

  Widget _header() {
    final tr = widget.loc.tr;
    return SizedBox(
        height: 66,
        child: Row(children: [
          const Icon(Icons.graphic_eq_rounded, color: Color(0xff91beff)),
          const SizedBox(width: 9),
          Expanded(
              child: Text(tr('ai_title'),
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w800))),
          Tooltip(
              message: tr('live_language'),
              child: TextButton.icon(
                  onPressed: session.chat.busy ? null : session.changeLanguage,
                  style: TextButton.styleFrom(
                      foregroundColor: const Color(0xffc8ddff),
                      backgroundColor: const Color(0x201b69f4)),
                  icon: const Icon(Icons.translate_rounded, size: 17),
                  label: Text(session.arabic ? 'العربية' : 'English'))),
          const SizedBox(width: 8),
          IconButton(
              tooltip: tr(captions ? 'live_hide' : 'live_show'),
              onPressed: () => setState(() => captions = !captions),
              icon: Icon(
                  captions
                      ? Icons.closed_caption_rounded
                      : Icons.closed_caption_off_outlined,
                  color: captions ? Colors.white : Colors.white54)),
        ]));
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
    final compact = MediaQuery.sizeOf(context).height < 540;
    final cloud = GestureDetector(
        onTap: speaking || paused && !thinking
            ? session.listen
            : listening
                ? session.finishTurn
                : null,
        child: ExcludeSemantics(
            child: AspectRatio(aspectRatio: 1, child: VoiceCloud(session))));
    final selector = Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
            color: const Color(0xff0c1b3c),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xff243b64))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          for (final review in [false, true])
            Flexible(
                child: Semantics(
                    selected: review == session.reviewFirst,
                    child: TextButton.icon(
                        style: TextButton.styleFrom(
                            minimumSize: const Size(116, 42),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            backgroundColor: review == session.reviewFirst
                                ? const Color(0xff285ca9)
                                : Colors.transparent,
                            foregroundColor: review == session.reviewFirst
                                ? Colors.white
                                : const Color(0xffadbfdf)),
                        onPressed: () {
                          if (review != session.reviewFirst) {
                            session.toggleReview();
                          }
                        },
                        icon: Icon(
                            review
                                ? Icons.edit_note_rounded
                                : Icons.bolt_rounded,
                            size: 18),
                        label: Text(
                            tr(review ? 'live_review' : 'live_handsfree'),
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700)))))
        ]));
    final detail = VoiceCaptions(loc, session, captions);
    final actions = VoiceActions(loc, session);
    return LayoutBuilder(builder: (context, box) {
      if (compact && box.maxWidth >= 504) {
        return Row(children: [
          Expanded(flex: 4, child: Center(child: cloud)),
          Expanded(
              flex: 6,
              child: Column(children: [
                selector,
                const SizedBox(height: 10),
                Expanded(child: detail),
                actions
              ])),
        ]);
      }
      final extent = (box.maxHeight * .48).clamp(0.0, 388.0).toDouble();
      return Column(children: [
        selector,
        if (box.maxHeight > 320)
          SizedBox(height: extent, child: Center(child: cloud)),
        Expanded(child: detail),
        actions,
        if (!compact) const SizedBox(height: 10),
      ]);
    });
  }
}
