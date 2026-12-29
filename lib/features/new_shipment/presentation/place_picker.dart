import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/localization/app_locale_controller.dart';
import '../../../core/theme/carrier_color.dart';
import '../../../shared/widgets/oman_route_map.dart';
import '../data/pickup_book.dart';
import 'pickup_page.dart';

export '../domain/oman_place.dart' show Place;

/// Masar AI uses the same full-page address controls without access to saved slots.
class PlacePicker extends StatefulWidget {
  const PlacePicker(this.loc, this.link, {super.key});
  final AppLocaleController loc;
  final bool link;

  @override
  State<PlacePicker> createState() => _PlacePickerState();
}

class _PlacePickerState extends State<PlacePicker> {
  final book = PickupBook(demo: false);

  @override
  void dispose() {
    book.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PickupPage(
      loc: widget.loc,
      book: book,
      destination: true,
      center: const LatLng(23.556, 58.405),
      method: widget.link ? PickupMethod.link : PickupMethod.search);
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
