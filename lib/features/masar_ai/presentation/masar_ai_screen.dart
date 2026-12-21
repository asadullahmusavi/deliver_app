import 'package:flutter/material.dart';
import '../../../core/config/env.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../shared/widgets/portal_brand.dart';
import '../../new_shipment/presentation/place_picker.dart';
import '../../../core/utils/load_state.dart';
import '../../../core/theme/app_theme.dart';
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
    final dock = MediaQuery.viewInsetsOf(context).bottom == 0;
    return Theme(
      data: AppTheme.assistant(),
      child: ListenableBuilder(
        listenable: drafts,
        builder: (context, _) => Column(children: [
          Expanded(child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Center(child: MasarOrb(size: 98)),
              const SizedBox(height: 20),
              Text(tr('ai_greeting'), textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(height: 14),
              Center(child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Text(tr(AppEnv.demo ? 'draft_demo' : 'draft_help'),
                    textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
              )),
              const SizedBox(height: 26),
              Text(tr('ai_examples_label')),
              for (final key in ['example_order', 'example_two', 'example_three'])
                Card(color: const Color(0xFF121A36), child: ListTile(
                  title: Text(tr(key), style: const TextStyle(fontSize: 13)),
                  onTap: drafts.busy ? null : () => input.text = tr(key),
                )),
              if (drafts.failed || drafts.data?.isEmpty == true)
                RequestFeedback(loc, retry: drafts.failed ? generate : null),
              if (drafts.data?.isNotEmpty == true) Text(tr('drafts')),
              for (final draft in drafts.data ?? const <String>[])
                Card(child: ListTile(title: SelectableText(draft))),
            ],
          )),
          Padding(
            padding: EdgeInsets.fromLTRB(8, 6, 8, dock ? 104 : 6),
            child: Row(children: [
              IconButton(
                tooltip: tr('location_link'),
                onPressed: drafts.busy ? null : () async {
                  final place = await showDialog<Place>(context: context,
                      builder: (_) => PlacePicker(loc, false));
                  if (mounted && place != null) input.text = '${input.text} ${place.name}'.trim();
                },
                icon: const Icon(Icons.location_on_outlined),
              ),
              Expanded(child: TextField(
                controller: input, readOnly: drafts.busy, maxLines: 2, minLines: 1,
                decoration: InputDecoration(
                  hintText: tr('ai_placeholder'), filled: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(26)),
                ),
              )),
              ValueListenableBuilder(
                valueListenable: input,
                builder: (context, value, _) => IconButton.filled(
                  tooltip: tr('ai_generate_btn'),
                  onPressed: drafts.busy || value.text.trim().isEmpty ? null : generate,
                  icon: drafts.busy ? const SizedBox.square(dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
