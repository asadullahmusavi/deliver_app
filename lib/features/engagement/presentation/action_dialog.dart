import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';

/// Keep entered values and allow retry when an action fails.
class ActionDialog extends StatefulWidget {
  const ActionDialog(this.loc,
      {required this.title,
      required this.icon,
      required this.content,
      required this.action,
      required this.submit,
      required this.preview,
      super.key});
  final AppLocaleController loc;
  final String title, action;
  final IconData icon;
  final Widget content;
  final Future<void> Function()? submit;
  final bool preview;

  @override
  State<ActionDialog> createState() => _ActionDialogState();
}

class _ActionDialogState extends State<ActionDialog> {
  bool busy = false;
  bool failed = false;

  Future<void> submit() async {
    final action = widget.submit;
    if (action == null || busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      failed = false;
    });
    try {
      await action();
    } on Exception {
      failed = true;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    return PopScope(
      canPop: !busy,
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                        gradient: PortalStyle.navy,
                        borderRadius: BorderRadius.circular(14)),
                    child: Icon(widget.icon, color: PortalStyle.gold),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(tr(widget.title),
                        style: const TextStyle(
                            fontSize: 19, fontWeight: FontWeight.w900)),
                  ),
                ]),
                if (widget.preview) ...[
                  const SizedBox(height: 12),
                  Text(tr('local_preview'),
                      style: const TextStyle(
                          fontSize: 12, color: PortalStyle.muted)),
                ],
                const SizedBox(height: 16),
                AbsorbPointer(
                  absorbing: busy,
                  child: ExcludeFocus(excluding: busy, child: widget.content),
                ),
                if (failed) ...[
                  const SizedBox(height: 12),
                  Semantics(
                    liveRegion: true,
                    child: Text(tr('action_unconfirmed'),
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error)),
                  ),
                ],
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(
                    flex: 2,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14))),
                      onPressed: busy ? null : () => Navigator.pop(context),
                      child: Text(tr('later')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: PortalStyle.ink,
                          padding: const EdgeInsets.symmetric(horizontal: 6)),
                      onPressed: busy || widget.submit == null ? null : submit,
                      child: Text(tr(busy ? 'loading' : widget.action),
                          textAlign: TextAlign.center),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
