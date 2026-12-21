import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'portal_style.dart';

class AppTheme {
  const AppTheme._();

  static const fontFamily = 'Vazirmatn';

  static ThemeData assistant() => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: fontFamily,
      );

  static ThemeData light() {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.royalBlue,
      brightness: Brightness.light,
      surface: AppColors.lightBackground,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: scheme.copyWith(
        primary: PortalStyle.blue,
        onSurface: PortalStyle.ink,
        surface: Colors.white,
        onSurfaceVariant: PortalStyle.muted,
        outlineVariant: PortalStyle.line,
      ),
      dividerTheme:
          const DividerThemeData(color: PortalStyle.line, thickness: 1),
      dialogTheme: const DialogThemeData(
          backgroundColor: Colors.white, surfaceTintColor: Colors.transparent),
      bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: Colors.white, surfaceTintColor: Colors.transparent),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        backgroundColor: AppColors.lightBackground,
        foregroundColor: AppColors.navy,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 23,
          fontWeight: FontWeight.w900,
          color: AppColors.navy,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        labelStyle: const TextStyle(fontSize: 14, color: PortalStyle.muted),
        hintStyle: const TextStyle(fontSize: 14, color: PortalStyle.muted),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          textStyle: const TextStyle(
              fontFamily: fontFamily,
              fontWeight: FontWeight.w700,
              fontSize: 14),
          minimumSize: const Size(48, 48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      scaffoldBackgroundColor: AppColors.lightBackground,
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppColors.cardSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.borderLight),
        ),
      ),
    );
  }
}
