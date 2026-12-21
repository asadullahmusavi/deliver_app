import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

class PortalTiles extends StatelessWidget {
 const PortalTiles({super.key});
 @override
 Widget build(BuildContext context)=>ColorFiltered(
                colorFilter: const ColorFilter.matrix(<double>[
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
