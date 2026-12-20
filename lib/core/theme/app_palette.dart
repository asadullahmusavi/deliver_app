import 'package:flutter/material.dart';

class CarrierSpec {
  const CarrierSpec(
    this.name,
    this.letter,
    this.color,
    this.soft,
    this.eta,
    this.baseOmr,
    this.hours,
  );

  final String name;
  final String letter;
  final Color color;
  final Color soft;
  final String eta;
  final double baseOmr;
  final int hours;
}

abstract final class AppPalette {
  static const Color navy = Color(0xFF0E1D4D);
  static const Color navy2 = Color(0xFF16265C);
  static const Color navy3 = Color(0xFF0B153A);
  static const Color ink = Color(0xFF1B2650);
  static const Color sub = Color(0xFF6B7490);
  static const Color faint = Color(0xFF9AA3BC);
  static const Color bg = Color(0xFFF4F6FB);
  static const Color surface = Colors.white;
  static const Color line = Color(0xFFE4E8F2);
  static const Color field = Color(0xFFF7F9FD);
  static const Color tabTrack = Color(0xFFE9EDF5);

  static const Color orange = Color(0xFFF5921E);
  static const Color orangeDeep = Color(0xFFC77414);
  static const Color orangeSoft = Color(0xFFFFF1E0);
  static const Color blue = Color(0xFF1E63E9);
  static const Color sky = Color(0xFF57A7FF);
  static const Color blueSoft = Color(0xFFE8F0FE);
  static const Color purple = Color(0xFF7C3AED);
  static const Color purpleSoft = Color(0xFFF1EAFE);
  static const Color teal = Color(0xFF0FA383);
  static const Color tealSoft = Color(0xFFE4F6F1);
  static const Color red = Color(0xFFE23D3D);
  static const Color redSoft = Color(0xFFFDEBEB);
  static const Color amber = Color(0xFFB26A08);
  static const Color amberSoft = Color(0xFFFFF3E2);

  static const Color land = Color(0xFFEBEFF7);
  static const Color sea = Color(0xFFD7E3F2);
  static const Color park = Color(0xFFDCEAD9);

  static const List<CarrierSpec> carriers = <CarrierSpec>[
    CarrierSpec('Genakom', 'G', orange, orangeSoft, 'Same day', 1.45, 10),
    CarrierSpec('Asyad', 'A', blue, blueSoft, '1-2 days', 1.75, 30),
    CarrierSpec('Wasalli', 'W', purple, purpleSoft, '1-2 days', 1.30, 26),
    CarrierSpec('Daleeli', 'D', teal, tealSoft, '2-3 days', 1.10, 50),
  ];

  static CarrierSpec carrierAt(int index) =>
      carriers[index.clamp(0, carriers.length - 1)];

  static ThemeData lightTheme() => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(seedColor: navy, primary: navy),
        splashColor: orange.withValues(alpha: 0.08),
        highlightColor: navy.withValues(alpha: 0.04),
        scrollbarTheme: ScrollbarThemeData(
          thumbColor: WidgetStateProperty.all(navy.withValues(alpha: 0.28)),
          thickness: WidgetStateProperty.all(5),
          radius: const Radius.circular(8),
          trackColor: WidgetStateProperty.all(navy.withValues(alpha: 0.05)),
        ),
        snackBarTheme: const SnackBarThemeData(
          backgroundColor: navy,
          contentTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
        ),
      );
}