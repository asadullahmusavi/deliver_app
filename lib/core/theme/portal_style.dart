import 'package:flutter/material.dart';

/// Shared dimensions keep the navigation clear of the map and order panel.
class PortalStyle {
  const PortalStyle._();
  static const ink = Color(0xFF101E46);
  static const muted = Color(0xFF61708D);
  static const blue = Color(0xFF2563EB);
  static const gold = Color(0xFFFFA526);
  static const mist = Color(0xFFF2F5FB);
  static const line = Color(0xFFE3E9F3);
  static const night = Color(0xFF070F29);
  static const panelWidth = 414.0;
  static const dockSpace = 98.0;
  static const header = 76.0;
  static const shadow = [
    BoxShadow(color: Color(0x1B0B2351), blurRadius: 28, offset: Offset(0, 9)),
    BoxShadow(color: Color(0x090A1A44), blurRadius: 6, offset: Offset(0, 2)),
  ];
  static const navy = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B173F), Color(0xFF1A3676)],
  );

  static bool sidePanel(Size size) =>
      size.width >= 940 || (size.width >= 680 && size.height < 540);
}
