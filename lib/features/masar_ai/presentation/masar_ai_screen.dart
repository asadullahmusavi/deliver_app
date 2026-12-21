import 'package:flutter/material.dart';
import '../../../core/config/env.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/load_state.dart';
import '../../../shared/widgets/request_feedback.dart';
import '../data/ai_composer_repository.dart';

class MasarAiScreen extends StatefulWidget {
  const MasarAiScreen({required this.repository, required this.loc, super.key});
  final AiComposerRepository repository;
  final AppLocaleController loc;

  @override
  State<MasarAiScreen> createState() => _MasarAiScreenState();
}

class _MasarAiScreenState extends State<MasarAiScreen> {
  final input = TextEditingController();
  final drafts = LoadState<List<String>>();

  @override
  void dispose() {
    drafts.dispose();
    input.dispose();
    super.dispose();
  }

  void generate() {
    final prompt = input.text.trim();
    if (prompt.isEmpty || drafts.busy) return;
    FocusScope.of(context).unfocus();
    drafts.run(() => widget.repository.composeOrders(prompt));
  }

  @override
  Widget build(BuildContext context) {
    final loc = widget.loc;
    final tr = loc.tr;
    return ListenableBuilder(
      listenable: drafts,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [AppColors.navyDeep, Color(0xFF46399B)],
              ),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.auto_awesome, color: Color(0xFFABDAFF), size: 32),
              const SizedBox(height: 18),
              Text(tr('ai_greeting'), style: const TextStyle(
                fontSize: 23, color: Colors.white, fontWeight: FontWeight.w800,
              )),
              const SizedBox(height: 8),
              Text(tr(AppEnv.demo ? 'draft_demo' : 'draft_help'),
                  style: const TextStyle(color: Colors.white)),
            ]),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: input,
            readOnly: drafts.busy,
            minLines: 3,
            maxLines: 7,
            decoration: InputDecoration(hintText: tr('ai_placeholder')),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              icon: const Icon(Icons.edit_note),
              onPressed: drafts.busy ? null : () => input.text = tr('example_order'),
              label: Text(tr('try_example')),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: input,
            builder: (context, value, _) => FilledButton.icon(
              onPressed: drafts.busy || value.text.trim().isEmpty ? null : generate,
              icon: const Icon(Icons.auto_awesome),
              label: Text(tr(drafts.busy ? 'loading' : 'ai_generate_btn')),
            ),
          ),
          const SizedBox(height: 16),
          if (drafts.failed || drafts.data?.isEmpty == true)
            RequestFeedback(loc, retry: drafts.failed ? generate : null),
          if (drafts.data?.isNotEmpty == true)
            Text(tr('drafts'), style: Theme.of(context).textTheme.titleLarge),
          for (final draft in drafts.data ?? const <String>[])
            Card(child: ListTile(
              leading: const Icon(Icons.description_outlined),
              title: SelectableText(draft),
            )),
        ],
      ),
    );
  }
}
