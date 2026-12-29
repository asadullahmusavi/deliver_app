import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

class PortalTiles extends StatelessWidget {
  const PortalTiles({this.calm = false, super.key});
  final bool calm;
  @override
  Widget build(BuildContext context) => ColorFiltered(
        colorFilter: calm
            ? const ColorFilter.matrix(<double>[
                .34,
                .20,
                .06,
                0,
                92,
                .10,
                .40,
                .10,
                0,
                95,
                .07,
                .19,
                .34,
                0,
                104,
                0,
                0,
                0,
                1,
                0
              ])
            : const ColorFilter.matrix(<double>[
                0.46,
                0.31,
                0.06,
                0,
                30,
                0.10,
                0.70,
                0.05,
                0,
                32,
                0.09,
                0.30,
                0.46,
                0,
                44,
                0,
                0,
                0,
                1,
                0,
              ]),
        child: TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.treends.delivery_portal',
          maxNativeZoom: 19,
        ),
      );
}
