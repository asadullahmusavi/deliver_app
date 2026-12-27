import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/carrier_color.dart';
import '../../../shared/widgets/oman_route_map.dart';
import '../domain/oman_place.dart';

export '../domain/oman_place.dart' show Place;

class PlacePicker extends StatefulWidget {
  const PlacePicker(this.loc, this.link, {this.title, super.key});
  final String? title;
  final AppLocaleController loc;
  final bool link;

  @override
  State<PlacePicker> createState() => _PlacePickerState();
}

class _PlacePickerState extends State<PlacePicker> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    final result = Place.coordinates(query);
    final matches = result.isNotEmpty
        ? result
        : widget.link
            ? const <Place>[]
            : Place.search(query, arabic: widget.loc.isArabic);
    return AlertDialog(
      scrollable: true,
      title: Text(
          widget.title ?? tr(widget.link ? 'location_link' : 'search_by_name')),
      content: SizedBox(
          width: 380,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
                autofocus: true,
                onChanged: (value) => setState(() => query = value.trim()),
                decoration: InputDecoration(
                    hintText: widget.link
                        ? '23.613, 58.484'
                        : tr('place_search_hint'))),
            if (result.length > 1) Text(tr('choose_map_point')),
            if (matches.isEmpty)
              Text(tr(Place.outsideRegion(query)
                  ? 'outside_booking_area'
                  : widget.link ? 'coordinates_hint' : 'place_no_matches')),
            for (final place in matches)
              ListTile(
                  title: Text(place.name),
                  subtitle: place.alternative == null
                      ? null
                      : Text(place.alternative!),
                  onTap: () => Navigator.pop(context, place)),
          ])),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context), child: Text(tr('close')))
      ],
    );
  }
}

List<OmanBranchPin> demoPins(LatLng target, String selected) {
  const points = {
    'Genakom VIP': LatLng(23.588, 58.383),
    'Daleeli': LatLng(23.592, 58.421),
    'Masar': LatLng(23.585, 58.459),
    'Wasalli': LatLng(23.622, 58.475),
    'Asyad': LatLng(23.597, 58.55),
  };
  const distance = Distance();
  return [
    for (final entry in points.entries)
      OmanBranchPin(
          id: entry.key,
          name: entry.key,
          code: entry.key[0],
          point: entry.value,
          color: carrierColor(entry.key),
          isSelected: selected == entry.key,
          distanceKm: distance(target, entry.value) / 1000),
  ];
}
