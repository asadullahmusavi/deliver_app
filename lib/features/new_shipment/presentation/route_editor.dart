import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../domain/order_draft.dart';

/// The parent owns the selected stop so map taps and address search edit the same field.
class RouteEditor extends StatelessWidget {
  const RouteEditor(
      {required this.loc,
      required this.pickup,
      required this.basket,
      required this.originSelected,
      required this.edit,
      required this.pick,
      required this.onMap,
      required this.add,
      this.canAdd = true,
      this.destinationEnabled = true,
      required this.remove,
      required this.choose,
      this.onUndo,
      this.stopsKey,
      this.addKey,
      super.key});
  final Key? stopsKey, addKey;
  final AppLocaleController loc;
  final String pickup;
  final DemoBasket basket;
  final bool originSelected;
  final ValueChanged<bool> edit;
  final ValueChanged<bool> pick;
  final VoidCallback onMap;
  final VoidCallback add;
  final bool canAdd, destinationEnabled;
  final VoidCallback? onUndo;
  final ValueChanged<int> remove;
  final ValueChanged<int> choose;

  @override
  Widget build(BuildContext context) {
    final tr = loc.tr;
    final order = basket.current;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        key: stopsKey,
        decoration: BoxDecoration(
            color: PortalStyle.mist, borderRadius: BorderRadius.circular(19)),
        child: Stack(children: [
          PositionedDirectional(
              start: 29,
              top: 36,
              bottom: 36,
              child: Container(width: 2, color: const Color(0xFFD2DCF0))),
          Column(children: [
            _Stop(
                label: tr('pickup_address'),
                value: pickup,
                selected: originSelected,
                icon: Icons.home_outlined,
                onTap: () => edit(true)),
            const Padding(
                padding: EdgeInsetsDirectional.only(start: 56, end: 16),
                child: Divider(height: 1)),
            _Stop(
                label: tr('destination'),
                value: !destinationEnabled
                    ? tr('pickup_first')
                    : order.destination == null
                        ? tr('choose_stop')
                        : order.address,
                selected: !originSelected,
                icon: Icons.location_on_outlined,
                onTap: destinationEnabled ? () => edit(false) : null),
          ]),
        ]),
      ),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(
            child:
                _Method(Icons.search_rounded, tr('search'), () => pick(false))),
        const SizedBox(width: 6),
        Expanded(
            child: _Method(Icons.map_outlined, tr('from_map'), onMap,
                selected: true)),
        const SizedBox(width: 6),
        Expanded(
            child: _Method(Icons.link_rounded, tr('link'), () => pick(true))),
      ]),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (var i = 0; i < basket.orders.length; i++)
          Material(
            color: basket.active == i ? PortalStyle.ink : PortalStyle.mist,
            borderRadius: BorderRadius.circular(12),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              InkWell(
                  onTap: () => choose(i),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      child: Text("${tr('order_prefix')} ${i + 1}",
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: basket.active == i
                                  ? Colors.white
                                  : PortalStyle.ink)))),
              if (basket.orders.length > 1)
                IconButton(
                    onPressed: () => remove(i),
                    tooltip: tr('remove_order'),
                    icon: Icon(Icons.close,
                        size: 16,
                        color: basket.active == i
                            ? Colors.white
                            : PortalStyle.ink)),
            ]),
          ),
        TextButton.icon(
            key: addKey,
            onPressed: canAdd ? add : null,
            icon: const Icon(Icons.add, size: 17),
            label: Text(tr('add_order').replaceAll('+', '').trim()),
            style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFEAF1FF),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap)),
        if (onUndo != null)
          TextButton.icon(
            onPressed: onUndo,
            icon: const Icon(Icons.undo_rounded, size: 18),
            label: Text(tr('undo_remove_order')),
          ),
      ]),
    ]);
  }
}

class _Stop extends StatelessWidget {
  const _Stop(
      {required this.label,
      required this.value,
      required this.selected,
      required this.icon,
      required this.onTap});
  final String label;
  final String value;
  final bool selected;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = onTap == null
        ? PortalStyle.muted
        : selected ? PortalStyle.blue : PortalStyle.ink;
    return Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
              child: Row(children: [
                Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                        color: color, borderRadius: BorderRadius.circular(12)),
                    child: Icon(icon, color: Colors.white, size: 19)),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(label,
                          style: TextStyle(
                              fontSize: 12,
                              color: selected
                                  ? PortalStyle.blue
                                  : PortalStyle.muted,
                              fontWeight: FontWeight.w600)),
                      Text(value,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15)),
                    ])),
                const SizedBox(width: 6),
                Icon(onTap == null ? Icons.lock_outline : Icons.edit_outlined,
                    size: 17, color: PortalStyle.muted),
              ])),
        ));
  }
}

class _Method extends StatelessWidget {
  const _Method(this.icon, this.text, this.action, {this.selected = false});
  final IconData icon;
  final String text;
  final VoidCallback action;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : PortalStyle.ink;
    return Material(
      color: selected ? PortalStyle.ink : Colors.white,
      shape: StadiumBorder(
          side:
              BorderSide(color: selected ? PortalStyle.ink : PortalStyle.line)),
      child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: action,
          child: SizedBox(
            height: 42,
            child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(icon, size: 16, color: color),
                      const SizedBox(width: 6),
                      Text(text,
                          style: TextStyle(
                              color: color,
                              fontSize: 13,
                              fontWeight: FontWeight.w700)),
                    ]))),
          )),
    );
  }
}
