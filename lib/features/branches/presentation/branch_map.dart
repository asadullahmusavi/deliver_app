import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../../../core/theme/carrier_color.dart';
import '../../../core/theme/portal_style.dart';
import '../../../shared/widgets/portal_tiles.dart';
import '../../../shared/widgets/planner_basemap.dart'
    if (dart.library.js_interop) '../../../shared/widgets/planner_basemap_web.dart';
import '../domain/branch.dart';

class BranchMap extends StatefulWidget {
  const BranchMap(this.items, this.selected, this.onSelect, this.title, this.tr,
      {super.key});
  final List<Branch> items;
  final Branch selected;
  final ValueChanged<Branch> onSelect;
  final String title;
  final String Function(String) tr;

  @override
  State<BranchMap> createState() => _BranchMapState();
}

class _BranchMapState extends State<BranchMap> {
  final controller = MapController();
  bool _google = googleEnabled;

  @override
  void didUpdateWidget(BranchMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected.point != widget.selected.point) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) controller.move(widget.selected.point!, 13);
      });
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Widget zoom(int step, IconData icon) => IconButton(
      onPressed: () => controller.move(
          controller.camera.center, controller.camera.zoom + step),
      icon: Icon(icon, size: 19),
      tooltip: widget.tr(step > 0 ? 'zoom_in' : 'zoom_out'));

  @override
  Widget build(BuildContext context) {
    final active = widget.selected;
    return ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(children: [
          FlutterMap(
              mapController: controller,
              options: MapOptions(
                  initialCenter: active.point!,
                  initialZoom: 13,
                  minZoom: 5,
                  maxZoom: 18,
                  interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all & ~InteractiveFlag.rotate)),
              children: [
                if (_google)
                  PlannerBasemap(
                      onFailure: () => setState(() => _google = false))
                else
                  const PortalTiles(calm: true),
                MarkerLayer(markers: [
                  // Paint the active marker last so nearby pins cannot cover it.
                  for (final b in [
                    ...widget.items
                        .where((e) => e != active && e.point != null),
                    active
                  ])
                    Marker(
                        point: b.point!,
                        width: 46,
                        height: 46,
                        child: Center(
                            child: Material(
                                color: carrierColor(b.company),
                                elevation: 4,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(
                                        color: b == active
                                            ? PortalStyle.ink
                                            : Colors.white,
                                        width: b == active ? 3 : 2)),
                                child: InkWell(
                                    onTap: () => widget.onSelect(b),
                                    child: Tooltip(
                                        message: b.name,
                                        child: SizedBox.square(
                                            dimension: b == active ? 42 : 34,
                                            child: Center(
                                                child: b.company.isEmpty
                                                    ? const Icon(Icons.storefront,
                                                        color: Colors.white)
                                                    : Text(b.company.characters.first,
                                                        style: const TextStyle(
                                                            color: Colors.white,
                                                            fontWeight: FontWeight
                                                                .w900)))))))))
                ])
              ]),
          PositionedDirectional(
              start: 12,
              top: 12,
              child: Material(
                  color: Colors.white,
                  elevation: 2,
                  borderRadius: BorderRadius.circular(16),
                  child: Column(
                      children: [zoom(1, Icons.add), zoom(-1, Icons.remove)]))),
          PositionedDirectional(
              start: 12,
              end: 12,
              bottom: 24,
              child: Material(
                  color: Colors.white,
                  elevation: 2,
                  borderRadius: BorderRadius.circular(14),
                  child: ListTile(
                      dense: true,
                      leading: const Icon(Icons.place, color: PortalStyle.blue),
                      title: Text(widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      trailing: const Icon(Icons.center_focus_strong, size: 20),
                      onTap: () => controller.move(active.point!, 14)))),
          if (!_google)
            const PositionedDirectional(
                end: 0,
                bottom: 0,
                child: ColoredBox(
                    color: Colors.white,
                    child: Text(' © OpenStreetMap contributors ',
                        style: TextStyle(fontSize: 11))))
        ]));
  }
}
