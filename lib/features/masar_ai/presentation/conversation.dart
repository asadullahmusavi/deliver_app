import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import 'chat_controller.dart';

class Conversation extends StatelessWidget {
  const Conversation(this.chat, this.loc, this.scroll, this.clear, this.retry,
      {required this.talk, super.key});
  final ChatController chat;
  final AppLocaleController loc;
  final ScrollController scroll;
  final VoidCallback clear, retry;
  final VoidCallback? talk;

  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    final problem = chat.problem;
    return Column(children: [
      Row(children: [
        const SizedBox(width: 18),
        Expanded(
            child: Text(tr('ai_disclaimer'),
                style:
                    const TextStyle(color: Color(0xFFBBCDEF), fontSize: 12))),
        if (chat.configured)
          IconButton.filled(
              tooltip: "${tr('ai_talk')} · ${tr('live_auto')}",
              style: IconButton.styleFrom(
                  backgroundColor: PortalStyle.blue,
                  foregroundColor: Colors.white),
              onPressed: talk,
              icon: const Icon(Icons.graphic_eq_rounded)),
        IconButton(
            tooltip: tr('ai_reset'),
            onPressed: chat.busy ? null : clear,
            icon: const Icon(Icons.add_comment_outlined)),
      ]),
      Expanded(
          child: SingleChildScrollView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final turn in chat.turns) ...[
                      _Message(turn.question, user: true),
                      _Message(turn.answer),
                    ],
                    if (chat.pending != null)
                      _Message(chat.pending!, user: true),
                    if (chat.busy)
                      Semantics(
                          liveRegion: true,
                          child: Text(tr('ai_working'),
                              style:
                                  const TextStyle(color: Color(0xFFADC8FF)))),
                    if (problem != null)
                      Card(
                          color: const Color(0xFF17294C),
                          child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(tr('ai_${problem.name}'),
                                        style: const TextStyle(
                                            color: Colors.white)),
                                    TextButton.icon(
                                        onPressed: retry,
                                        style: TextButton.styleFrom(
                                            foregroundColor:
                                                const Color(0xFFA8CCFF)),
                                        icon: const Icon(Icons.refresh),
                                        label: Text(tr('retry')))
                                  ]))),
                  ]))),
    ]);
  }
}

class _Message extends StatelessWidget {
  const _Message(this.content, {this.user = false});
  final String content;
  final bool user;
  @override
  Widget build(BuildContext context) => Align(
      alignment: user
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
          constraints: const BoxConstraints(maxWidth: 560),
          margin: EdgeInsetsDirectional.only(
              start: user ? 36 : 0, end: user ? 0 : 24, bottom: 14),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
              color: user ? PortalStyle.blue : const Color(0xFF17294C),
              borderRadius: BorderRadius.circular(18)),
          child: SelectableText(content,
              textDirection: RegExp(r'^[^a-zA-Z\u0600-\u06FF]*[\u0600-\u06FF]')
                      .hasMatch(content)
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              style: const TextStyle(
                  color: Colors.white, height: 1.55, fontSize: 15))));
}
