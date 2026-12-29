import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/portal_style.dart';
import '../../../shared/widgets/oman_route_map.dart';
import '../data/map_link.dart';
import '../data/pickup_book.dart';
import '../domain/oman_place.dart';
import 'link_results.dart';

enum PickupMethod { search, map, link }

class PickupPage extends StatefulWidget {
  const PickupPage({
    required this.loc,
    required this.book,
    required this.center,
    this.method = PickupMethod.search,
    this.destination = false,
    super.key,
  });
  final AppLocaleController loc;
  final PickupBook book;
  final LatLng center;
  final PickupMethod method;
  final bool destination;
  @override
  State<PickupPage> createState() => _PickupPageState();
}

class _PickupPageState extends State<PickupPage> {
  static const popular = [
    'Sohar',
    'Salalah',
    'Nizwa',
    'Seeb',
    'Bawshar',
    'Al Amerat',
    'Sur',
    'Ibri'
  ];
  late PickupMethod method = widget.method;
  final input = TextEditingController();
  final searchFocus = FocusNode();
  final linkFocus = FocusNode();
  FocusNode get focus => method == PickupMethod.link ? linkFocus : searchFocus;
  PickupSlot? savingAs;
  LatLng? pin;
  bool busy = false;
  AppLocaleController get loc => widget.loc;
  String tr(String key) => loc.tr(key);

  @override
  void dispose() {
    input.dispose();
    searchFocus.dispose();
    linkFocus.dispose();
    super.dispose();
  }

  void updatePin(LatLng point) => setState(() => pin = point);

  void switchMethod(PickupMethod next) {
    if (next != method) {
      focus.unfocus();
      input.clear();
      setState(() => method = next);
    }
    // Chrome keeps a separate editing element for each keyboard type.
    // Attach the new field before requesting its keyboard.
    if (next != PickupMethod.map) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && method == next) focus.requestFocus();
      });
    }
  }

  Future<void> select(Place value, {PickupSlot? saved}) async {
    if (busy) return;
    final slot = savingAs ?? saved;
    if (savingAs != null) {
      setState(() => busy = true);
      await widget.book.save(savingAs!, value);
      if (!mounted) return;
      if (widget.book.temporary) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(tr('pickup_temporary'))));
      }
    }
    if (!mounted) return;
    Navigator.pop(
      context,
      slot == null
          ? value
          : Place(
              '${tr(slot.label)} — ${value.name}',
              value.point,
              alternative: value.name,
            ),
    );
  }

  Widget option(PickupMethod type, IconData icon, String label) {
    final active = method == type;
    return Expanded(
      child: Material(
        color: active ? PortalStyle.mist : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: active ? PortalStyle.blue : PortalStyle.line),
        ),
        child: InkWell(
          onTap: () => switchMethod(type),
          borderRadius: BorderRadius.circular(14),
          child: Semantics(
            selected: active,
            button: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              child: Column(
                children: [
                  Icon(icon, size: 18, color: PortalStyle.blue),
                  const SizedBox(height: 5),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      tr(label),
                      style: TextStyle(
                        color: active ? PortalStyle.blue : PortalStyle.ink,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget heading(String key) => Padding(
        padding: const EdgeInsets.fromLTRB(2, 14, 2, 6),
        child: Text(
          tr(key),
          style: const TextStyle(
            fontSize: 12,
            color: PortalStyle.muted,
            fontWeight: FontWeight.w700,
          ),
        ),
      );

  void assign(PickupSlot slot) {
    setState(() {
      savingAs = slot;
      input.clear();
      pin = null;
    });
    focus.requestFocus();
  }

  Widget row(
    String name,
    String? detail,
    VoidCallback tap, {
    PickupSlot? slot,
    bool canEdit = false,
  }) =>
      Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 2),
            horizontalTitleGap: 10,
            minLeadingWidth: 32,
            leading: CircleAvatar(
              radius: 16,
              backgroundColor: PortalStyle.mist,
              child: Icon(
                slot == null
                    ? Icons.location_city_outlined
                    : Icons.location_on_outlined,
                color: slot == null ? PortalStyle.blue : PortalStyle.ink,
                size: 17,
              ),
            ),
            title: Text(
              name,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: PortalStyle.ink,
              ),
            ),
            subtitle: detail == null
                ? null
                : Text(
                    detail,
                    style:
                        const TextStyle(fontSize: 12, color: PortalStyle.muted),
                  ),
            trailing: canEdit && slot != null
                ? IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 17),
                    tooltip: tr('change_btn'),
                    onPressed: () => assign(slot),
                  )
                : null,
            onTap: tap,
          ),
          const Divider(height: 1, color: PortalStyle.line),
        ],
      );

  List<Widget> results() {
    final q = input.text.trim();
    final coords = Place.coordinates(q);
    if (q.isNotEmpty) {
      final matches =
          coords.isNotEmpty ? coords : Place.search(q, arabic: loc.isArabic);
      return [
        if (coords.length > 1) heading('choose_map_point'),
        if (matches.isEmpty)
          heading(Place.outsideRegion(q)
              ? 'outside_booking_area'
              : 'place_no_matches')
        else
          heading('pickup_results'),
        for (final place in matches)
          row(place.name, areaDescription(loc, place), () => select(place)),
      ];
    }
    // A destination can reuse a saved address, but cannot overwrite a pickup slot.
    final slots = PickupSlot.values.where(
      (slot) => !widget.destination || widget.book.get(slot, loc) != null,
    );
    return [
      if (savingAs == null && slots.isNotEmpty) ...[
        heading('pickup_saved'),
        if (widget.book.temporary)
          Text(
            tr('pickup_temporary'),
            style: const TextStyle(fontSize: 11, color: PortalStyle.muted),
          ),
        for (final slot in slots) savedRow(slot),
      ],
      heading('pickup_popular'),
      for (final area in popular) popularRow(area),
    ];
  }

  Widget savedRow(PickupSlot slot) {
    final place = widget.book.get(slot, loc);
    return row(
      tr(slot.label),
      place == null
          ? tr('pickup_set')
          : widget.book.demo
              ? '${place.name} · ${tr("pickup_muscat")}'
              : place.name,
      () => place == null ? assign(slot) : select(place, saved: slot),
      slot: slot,
      canEdit: !widget.destination && !widget.book.demo && place != null,
    );
  }

  Widget popularRow(String name) {
    final place = Place.namedArea(name, arabic: loc.isArabic).single;
    return row(place.name, areaDescription(loc, place), () => select(place));
  }

  @override
  Widget build(BuildContext context) {
    final map = method == PickupMethod.map;
    final link = method == PickupMethod.link;
    final center = pin ?? widget.center;
    final controls = <Widget>[
      Row(
        children: [
          IconButton.filledTonal(
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back_ios_new, size: 15),
            style: IconButton.styleFrom(
              backgroundColor: PortalStyle.mist,
              foregroundColor: PortalStyle.ink,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              tr(widget.destination ? 'set_destination' : 'pickup_where'),
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 17,
                color: PortalStyle.ink,
              ),
            ),
          ),
          if (widget.book.demo)
            Chip(
              label: Text(
                tr('demo_badge'),
                style: const TextStyle(fontSize: 10, color: Color(0xff895315)),
              ),
              backgroundColor: const Color(0xfffff6e7),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
      if (savingAs case final slot?)
        Row(
          children: [
            Expanded(
              child: Text(
                loc.tr('pickup_save_as', params: {'name': tr(slot.label)}),
              ),
            ),
            IconButton(
              onPressed: () => setState(() => savingAs = null),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      if (!map)
        TextField(
          key: ValueKey(method),
          controller: input,
          focusNode: focus,
          onChanged: (text) => setState(() {
            if (MapLink.shortUrl(text) != null ||
                text.trim().startsWith('https://')) {
              method = PickupMethod.link;
            }
          }),
          keyboardType: link ? TextInputType.url : TextInputType.text,
          decoration: InputDecoration(
            hintText: link ? tr('link_input') : tr('pickup_hint'),
            hintStyle: const TextStyle(fontSize: 14, color: PortalStyle.muted),
            prefixIcon: Center(
              widthFactor: 1,
              child: CircleAvatar(
                radius: 13,
                backgroundColor: PortalStyle.ink,
                child: FittedBox(
                  child: Text(
                    tr(widget.destination ? 'pickup_to' : 'pickup_from'),
                    style: const TextStyle(fontSize: 10, color: Colors.white),
                  ),
                ),
              ),
            ),
            suffixIcon: input.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(input.clear),
                  ),
            enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: PortalStyle.blue),
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      const SizedBox(height: 10),
      Row(
        children: [
          option(PickupMethod.search, Icons.search, 'search_by_name'),
          const SizedBox(width: 6),
          option(PickupMethod.map, Icons.my_location, 'from_map'),
          const SizedBox(width: 6),
          option(PickupMethod.link, Icons.link, 'location_link'),
        ],
      ),
      const SizedBox(height: 8),
      if (busy) const LinearProgressIndicator(),
    ];
    final content = <Widget>[
      if (map) ...[
        Text(tr(
            widget.destination ? 'home_recipient_hint' : 'home_pickup_hint')),
        const SizedBox(height: 6),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: OmanRouteMap(
              tr: tr,
              fromPoint: center,
              toPoint: center,
              hasPickup: !widget.destination && pin != null,
              hasDestination: widget.destination && pin != null,
              selectionMode: widget.destination ? 'to' : 'from',
              fromLabel: tr('pickup_from'),
              onFromChanged: widget.destination ? null : updatePin,
              onToChanged: widget.destination ? updatePin : null,
            ),
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: pin == null || busy
                ? null
                : () => select(
                      Place(
                        '${center.latitude.toStringAsFixed(5)}, ${center.longitude.toStringAsFixed(5)}',
                        center,
                      ),
                    ),
            child: Text(tr('confirm')),
          ),
        ),
      ] else if (link)
        Expanded(
          child: LinkResults(loc, input.text.trim(), select,
              key: ValueKey(input.text.trim())),
        )
      else
        Expanded(
          child: ListenableBuilder(
            listenable: widget.book,
            builder: (_, __) => ListView(
              key: ValueKey((method, input.text, savingAs)),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: results(),
            ),
          ),
        ),
    ];
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: LayoutBuilder(
                builder: (context, bounds) {
                  // In landscape, the keyboard may leave less room than the controls.
                  final page = Column(children: [...controls, ...content]);
                  final minimum = map ? 410.0 : 350.0;
                  if (bounds.maxHeight >= minimum) return page;
                  return SingleChildScrollView(
                    child: SizedBox(height: minimum, child: page),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
