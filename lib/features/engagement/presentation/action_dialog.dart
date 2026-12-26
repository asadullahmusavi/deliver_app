import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';

class ActionDialog extends StatelessWidget {
  const ActionDialog(this.loc,
      {required this.title,
      required this.icon,
      required this.content,
      required this.action,
      required this.submit,
      super.key});
  final AppLocaleController loc;
  final String title, action;
  final IconData icon;
  final Widget content;
  final VoidCallback? submit;
  @override
  Widget build(BuildContext context) => Dialog(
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
                          child: Icon(icon, color: PortalStyle.gold)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Text(loc.tr(title),
                              style: const TextStyle(
                                  fontSize: 19, fontWeight: FontWeight.w900)))
                    ]),
                    const SizedBox(height: 12),
                    Text(loc.tr('local_preview'),
                        style: const TextStyle(
                            fontSize: 12, color: PortalStyle.muted)),
                    const SizedBox(height: 16),
                    content,
                    const SizedBox(height: 16),
                    Row(children: [
                      Expanded(
                          flex: 2,
                          child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 48),
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 6),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14))),
                              onPressed: () => Navigator.pop(context),
                              child: Text(loc.tr('later')))),
                      const SizedBox(width: 10),
                      Expanded(
                          flex: 3,
                          child: FilledButton(
                              style: FilledButton.styleFrom(
                                  backgroundColor: PortalStyle.ink,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6)),
                              onPressed: submit,
                              child: Text(loc.tr(action),
                                  textAlign: TextAlign.center)))
                    ])
                  ]))));
}
