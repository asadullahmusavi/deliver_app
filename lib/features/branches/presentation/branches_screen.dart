import 'package:flutter/material.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/app_palette.dart';
import '../../../shared/widgets/masar_widgets.dart';
import 'branches_controller.dart';

class BranchesScreen extends StatefulWidget {
  const BranchesScreen({
    required this.controller,
    required this.localeController,
    super.key,
  });

  final BranchesController controller;
  final AppLocaleController localeController;

  @override
  State<BranchesScreen> createState() => _BranchesScreenState();
}

class _BranchesScreenState extends State<BranchesScreen> {
  @override
  void initState() {
    super.initState();
    widget.controller.load();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocaleController loc = widget.localeController;
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (BuildContext context, Widget? _) {
        final String q = widget.controller.query.trim().toLowerCase();
        final List<String> items = widget.controller.branches
            .where((String b) => q.isEmpty || b.toLowerCase().contains(q))
            .toList();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    onChanged: widget.controller.setQuery,
                    decoration: InputDecoration(
                      hintText: loc.tr('search_branches'),
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: AppPalette.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppPalette.line),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                DemoBadge(label: loc.tr('demo_tag')),
              ],
            ),
            const SizedBox(height: 12),
            ...List.generate(items.length, (int i) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppPalette.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppPalette.line),
                ),
                child: Row(
                  children: <Widget>[
                    CompanyAvatar(companyIndex: i, size: 40, square: true),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        items[i],
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppPalette.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        );
      },
    );
  }
}