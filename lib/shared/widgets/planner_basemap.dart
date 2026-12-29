import 'package:flutter/widgets.dart';
import 'portal_tiles.dart';

const googleEnabled = false;

class PlannerBasemap extends StatelessWidget {
  const PlannerBasemap({required this.onFailure, super.key});
  final VoidCallback onFailure;
  @override
  Widget build(BuildContext context) => const PortalTiles(calm: true);
}
