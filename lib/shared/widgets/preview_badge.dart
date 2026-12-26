import 'package:flutter/material.dart';

import '../../core/localization/app_locale_controller.dart';

/// Marks only the nearby sample content when a page also shows account data.
class PreviewBadge extends StatelessWidget {
  const PreviewBadge(this.loc, {this.compact = false, super.key});

  final AppLocaleController loc;
  final bool compact;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF2D9),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          loc.tr(compact ? 'demo_tag' : 'demo_badge'),
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: Color(0xFF924B00),
          ),
        ),
      );
}
