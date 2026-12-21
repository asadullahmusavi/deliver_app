import 'package:flutter/material.dart';
import '../core/config/env.dart';
import '../core/localization/app_locale_controller.dart';
import '../core/network/api_client.dart';
import '../features/branches/data/branches_repository_impl.dart';
import '../features/branches/presentation/branches_screen.dart';
import '../features/masar_ai/data/ai_composer_repository.dart';
import '../features/masar_ai/presentation/masar_ai_screen.dart';
import '../features/new_shipment/presentation/new_shipment_screen.dart';
import '../features/shipments/data/shipments_api.dart';
import '../features/shipments/data/shipments_repository_impl.dart';
import '../features/shipments/presentation/shipments_screen.dart';
import '../shared/widgets/language_toggle_button.dart';

class AppShell extends StatefulWidget {
  const AppShell({required this.client, required this.loc, required this.logout, super.key});
  final ApiClient client;
  final AppLocaleController loc;
  final Future<bool> Function() logout;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;
  final visited = {0};
  late final shipments = ShipmentsRepositoryImpl(ShipmentsApi(widget.client));
  late final branches = BranchesRepositoryImpl(widget.client);
  late final ai = AiComposerRepository(widget.client);

  void select(int value) => setState(() {
    visited.add(value);
    index = value;
  });

  @override
  Widget build(BuildContext context) {
    final loc = widget.loc;
    final pages = [
      ShipmentsScreen(repository: shipments, loc: loc, onNew: () => select(1)),
      NewShipmentScreen(client: widget.client, loc: loc, branches: branches),
      MasarAiScreen(repository: ai, loc: loc),
      BranchesScreen(repository: branches, loc: loc),
    ];
    final destinations = <Widget>[
      NavigationDestination(icon: const Icon(Icons.inventory_2_outlined), label: loc.tr('nav_shipments')),
      NavigationDestination(icon: const Icon(Icons.add_box_outlined), label: loc.tr('nav_new_shipment')),
      NavigationDestination(icon: const Icon(Icons.auto_awesome_outlined), label: loc.tr('nav_masar_ai')),
      NavigationDestination(icon: const Icon(Icons.storefront_outlined), label: loc.tr('nav_branches')),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.tr('app_name')),
        actions: [
          if (AppEnv.demo) Chip(label: Text(loc.tr('demo_tag'))),
          const SizedBox(width: 8),
          LanguageToggleButton(localeController: loc),
          if (!AppEnv.demo)
            IconButton(
              tooltip: loc.tr('logout'),
              icon: const Icon(Icons.logout),
              onPressed: () async {
                if (await widget.logout()) return;
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(loc.tr('logout_failed'))),
                );
              },
            ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: IndexedStack(
              index: index,
              children: [
                for (int i = 0; i < pages.length; i++)
                  TickerMode(enabled: index == i,
                      child: visited.contains(i) ? pages[i] : const SizedBox.shrink()),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        onDestinationSelected: select,
        destinations: destinations,
      ),
    );
  }
}
