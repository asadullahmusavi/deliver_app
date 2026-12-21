import 'floating_dock.dart';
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
    final dark = index == 1;
    final pages = [
      NewShipmentScreen(client: widget.client, loc: loc, branches: branches,
          shipments: shipments),
      MasarAiScreen(repository: ai, loc: loc),
      ShipmentsScreen(repository: shipments, loc: loc, onNew: () => select(0)),
    ];
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      backgroundColor: dark ? const Color(0xFF050B21) : const Color(0xFFF3F5FC),
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Row(children: [
              Expanded(child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  dark ? loc.tr('ai_title') : "${loc.tr('app_name')}  │  ${loc.tr('sub_brand')}",
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900,
                      color: dark ? Colors.white : const Color(0xFF101F49)),
                ),
              )),
              if (AppEnv.demo)
                Padding(padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(loc.tr('demo_tag'), style: TextStyle(
                      fontSize: 11, color: dark ? Colors.orangeAccent : const Color(0xFFA05B04)))),
              if (dark)
                TextButton(onPressed: loc.toggleLocale,
                    child: Text(loc.isArabic ? 'EN' : 'ع', style: const TextStyle(color: Colors.white)))
              else
                LanguageToggleButton(localeController: loc),
              IconButton(
                tooltip: loc.tr('branches'),
                color: dark ? Colors.white : null,
                icon: const Icon(Icons.storefront_outlined),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    appBar: AppBar(title: Text(loc.tr('branches'))),
                    body: BranchesScreen(repository: branches, loc: loc),
                  ),
                )),
              ),
              if (!AppEnv.demo)
                IconButton(
                  tooltip: loc.tr('logout'),
                  color: dark ? Colors.white : null,
                  icon: const Icon(Icons.logout),
                  onPressed: () async {
                    if (await widget.logout()) return;
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(loc.tr('logout_failed'))),
                    );
                  },
                ),
            ]),
          ),
          Expanded(child: Stack(fit: StackFit.expand, children: [
            IndexedStack(index: index, children: [
              for (int i = 0; i < pages.length; i++)
                TickerMode(enabled: index == i,
                    child: visited.contains(i) ? pages[i] : const SizedBox.shrink()),
            ]),
            if (!keyboard)
              Align(alignment: Alignment.bottomCenter, child: FloatingDock(loc, index, select)),
          ])),
        ]),
      ),
    );
  }
}
