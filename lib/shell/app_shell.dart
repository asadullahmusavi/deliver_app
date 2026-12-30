import 'dart:async';

import 'package:flutter/material.dart';

import '../core/config/env.dart';
import '../core/localization/app_locale_controller.dart';
import '../core/network/api_client.dart';
import '../core/theme/portal_style.dart';
import '../features/account/data/account_repository.dart';
import '../features/account/data/push_session.dart';
import '../features/account/presentation/inbox_controller.dart';
import '../features/account/presentation/inbox_screen.dart';
import '../features/branches/data/branches_repository_impl.dart';
import '../features/branches/presentation/branches_screen.dart';
import '../features/engagement/data/engagement_repository.dart';
import '../features/engagement/presentation/shipment_actions.dart';
import '../features/masar_ai/data/ai_composer_repository.dart';
import '../features/masar_ai/data/cloud_chat.dart';
import '../features/masar_ai/data/portal_chat.dart';
import '../features/masar_ai/presentation/masar_ai_screen.dart';
import '../features/new_shipment/presentation/new_shipment_screen.dart';
import '../features/shipments/data/sample_shipments_repository.dart';
import '../features/shipments/data/shipments_api.dart';
import '../features/shipments/data/shipments_repository_impl.dart';
import '../features/shipments/domain/shipments_repository.dart';
import '../features/shipments/presentation/shipments_screen.dart';
import 'floating_dock.dart';
import 'portal_header.dart';
import 'home_header.dart';

class AppShell extends StatefulWidget {
  const AppShell(
      {required this.client,
      required this.loc,
      required this.logout,
      super.key});
  final ApiClient client;
  final AppLocaleController loc;
  final Future<bool> Function() logout;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  final rating = ValueNotifier<int>(0);
  Timer? inboxTimer;
  PushSession? pushSession;
  late final inbox = AppEnv.demo
      ? null
      : InboxController(PagedAccountRepository(widget.client));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    inbox?.refresh();
    if (inbox != null) {
      pushSession = PushSession(widget.client, widget.loc)..start();
      unawaited(_restoreRating());
      inboxTimer = Timer.periodic(const Duration(seconds: 60), (_) {
        if (WidgetsBinding.instance.lifecycleState ==
            AppLifecycleState.resumed) {
          inbox?.poll();
        }
      });
    }
  }

  Future<void> _restoreRating() async {
    try {
      final score = await EngagementRepository(widget.client).latestRating();
      if (mounted && rating.value == 0 && score != null) rating.value = score;
    } on Exception {
      // Feedback availability must not block an active shipment.
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) inbox?.refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    inboxTimer?.cancel();
    pushSession?.dispose();
    rating.dispose();
    if (shipments case final ObservableShipmentsRepository live) live.dispose();
    inbox?.dispose();
    super.dispose();
  }

  void openInbox() {
    final model = inbox;
    if (model == null) return;
    model.refresh();
    Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) =>
              InboxScreen(inbox: model, shipments: shipments, loc: widget.loc),
        ));
  }

  int index = 0;
  final visited = {0};
  // Choose account-owned data once. Local previews never replace a failed request.
  late final ShipmentsRepository shipments = AppEnv.demo
      ? const SampleShipmentsRepository()
      : ShipmentsRepositoryImpl(ShipmentsApi(widget.client));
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
    void openBranches() => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => BranchesScreen(repository: branches, loc: loc),
        ));
    final pages = [
      NewShipmentScreen(
          active: index == 0,
          secureCheckout: !AppEnv.demo,
          openBranches: openBranches,
          openAi: () => select(1),
          client: widget.client,
          loc: loc,
          branches: branches,
          shipments: shipments),
      MasarAiScreen(
        repository: ai,
        loc: loc,
        createChat:
            AppEnv.apiChat ? () => PortalChat(widget.client) : CloudChat.new,
      ),
      ShipmentsScreen(
          active: index == 2,
          repository: shipments,
          loc: loc,
          onNew: () => select(0)),
    ];
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final overlay = index == 0;
    final size = MediaQuery.sizeOf(context);
    final wide = overlay && PortalStyle.sidePanel(size);
    final compact = size.width < 600;
    final showDock = !keyboard;
    final header = PortalHeader(
      loc: loc,
      dark: dark,
      branches: openBranches,
      inbox: inbox,
      openInbox: openInbox,
      logout: () async {
        if (await widget.logout()) return;
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(loc.tr('logout_failed'))));
        }
      },
    );

    // Reserve actual navigation height below the scrollable content. Wide
    // planners can keep the floating navigation in the unused map area.
    final dock =
        Center(heightFactor: 1, child: FloatingDock(loc, index, select));
    return RatingScope(
        score: rating,
        child: Scaffold(
          bottomNavigationBar:
              showDock && !wide ? SafeArea(top: false, child: dock) : null,
          backgroundColor: dark ? PortalStyle.night : PortalStyle.mist,
          body: SafeArea(
              child: Stack(fit: StackFit.expand, children: [
            // Keep the active draft and tab scroll positions alive when changing tabs.
            IndexedStack(index: index, children: [
              for (int i = 0; i < pages.length; i++)
                TickerMode(
                    enabled: index == i,
                    child: Padding(
                      padding:
                          EdgeInsets.only(top: i == 0 ? 0 : PortalStyle.header),
                      child: visited.contains(i)
                          ? pages[i]
                          : const SizedBox.shrink(),
                    )),
            ]),
            if (!keyboard || !overlay)
              Positioned(
                  top: overlay
                      ? 10
                      : compact
                          ? 10
                          : 16,
                  left: overlay
                      ? 10
                      : compact
                          ? 12
                          : 20,
                  right: overlay
                      ? 10
                      : compact
                          ? 12
                          : 20,
                  child: overlay
                      ? HomeHeader(
                          loc: loc,
                          branches: openBranches,
                          inbox: inbox,
                          openInbox: openInbox,
                          logout: header.logout)
                      : header),
            if (showDock && wide)
              PositionedDirectional(
                  start: 0,
                  bottom: 0,
                  // On smaller laptops center the dock over the visible part of the map.
                  end: size.width < 1340 ? PortalStyle.panelWidth + 16 : 0,
                  child: dock),
          ])),
        ));
  }
}
