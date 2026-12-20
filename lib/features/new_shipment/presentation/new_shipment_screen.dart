import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:latlong2/latlong.dart' hide Path;
import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/app_palette.dart';
import '../../../shared/widgets/masar_widgets.dart';
import '../../../shared/widgets/oman_route_map.dart';
import 'new_shipment_controller.dart';

class NewShipmentScreen extends StatefulWidget {
  const NewShipmentScreen({
    required this.controller,
    required this.localeController,
    super.key,
  });

  final NewShipmentController controller;
  final AppLocaleController localeController;

  @override
  State<NewShipmentScreen> createState() => _NewShipmentScreenState();
}

class _NewShipmentScreenState extends State<NewShipmentScreen> {
  static const Color _navyDeep = Color(0xFF0A1D42);
  static const Color _navyMid = Color(0xFF17366E);
  static const Color _amber = Color(0xFFF59E0B);
  static const Color _amberSoft = Color(0xFFD97706);
  static const Color _bluePin = Color(0xFF2563EB);
  static const Color _cardTint = Color(0xFFF1F5F9);
  static const Color _borderSoft = Color(0xFFE2E8F0);

  final TextEditingController _trackCtrl = TextEditingController();
  bool _showHowToShip = true;
  bool _drawerExpanded = true;
  int _zoomBump = 0;
  int _activeQuickFilter = 1;
  LatLng _fromPoint = const LatLng(23.5880, 58.3829);
  LatLng _toPoint = const LatLng(24.3470, 56.7085);
  String _selectionMode = 'to';
  String? _selectedPinId = 'to';

  @override
  void dispose() {
    _trackCtrl.dispose();
    super.dispose();
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(msg),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final NewShipmentController c = widget.controller;
    return AnimatedBuilder(
      animation: c,
      builder: (BuildContext context, Widget? _) {
        return LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool isWide = constraints.maxWidth >= 960;
            return Stack(
              fit: StackFit.expand,
              children: <Widget>[
                Positioned.fill(
                  child: KeyedSubtree(
                    key: ValueKey<int>(_zoomBump),
                    child: OmanRouteMap(
                      fromPoint: _fromPoint,
                      toPoint: _toPoint,
                      selectionMode: _selectionMode,
                      selectedPinId: _selectedPinId,
                      onSelectionModeChanged: (String mode) {
                        setState(() => _selectionMode = mode);
                      },
                      onSelectPin: (String pinId) {
                        setState(() => _selectedPinId = pinId);
                      },
                      onFromChanged: (LatLng point) {
                        setState(() {
                          _fromPoint = point;
                          _selectionMode = 'to';
                          _selectedPinId = 'from';
                        });
                      },
                      onToChanged: (LatLng point) {
                        setState(() {
                          _toPoint = point;
                          _selectionMode = 'to';
                          _selectedPinId = 'to';
                        });
                      },
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _TopBrandPill(localeController: widget.localeController),
                      if (isWide) ...<Widget>[
                        const SizedBox(height: 12),
                        _TopRewardsStrip(
                          onMyPoints: () => _toast('70 points available'),
                        ),
                      ],
                    ],
                  ),
                ),
                Positioned(
                  top: 12,
                  right: isWide ? 444 : 14,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      _TopActionPill(label: 'ع', onTap: widget.localeController.toggleLocale),
                      const SizedBox(width: 8),
                      _TopActionPill(label: 'Branches', onTap: () => _toast(c.selectedBranch)),
                      const SizedBox(width: 8),
                      _TopActionPill(label: 'Try', filled: true, onTap: c.refreshQuotes),
                    ],
                  ),
                ),
                Positioned(
                  left: 14,
                  top: isWide ? 186 : 86,
                  child: _ZoomControls(
                    onZoomIn: () => setState(() => _zoomBump += 1),
                    onZoomOut: () => setState(() => _zoomBump -= 1),
                    onReset: () => setState(() => _zoomBump = 0),
                  ),
                ),
                if (isWide)
                  Positioned(
                    top: 56,
                    right: 14,
                    bottom: 84,
                    width: 416,
                    child: _PrototypeDrawer(
                      controller: c,
                      trackController: _trackCtrl,
                      activeQuickFilter: _activeQuickFilter,
                      showHowToShip: _showHowToShip,
                      onSelectQuickFilter: (int idx) {
                        setState(() => _activeQuickFilter = idx);
                        final List<String> labels = <String>[
                          'Search by name',
                          'Tap map to set destination',
                          'Paste location link',
                        ];
                        _toast(labels[idx]);
                      },
                      onDismissHowToShip: () => setState(() => _showHowToShip = false),
                      onToast: _toast,
                    ),
                  )
                else
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 84,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (_drawerExpanded)
                          Container(
                            height: 420,
                            margin: const EdgeInsets.only(bottom: 8),
                            child: _PrototypeDrawer(
                              controller: c,
                              trackController: _trackCtrl,
                              activeQuickFilter: _activeQuickFilter,
                              showHowToShip: _showHowToShip,
                              onSelectQuickFilter: (int idx) => setState(() => _activeQuickFilter = idx),
                              onDismissHowToShip: () => setState(() => _showHowToShip = false),
                              onToast: _toast,
                            ),
                          ),
                        FilledButton.icon(
                          onPressed: () => setState(() => _drawerExpanded = !_drawerExpanded),
                          style: FilledButton.styleFrom(backgroundColor: _navyDeep),
                          icon: Icon(_drawerExpanded ? Icons.keyboard_arrow_down : Icons.keyboard_arrow_up),
                          label: Text(_drawerExpanded ? 'Hide drawer' : 'Show drawer'),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _TopBrandPill extends StatelessWidget {
  const _TopBrandPill({required this.localeController});
  final AppLocaleController localeController;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppPalette.line),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: Color(0x140A1D42), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Text('Treends', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: _NewShipmentScreenState._navyDeep)),
          const SizedBox(width: 10),
          const Text('Masar', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppPalette.ink)),
          const SizedBox(width: 8),
          DemoBadge(label: localeController.tr('demo_tag')),
        ],
      ),
    );
  }
}

class _TopRewardsStrip extends StatelessWidget {
  const _TopRewardsStrip({required this.onMyPoints});
  final VoidCallback onMyPoints;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 410,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[Color(0xFFFFF5E6), Color(0xFFFFDFB0)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF3CE96)),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: Color(0x1A0A1D42), blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.card_giftcard, color: _NewShipmentScreenState._amberSoft, size: 19),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(color: const Color(0xFFFDE5C2), borderRadius: BorderRadius.circular(6)),
                  child: const Text('Treends Rewards', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: Color(0xFF92400E))),
                ),
                const SizedBox(height: 2),
                const Text('10 كل shipments... one’s on us', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)), overflow: TextOverflow.ellipsis),
                const Text('10 points per shipment · 100 points = Free shipment', style: TextStyle(fontSize: 10, color: Color(0xFF64748B)), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: <Widget>[
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(11),
                child: InkWell(
                  onTap: onMyPoints,
                  borderRadius: BorderRadius.circular(11),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Text('My points', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF0F172A))),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: List<Widget>.generate(5, (int i) {
                  return Container(
                    width: i == 0 ? 12 : 5,
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      color: i < 3 ? _NewShipmentScreenState._amber : const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopActionPill extends StatelessWidget {
  const _TopActionPill({required this.label, required this.onTap, this.filled = false});
  final String label;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? _NewShipmentScreenState._navyDeep : Colors.white.withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: filled ? null : Border.all(color: AppPalette.line),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
              color: filled ? Colors.white : _NewShipmentScreenState._navyDeep,
            ),
          ),
        ),
      ),
    );
  }
}

class _ZoomControls extends StatelessWidget {
  const _ZoomControls({required this.onZoomIn, required this.onZoomOut, required this.onReset});
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: AppPalette.line),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: Color(0x140A1D42), blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          InkWell(onTap: onZoomIn, child: const SizedBox(height: 34, child: Icon(Icons.add, size: 18))),
          const Divider(height: 1),
          InkWell(onTap: onZoomOut, child: const SizedBox(height: 34, child: Icon(Icons.remove, size: 18))),
          const Divider(height: 1),
          InkWell(onTap: onReset, child: const SizedBox(height: 34, child: Icon(Icons.crop_free, size: 15))),
        ],
      ),
    );
  }
}

class _PrototypeDrawer extends StatelessWidget {
  const _PrototypeDrawer({
    required this.controller,
    required this.trackController,
    required this.activeQuickFilter,
    required this.showHowToShip,
    required this.onSelectQuickFilter,
    required this.onDismissHowToShip,
    required this.onToast,
  });

  final NewShipmentController controller;
  final TextEditingController trackController;
  final int activeQuickFilter;
  final bool showHowToShip;
  final ValueChanged<int> onSelectQuickFilter;
  final VoidCallback onDismissHowToShip;
  final ValueChanged<String> onToast;

  @override
  Widget build(BuildContext context) {
    final QuoteOption quote = controller.quotes.first;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.985),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: _NewShipmentScreenState._borderSoft),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: Color(0x260A1D42), blurRadius: 28, offset: Offset(0, 12)),
        ],
      ),
      child: Column(
        children: <Widget>[
          const SizedBox(height: 10),
          Container(
            width: 44,
            height: 4.5,
            decoration: BoxDecoration(color: const Color(0xFFCBD5E1), borderRadius: BorderRadius.circular(999)),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
              children: <Widget>[
                // 1. Donation banner with amber halo
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: <Color>[Color(0xFF3E2E1C), _NewShipmentScreenState._navyDeep, _NewShipmentScreenState._navyMid],
                      stops: <double>[0.0, 0.34, 1.0],
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _NewShipmentScreenState._amber.withValues(alpha: 0.22),
                        ),
                        alignment: Alignment.center,
                        child: const CircleAvatar(
                          radius: 19,
                          backgroundColor: _NewShipmentScreenState._amber,
                          child: Icon(Icons.favorite, color: _NewShipmentScreenState._navyDeep, size: 19),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text('Ship with Masar... and your kind...', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5), overflow: TextOverflow.ellipsis),
                            SizedBox(height: 1),
                            Text('From every completed shipment, a share g...', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 11), overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      Container(width: 1, height: 34, color: Colors.white24, margin: const EdgeInsets.symmetric(horizontal: 10)),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          Text('1,240', style: TextStyle(color: _NewShipmentScreenState._amber, fontWeight: FontWeight.w900, fontSize: 16.5)),
                          Text('OMR donated', style: TextStyle(color: Color(0xFFE2E8F0), fontSize: 10, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // 2. Track your shipment
                const Row(
                  children: <Widget>[
                    Icon(Icons.inventory_2, size: 16, color: _NewShipmentScreenState._amberSoft),
                    SizedBox(width: 6),
                    Text('Track your shipment', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: _NewShipmentScreenState._navyDeep)),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  height: 54,
                  padding: const EdgeInsets.fromLTRB(16, 5, 5, 5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(27),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(color: Color(0x080A1D42), blurRadius: 10, offset: Offset(0, 3)),
                    ],
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.search_rounded, color: _NewShipmentScreenState._bluePin, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: trackController,
                          decoration: const InputDecoration(
                            hintText: 'Enter tracking number',
                            hintStyle: TextStyle(color: Color(0xFF64748B), fontSize: 14),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 44,
                        child: FilledButton(
                          onPressed: () {
                            final String q = trackController.text.trim();
                            onToast('Tracking ${q.isEmpty ? 'MSR-2612-4710' : q}');
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: _NewShipmentScreenState._navyDeep,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                            padding: const EdgeInsets.symmetric(horizontal: 22),
                          ),
                          child: const Text('Track', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                const Row(
                  children: <Widget>[
                    Text('e.g.: ', style: TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                    Text('MSR-2612-4710', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: _NewShipmentScreenState._bluePin)),
                  ],
                ),
                const SizedBox(height: 12),

                // 3. From / To card
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  decoration: BoxDecoration(
                    color: _NewShipmentScreenState._cardTint,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: _NewShipmentScreenState._borderSoft),
                  ),
                  child: Column(
                    children: <Widget>[
                      const Text('From · Pickup address', style: TextStyle(color: Color(0xFFB45309), fontSize: 12, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      Row(
                        children: <Widget>[
                          Container(
                            width: 44,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: _NewShipmentScreenState._navyDeep, borderRadius: BorderRadius.circular(13)),
                            child: const Text('From', style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(controller.pickupAddress, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5, color: _NewShipmentScreenState._navyDeep), overflow: TextOverflow.ellipsis),
                                Text(controller.selectedBranch, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B)), overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Material(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              onTap: () => controller.setBranchPickup(!controller.branchPickup),
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: _NewShipmentScreenState._borderSoft),
                                ),
                                child: const Text('Change', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: _NewShipmentScreenState._navyDeep)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 18, color: Color(0xFFDCE4EE)),
                      const Text('To', style: TextStyle(color: Color(0xFFB45309), fontSize: 12, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      Row(
                        children: <Widget>[
                          const CustomPaint(
                            painter: _TeardropPinPainter(color: _NewShipmentScreenState._bluePin),
                            child: SizedBox(
                              width: 40,
                              height: 44,
                              child: Align(
                                alignment: Alignment(0, -0.15),
                                child: Text('1', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              controller.destinationAddress.isEmpty ? 'Tap the map to set the location...' : controller.destinationAddress,
                              style: const TextStyle(fontSize: 14, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // 4. Quick action capsules
                Row(
                  children: <Widget>[
                    _QuickActionPill(icon: Icons.search, label: 'Search by name', selected: activeQuickFilter == 0, onTap: () => onSelectQuickFilter(0)),
                    const SizedBox(width: 6),
                    _QuickActionPill(icon: Icons.my_location, label: 'From map', selected: activeQuickFilter == 1, onTap: () => onSelectQuickFilter(1)),
                    const SizedBox(width: 6),
                    _QuickActionPill(icon: Icons.link, label: 'Location link', selected: activeQuickFilter == 2, onTap: () => onSelectQuickFilter(2)),
                  ],
                ),
                const SizedBox(height: 10),

                // 5. Order capsules + quote confirm
                Row(
                  children: <Widget>[
                    FilledButton(
                      onPressed: () {},
                      style: FilledButton.styleFrom(
                        backgroundColor: _NewShipmentScreenState._navyDeep,
                        foregroundColor: Colors.white,                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const CircleAvatar(radius: 3.5, backgroundColor: Colors.white),
                          const SizedBox(width: 6),
                          Text('Order ${controller.orderCount}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: controller.addOrder,
                      icon: const Icon(Icons.add, size: 15, color: _NewShipmentScreenState._bluePin),
                      label: const Text('Add order', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: _NewShipmentScreenState._bluePin)),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: const Color(0xFFEFF6FF),
                        side: const BorderSide(color: Color(0xFF93C5FD)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                      ),
                    ),
                    const Spacer(),
                    FilledButton(
                      onPressed: () {
                        final String code = controller.confirmShipment();
                        onToast('Queued $code · ${quote.priceOmr.toStringAsFixed(3)} OMR');
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppPalette.teal,
                        foregroundColor: Colors.white,                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                      child: Text('${quote.priceOmr.toStringAsFixed(3)} OMR', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // 6. Treends Rewards card with dashed rings
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      colors: <Color>[_NewShipmentScreenState._navyDeep, _NewShipmentScreenState._navyMid],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Row(
                        children: <Widget>[
                          Icon(Icons.card_giftcard, color: _NewShipmentScreenState._amber, size: 18),
                          SizedBox(width: 8),
                          Text('Treends Rewards', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                          Spacer(),
                          Text('70 ', style: TextStyle(color: _NewShipmentScreenState._amber, fontWeight: FontWeight.w900, fontSize: 20)),
                          Text('points', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 11.5)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(color: Colors.white, fontSize: 12),
                          children: <InlineSpan>[
                            TextSpan(text: 'Only '),
                            TextSpan(text: '3 shipments', style: TextStyle(color: _NewShipmentScreenState._amber, fontWeight: FontWeight.w800)),
                            TextSpan(text: ' and your next shipment is on Treends'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List<Widget>.generate(10, (int i) {
                          if (i == 9) {
                            return Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: _NewShipmentScreenState._amber, width: 1.4),
                              ),
                              child: const Icon(Icons.card_giftcard, size: 14, color: _NewShipmentScreenState._amber),
                            );
                          }
                          if (i < 7) {
                            return const CircleAvatar(
                              radius: 15,
                              backgroundColor: _NewShipmentScreenState._amber,
                              child: Icon(Icons.check, size: 16, color: _NewShipmentScreenState._navyDeep),
                            );
                          }
                          return const CustomPaint(
                            painter: _DashedCirclePainter(color: Color(0x6694A3B8)),
                            child: SizedBox(width: 30, height: 30),
                          );
                        }),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Container(
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: Colors.white12),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Icon(Icons.inventory_2, color: _NewShipmentScreenState._bluePin, size: 16),
                                  SizedBox(width: 6),
                                  Text('Each shipment ', style: TextStyle(color: Color(0xFFE2E8F0), fontSize: 12)),
                                  Text('+10', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12.5)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              height: 40,
                              decoration: BoxDecoration(
                                color: _NewShipmentScreenState._amber,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Icon(Icons.person_add, color: _NewShipmentScreenState._navyDeep, size: 16),
                                  SizedBox(width: 6),
                                  Text('Invite a friend ', style: TextStyle(color: _NewShipmentScreenState._navyDeep, fontWeight: FontWeight.w700, fontSize: 12)),
                                  Text('+30', style: TextStyle(color: _NewShipmentScreenState._navyDeep, fontWeight: FontWeight.w900, fontSize: 12.5)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 7. How to ship with Masar?
                if (showHowToShip) ...<Widget>[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: _NewShipmentScreenState._borderSoft),
                    ),
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            const Text('How to ship with Masar?', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5, color: _NewShipmentScreenState._navyDeep)),
                            const Spacer(),
                            InkWell(
                              onTap: onDismissHowToShip,
                              borderRadius: BorderRadius.circular(999),
                              child: const CircleAvatar(
                                radius: 14,
                                backgroundColor: Color(0xFFF1F5F9),
                                child: Icon(Icons.close, size: 15, color: Color(0xFF475569)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Row(
                          children: <Widget>[
                            Expanded(child: _StepTile(num: '1', label: 'Set recipient', icon: Icons.location_on, bg: Color(0xFFEFF5FF), badgeBg: _NewShipmentScreenState._navyDeep, iconColor: _NewShipmentScreenState._bluePin)),
                            SizedBox(width: 8),
                            Expanded(child: _StepTile(num: '2', label: 'Pick a courier', icon: Icons.local_shipping, bg: Color(0xFFEFF5FF), badgeBg: _NewShipmentScreenState._navyDeep, iconColor: _NewShipmentScreenState._bluePin)),
                            SizedBox(width: 8),
                            Expanded(child: _StepTile(num: '3', label: 'Pay, courier\ncomes to you', icon: Icons.inventory_2, bg: Color(0xFFFFF6EC), badgeBg: _NewShipmentScreenState._amber, iconColor: _NewShipmentScreenState._amberSoft)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: FilledButton.icon(
                            onPressed: () => onToast('Step 1: Choose pickup & recipient on the map'),
                            style: FilledButton.styleFrom(
                              backgroundColor: _NewShipmentScreenState._navyDeep,
                              foregroundColor: Colors.white,                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            icon: const Icon(Icons.pan_tool_alt, color: _NewShipmentScreenState._amber, size: 18),
                            label: const Text('Show me step by step', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text('More than one shipment? Tap "+ Add order" or ask Masar AI', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                      ],
                    ),
                  ),
                ],

                // 8. Rate your experience
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: <Color>[Color(0xFF3E2E1C), _NewShipmentScreenState._navyDeep, _NewShipmentScreenState._navyMid],
                      stops: <double>[0.0, 0.35, 1.0],
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: _NewShipmentScreenState._amber.withValues(alpha: 0.20),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Icon(Icons.campaign, color: _NewShipmentScreenState._amber, size: 24),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text('Rate your experience', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
                            Text('Help us improve the Masar platform', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 11.5)),
                          ],
                        ),
                      ),
                      FilledButton(
                        onPressed: () => onToast('Thanks for rating Masar!'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: _NewShipmentScreenState._navyDeep,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text('Rate now', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5)),
                      ),
                    ],
                  ),
                ),

                if (controller.lastConfirmedMessage != null) ...<Widget>[
                  const SizedBox(height: 10),
                  Text(
                    controller.lastConfirmedMessage!,
                    style: const TextStyle(color: AppPalette.teal, fontWeight: FontWeight.w700, fontSize: 12),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionPill extends StatelessWidget {
  const _QuickActionPill({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: selected ? _NewShipmentScreenState._navyDeep : Colors.white,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: selected ? _NewShipmentScreenState._navyDeep : const Color(0xFFCBD5E1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(icon, size: 13, color: selected ? Colors.white : _NewShipmentScreenState._navyDeep),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : _NewShipmentScreenState._navyDeep,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.num,
    required this.label,
    required this.icon,
    required this.bg,
    required this.badgeBg,
    required this.iconColor,
  });

  final String num;
  final String label;
  final IconData icon;
  final Color bg;
  final Color badgeBg;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18)),
      child: Column(
        children: <Widget>[
          CircleAvatar(
            radius: 13,
            backgroundColor: badgeBg,
            child: Text(num, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(height: 10),
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: _NewShipmentScreenState._navyDeep),
          ),
        ],
      ),
    );
  }
}

class _TeardropPinPainter extends CustomPainter {
  const _TeardropPinPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = color;
    final ui.Path path = ui.Path()
      ..moveTo(size.width * 0.5, 0)
      ..cubicTo(size.width * 0.92, 0, size.width, size.height * 0.36, size.width, size.height * 0.56)
      ..cubicTo(size.width, size.height * 0.80, size.width * 0.68, size.height * 0.94, size.width * 0.5, size.height)
      ..cubicTo(size.width * 0.32, size.height * 0.94, 0, size.height * 0.80, 0, size.height * 0.56)
      ..cubicTo(0, size.height * 0.36, size.width * 0.08, 0, size.width * 0.5, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TeardropPinPainter oldDelegate) => oldDelegate.color != color;
}

class _DashedCirclePainter extends CustomPainter {
  const _DashedCirclePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final Rect rect = Rect.fromLTWH(1.5, 1.5, size.width - 3, size.height - 3);
    const int dashes = 10;
    const double step = (math.pi * 2) / dashes;
    for (int i = 0; i < dashes; i++) {
      canvas.drawArc(rect, i * step, step * 0.52, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter oldDelegate) => oldDelegate.color != color;
}
