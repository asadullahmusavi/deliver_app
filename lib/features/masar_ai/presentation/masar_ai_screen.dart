import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/config/env.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/portal_style.dart';
import '../../../core/utils/load_state.dart';
import '../../../shared/widgets/portal_brand.dart';
import '../../../shared/widgets/request_feedback.dart';
import '../../../core/network/live_scope.dart';
import '../../new_shipment/presentation/merchant_orders.dart';
import '../../new_shipment/presentation/place_picker.dart';
import '../data/ai_composer_repository.dart';
import '../data/cloud_chat.dart';
import 'chat_controller.dart';
import 'conversation.dart';
import 'dictation.dart';
import 'live/speech_output.dart';
import 'live/voice_page.dart';
import 'live/voice_session.dart';
import 'voice_controls.dart';
import 'voice_input.dart' if (dart.library.js_interop) 'voice_input_web.dart';

class MasarAiScreen extends StatefulWidget {
  const MasarAiScreen({
    required this.repository,
    required this.loc,
    this.createVoice = platformVoiceInput,
    this.createChat = CloudChat.new,
    super.key,
  });
  final VoiceInput Function() createVoice;
  final ChatApi Function() createChat;
  final AiComposerRepository repository;
  final AppLocaleController loc;

  @override
  State<MasarAiScreen> createState() => _MasarAiScreenState();
}

class _MasarAiScreenState extends State<MasarAiScreen>
    with WidgetsBindingObserver {
  final scroll = ScrollController();
  final input = TextEditingController();
  late final chat = AppEnv.useChat ? ChatController(widget.createChat()) : null;
  final drafts = LoadState<List<String>>();

  late bool _uiArabic;
  bool _reviewFirst = false;
  late final mic = Dictation(input, widget.createVoice());
  late final changes = Listenable.merge([chat ?? drafts, mic]);

  @override
  void initState() {
    super.initState();
    _uiArabic = widget.loc.isArabic;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The shell retains inactive tabs. Release the microphone when leaving AI.
    if (!TickerMode.of(context) || ModalRoute.isCurrentOf(context) == false) {
      mic.cancel();
    }
  }

  @override
  void didUpdateWidget(covariant MasarAiScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_uiArabic != widget.loc.isArabic) {
      _uiArabic = widget.loc.isArabic;
      mic.cancel();
      mic.selectLanguage(_uiArabic);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      mic.cancel();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    mic.dispose();
    scroll.dispose();
    chat?.dispose();
    drafts.dispose();
    input.dispose();
    super.dispose();
  }

  void sendExample(String key) {
    if (input.text.trim().isNotEmpty ||
        mic.active ||
        drafts.busy ||
        chat?.busy == true) {
      return;
    }
    input.text = widget.loc.tr(key);
    generate();
  }

  Future<void> generate() async {
    if (mic.active) return;
    final prompt = input.text.trim();
    if (prompt.length > CloudChat.maxInput) return;
    final assistant = chat;
    if (prompt.isEmpty || drafts.busy || assistant?.busy == true) return;
    FocusScope.of(context).unfocus();
    mic.cue('send');
    if (assistant == null) {
      await drafts.run(() => widget.repository.composeOrders(prompt));
    } else {
      final original = input.value;
      input.clear();
      final arabic = RegExp('[ء-ي]').hasMatch(prompt) ||
          (!RegExp('[a-zA-Z]').hasMatch(prompt) &&
              (mic.arabic ?? widget.loc.isArabic));
      final response = assistant.send(prompt, arabic: arabic);
      scrollToEnd();
      await response;
      if (mounted && assistant.problem != null) input.value = original;
    }
    scrollToEnd();
  }

  Future<void> retryMessage() async {
    final assistant = chat;
    if (assistant == null || mic.active || assistant.problem == null) return;
    // A spoken turn can fail while an unrelated draft is still in the composer.
    final original = input.value;
    final clearDraft = original.text.trim() == assistant.pending;
    if (clearDraft) input.clear();
    await assistant.retry();
    if (!mounted) return;
    if (clearDraft && assistant.problem != null) input.value = original;
    scrollToEnd();
  }

  Future<void> openVoice() async {
    final assistant = chat;
    if (assistant == null ||
        !assistant.configured ||
        assistant.busy ||
        mic.active) {
      return;
    }
    FocusScope.of(context).unfocus();
    final session = VoiceSession(
      chat: assistant,
      voice: widget.createVoice(),
      arabic: mic.arabic ?? widget.loc.isArabic,
      speaker: SpeechOutput(),
    )..reviewFirst = _reviewFirst;
    await Navigator.of(context).push<void>(MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => VoicePage(widget.loc, session)));
    if (!mounted) return;
    // Interrupted speech is still recoverable without overwriting a typed draft.
    _reviewFirst = session.reviewFirst;
    mic.history.addAll(session.mic.history);
    mic.selectLanguage(session.arabic);
    if (assistant.problem != null && input.text.isEmpty) {
      input.text = assistant.pending ?? '';
    }
    if (assistant.turns.isNotEmpty || assistant.pending != null) scrollToEnd();
  }

  Future<void> confirmNewChat() async {
    final assistant = chat;
    if (assistant == null || assistant.busy || mic.active) return;
    final tr = widget.loc.tr;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: Text(tr('ai_reset_title')),
        content: Text(tr('ai_reset_detail')),
        actions: [
          TextButton(
              autofocus: true,
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(tr('ai_keep_chat'))),
          FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(dialog).colorScheme.error),
              child: Text(tr('ai_clear_chat'))),
        ],
      ),
    );
    if (!mounted || confirmed != true || assistant.busy || mic.active) return;
    mic.reset();
    assistant.clear();
  }

  void scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && scroll.hasClients) {
        scroll.animateTo(scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 230), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = widget.loc;
    final tr = loc.tr;
    final assistant = chat;
    final compact = MediaQuery.sizeOf(context).height < 820;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Theme(
      data: AppTheme.assistant(),
      child: DecoratedBox(
        decoration: const BoxDecoration(
            gradient: RadialGradient(
          center: Alignment(0, -.76),
          radius: .88,
          colors: [Color(0xFF152D64), PortalStyle.night],
        )),
        child: Center(
            child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListenableBuilder(
            listenable: changes,
            builder: (context, _) => Column(children: [
              if (assistant != null &&
                  (assistant.pending != null || assistant.turns.isNotEmpty))
                Expanded(
                    child: Conversation(assistant, loc, scroll,
                        mic.active ? null : confirmNewChat, retryMessage))
              else
                Expanded(
                    child: ListView(
                  controller: scroll,
                  padding: EdgeInsets.fromLTRB(18, compact ? 14 : 24, 18, 12),
                  children: [
                    Center(
                        child: ValueListenableBuilder(
                            valueListenable: mic.levels,
                            child: MasarOrb(size: compact ? 74 : 90),
                            builder: (context, levels, orb) => AnimatedScale(
                                scale: mic.active &&
                                        levels.isNotEmpty &&
                                        !MediaQuery.disableAnimationsOf(context)
                                    ? 1 + levels.last * .13
                                    : 1,
                                duration: const Duration(milliseconds: 120),
                                curve: Curves.easeOut,
                                child: orb))),
                    SizedBox(height: compact ? 14 : 22),
                    Text(tr('ai_greeting'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 24,
                            height: 1.32,
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -.35)),
                    const SizedBox(height: 12),
                    Center(
                        child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: Text(
                                tr(mic.active
                                    ? 'voice_review'
                                    : assistant?.configured == true
                                        ? 'live_intro'
                                        : 'ai_intro'),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: Color(0xFFC3CFE8),
                                    height: 1.6,
                                    fontSize: 14)))),
                    Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(tr('ai_context'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 12, color: Color(0xFFAABCDD)))),
                    if (!mic.active)
                      ValueListenableBuilder(
                        valueListenable: input,
                        builder: (_, value, child) => value.text.trim().isEmpty
                            ? child!
                            : const SizedBox.shrink(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 26),
                            Text(tr('ai_examples_label'),
                                style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            for (final key in [
                              'example_order',
                              'example_two',
                              'example_three'
                            ])
                              Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  child: Material(
                                    color: const Color(0xFF111E40),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(17),
                                        side: const BorderSide(
                                            color: Color(0xFF243354))),
                                    clipBehavior: Clip.antiAlias,
                                    child: ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 14),
                                      leading: Icon(
                                          key == 'example_order'
                                              ? Icons.inventory_2_outlined
                                              : key == 'example_two'
                                                  ? Icons
                                                      .local_shipping_outlined
                                                  : Icons.route_outlined,
                                          color: const Color(0xFF8AB8FF),
                                          size: 20),
                                      title: Text(tr(key),
                                          style: const TextStyle(
                                              fontSize: 14,
                                              color: Colors.white)),
                                      trailing: const Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 17,
                                          color: Colors.white54),
                                      onTap: () => sendExample(key),
                                    ),
                                  )),
                          ],
                        ),
                      ),
                    if (drafts.failed || drafts.data?.isEmpty == true)
                      RequestFeedback(loc,
                          retry: drafts.failed ? generate : null),
                    if (drafts.data?.isNotEmpty == true)
                      Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(tr('drafts'),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800))),
                    for (final draft in drafts.data ?? const <String>[])
                      Card(
                          color: const Color(0xFF1B3265),
                          child: ListTile(
                              title: SelectableText(draft,
                                  style:
                                      const TextStyle(color: Colors.white)))),
                  ],
                )),
              Padding(
                padding: EdgeInsets.fromLTRB(14, 8, 14, keyboard ? 8 : 12),
                child: _Composer(
                    loc, input, mic, assistant?.busy ?? drafts.busy, generate,
                    talk: assistant?.configured == true ? openVoice : null),
              ),
            ]),
          ),
        )),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer(this.loc, this.input, this.mic, this.busy, this.generate,
      {required this.talk});
  final VoidCallback? talk;
  final AppLocaleController loc;
  final TextEditingController input;
  final Dictation mic;
  final bool busy;
  final VoidCallback generate;

  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    final locked = busy || mic.active;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      AnimatedSize(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          alignment: Alignment.bottomCenter,
          child: mic.active
              ? VoicePreview(loc, mic)
              : ValueListenableBuilder(
                  valueListenable: input,
                  builder: (context, value, _) {
                    final length = value.text.trim().length;
                    final status = length > CloudChat.maxInput
                        ? 'voice_limit'
                        : mic.problem;
                    if (length > CloudChat.maxInput ||
                        (status == null && length > 0)) {
                      final over = length > CloudChat.maxInput;
                      return Semantics(
                          liveRegion: over,
                          child: Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                  [
                                    if (over)
                                      tr('voice_limit')
                                    else if (!busy &&
                                        MediaQuery.viewInsetsOf(context)
                                                .bottom ==
                                            0)
                                      tr('voice_more'),
                                    '$length/${CloudChat.maxInput}',
                                  ].join('  '),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: over
                                          ? const Color(0xffffcc8a)
                                          : const Color(0xffacccff),
                                      fontSize: 12))));
                    }
                    if (status == null) return const SizedBox.shrink();
                    return Semantics(
                        liveRegion: true,
                        child: Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(tr(status),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: Color(0xffffcc8a), fontSize: 13))));
                  })),
      if (!mic.active && MediaQuery.viewInsetsOf(context).bottom == 0)
        Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: VoiceToolbar(loc, mic, busy)),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(
            child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                constraints: const BoxConstraints(minHeight: 54),
                padding: const EdgeInsetsDirectional.only(start: 2, end: 4),
                decoration: BoxDecoration(
                    color: const Color(0xFF152344),
                    border: Border.all(
                        color: mic.active
                            ? const Color(0xFF74B4FF)
                            : const Color(0xFF364872)),
                    borderRadius: BorderRadius.circular(27)),
                child: Row(children: [
                  if (mic.active) ...[
                    IconButton(
                        tooltip: tr('voice_discard'),
                        onPressed: mic.discard,
                        icon: const Icon(Icons.delete_outline_rounded,
                            color: Color(0xffacccff))),
                    Expanded(child: VoiceMeter(mic))
                  ] else ...[
                    if (LiveScope.maybeOf(context) case final client?)
                      IconButton(
                        tooltip: loc.isArabic
                            ? 'إرفاق طلبات Excel أو PDF'
                            : 'Attach Excel or PDF orders',
                        icon: const Icon(Icons.attach_file_rounded, color: Color(0xFFACCCFF)),
                        onPressed: locked ? null : () {
                          FocusScope.of(context).unfocus();
                          openMerchantOrders(context, client, loc);
                        },
                      ),
                    IconButton(
                      tooltip: loc.tr('search_by_name'),
                      icon: const Icon(Icons.place_outlined,
                          color: Color(0xFFACCCFF)),
                      onPressed: locked
                          ? null
                          : () async {
                              final place = await Navigator.push<Place>(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) => PlacePicker(loc, false)));
                              if (context.mounted && place != null) {
                                input.text =
                                    '${input.text} ${place.name}'.trim();
                              }
                            },
                    ),
                    Expanded(
                        child: ValueListenableBuilder(
                            valueListenable: input,
                            builder: (context, value, _) => TextField(
                                  textDirection: voiceDirection(value.text),
                                  controller: input,
                                  readOnly: locked,
                                  maxLength: CloudChat.maxInput,
                                  maxLengthEnforcement:
                                      MaxLengthEnforcement.none,
                                  buildCounter: (context,
                                          {required currentLength,
                                          required isFocused,
                                          required maxLength}) =>
                                      null,
                                  textInputAction: TextInputAction.send,
                                  onSubmitted: (_) => generate(),
                                  maxLines: 4,
                                  minLines: 1,
                                  style: const TextStyle(color: Colors.white),
                                  decoration: InputDecoration.collapsed(
                                      hintText: loc.tr('ai_placeholder'),
                                      hintStyle: const TextStyle(
                                          color: Color(0xFFADBCD9))),
                                ))),
                  ],
                  VoiceButton(loc, mic, busy, generate),
                ]))),
        if (talk != null && !mic.active) ...[
          const SizedBox(width: 8),
          TalkButton(loc, busy ? null : talk),
        ]
      ]),
    ]);
  }
}
