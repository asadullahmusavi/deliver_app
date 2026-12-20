import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/localization/app_locale_controller.dart';
import '../core/theme/app_palette.dart';
import '../features/branches/presentation/branches_controller.dart';
import '../features/branches/presentation/branches_screen.dart';
import '../features/masar_ai/presentation/masar_ai_controller.dart';
import '../features/masar_ai/presentation/masar_ai_screen.dart';
import '../features/new_shipment/presentation/new_shipment_controller.dart';
import '../features/new_shipment/presentation/new_shipment_screen.dart';
import '../features/shipments/presentation/shipments_controller.dart';
import '../features/shipments/presentation/shipments_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    required this.localeController,
    required this.shipmentsController,
    required this.newShipmentController,
    required this.masarAiController,
    required this.branchesController,
    super.key,
  });

  final AppLocaleController localeController;
  final ShipmentsController shipmentsController;
  final NewShipmentController newShipmentController;
  final MasarAiController masarAiController;
  final BranchesController branchesController;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with SingleTickerProviderStateMixin {
  int _tab = 2; // 0: New Shipment, 1: Masar AI, 2: All Shipments

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _setTab(int index) {
    setState(() => _tab = index);
    HapticFeedback.selectionClick();
  }

  void _openBranches() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => Directionality(
          textDirection: widget.localeController.textDirection,
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: AppPalette.bg,
              surfaceTintColor: Colors.transparent,
              title: Text(
                widget.localeController.tr('nav_branches'),
                style: const TextStyle(fontWeight: FontWeight.w800, color: AppPalette.navy),
              ),
            ),
            body: BranchesScreen(
              controller: widget.branchesController,
              localeController: widget.localeController,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocaleController loc = widget.localeController;
    return AnimatedBuilder(
      animation: loc,
      builder: (BuildContext context, Widget? child) {
        return Directionality(
          textDirection: loc.textDirection,
          child: Scaffold(
            backgroundColor: AppPalette.bg,
            body: SafeArea(
              bottom: false,
              child: IndexedStack(
                index: _tab,
                children: <Widget>[
                  NewShipmentScreen(
                    controller: widget.newShipmentController,
                    localeController: loc,
                  ),
                  MasarAiScreen(
                    controller: widget.masarAiController,
                    localeController: loc,
                  ),
                  ShipmentsScreen(
                    controller: widget.shipmentsController,
                    localeController: loc,
                    onOpenBranches: _openBranches,
                    onGoNewShipment: () => _setTab(0),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: _floatingDock(loc),
          ),
        );
      },
    );
  }

  Widget _floatingDock(AppLocaleController loc) {
    return SafeArea(
      top: false,
      child: SizedBox(
        height: 86,
        child: Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: <Widget>[
            Positioned(
              left: 22,
              right: 22,
              bottom: 8,
              child: Container(
                height: 60,
                decoration: BoxDecoration(
                  color: _tab == 1 ? const Color(0xFF0A1434) : AppPalette.surface,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: _tab == 1 ? Colors.white.withValues(alpha: 0.14) : AppPalette.line),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: AppPalette.navy.withValues(alpha: 0.12),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: <Widget>[
                    _dockTab(0, Icons.location_on_outlined, loc.tr('nav_new_shipment')),
                    const SizedBox(width: 72),
                    _dockTab(2, Icons.layers_outlined, loc.tr('nav_shipments')),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 34,
              child: GestureDetector(
                onTap: () => _setTab(1),
                child: AnimatedBuilder(
                  animation: _pulse,
                  builder: (BuildContext c, Widget? ch) {
                    final double t = Curves.easeInOut.transform(_pulse.value);
                    return Transform.scale(
                      scale: 1 + t * 0.03,
                      child: Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: <Color>[Color(0xFFF7A21B), Color(0xFF3D7BFF)],
                          ),
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: AppPalette.orange.withValues(alpha: 0.35),
                              blurRadius: 12 + t * 8,
                              offset: const Offset(0, -2),
                            ),
                            BoxShadow(
                              color: AppPalette.blue.withValues(alpha: 0.35),
                              blurRadius: 12 + t * 8,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.auto_awesome, color: Colors.white, size: 26),
                      ),
                    );
                  },
                ),
              ),
            ),
            Positioned(
              bottom: 13,
              child: GestureDetector(
                onTap: () => _setTab(1),
                child: Text(
                  loc.tr('nav_masar_ai'),
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    color: _tab == 1 ? AppPalette.blue : AppPalette.sub,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dockTab(int index, IconData icon, String label) {
    final bool active = _tab == index;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _setTab(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 20, color: active ? AppPalette.navy : AppPalette.faint),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                color: active ? AppPalette.navy : AppPalette.faint,
              ),
            ),
            const SizedBox(height: 3),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: active ? 18 : 0,
              height: 3,
              decoration: BoxDecoration(
                color: AppPalette.orange,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ],
        ),
      ),
    );
  }
}