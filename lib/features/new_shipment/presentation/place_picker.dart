import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/theme/carrier_color.dart';
import '../../../core/localization/app_locale_controller.dart';
import '../../../shared/widgets/oman_route_map.dart';

class Place {
  const Place(this.name, this.point);
  final String name;
  final LatLng point;

  static Place? parse(String value) {
    final match = RegExp(r'(-?\d{1,2}(?:\.\d+)?)\s*,\s*(-?\d{1,3}(?:\.\d+)?)')
        .firstMatch(value.replaceAll(RegExp('%2[cC]'), ','));
    if (match == null) return null;
    final lat = double.parse(match[1]!);
    final lng = double.parse(match[2]!);
    if (lat < 16.3 || lat > 26.4 || lng < 51.8 || lng > 59.9) return null;
    return Place('$lat, $lng', LatLng(lat, lng));
  }
}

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
  static const places = [
    Place('Al Qurum, Bawshar', LatLng(23.613, 58.484)),
    Place('Bawshar', LatLng(23.556, 58.405)),
    Place('Al Khuwair', LatLng(23.588, 58.383)),
    Place('Ruwi', LatLng(23.597, 58.55)),
    Place('Sohar', LatLng(24.347, 56.708)),
    Place('Nizwa', LatLng(22.933, 57.533)),
    Place('Salalah', LatLng(17.019, 54.089)),
    Place('Sur', LatLng(22.567, 59.529)),
  ];

  @override
  Widget build(BuildContext context) {
    final tr = widget.loc.tr;
    final result = Place.parse(query);
    final matches = widget.link
        ? [if (result != null) result]
        : places
            .where((p) => p.name.toLowerCase().contains(query.toLowerCase()));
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
                    hintText: widget.link ? '23.613, 58.484' : 'Al Qurum')),
            if (matches.isEmpty)
              Text(tr(widget.link ? 'coordinates_hint' : 'empty')),
            for (final place in matches)
              ListTile(
                  title: Text(place.name),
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
