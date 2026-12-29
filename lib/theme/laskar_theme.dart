import 'package:flutter/material.dart';

class LaskarColors {
  static const Color primary = Color(0xFF09090B);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF8F9FA);
  static const Color onSurface = Color(0xFF27272A);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color onSurfaceCard = Color(0xFF09090B);
  static const Color surfaceMuted = Color(0xFFF4F4F5);
  static const Color onSurfaceMuted = Color(0xFF6F6F78);
  static const Color outlineSubtle = Color(0xFFE4E4E7);
  static const Color outlineStrong = Color(0xFFA1A1AA);
  static const Color charcoalMid = Color(0xFF3F3F46);
}

ThemeData buildLaskarTheme() {
  const border = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(8)),
    borderSide: BorderSide(color: LaskarColors.outlineSubtle),
  );

  const focusedBorder = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(8)),
    borderSide: BorderSide(color: LaskarColors.primary, width: 1.5),
  );

  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: LaskarColors.surface,
    colorScheme: const ColorScheme.light(
      primary: LaskarColors.primary,
      onPrimary: LaskarColors.onPrimary,
      surface: LaskarColors.surface,
      onSurface: LaskarColors.onSurface,
      outline: LaskarColors.outlineSubtle,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: LaskarColors.surfaceCard,
      foregroundColor: LaskarColors.onSurfaceCard,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: Border(
        bottom: BorderSide(color: LaskarColors.outlineSubtle),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: LaskarColors.surfaceMuted,
      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      hintStyle: TextStyle(color: LaskarColors.onSurfaceMuted, fontSize: 14),
      border: border,
      enabledBorder: border,
      focusedBorder: focusedBorder,
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: Colors.red, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: LaskarColors.primary,
        foregroundColor: LaskarColors.onPrimary,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: LaskarColors.onSurfaceCard,
        backgroundColor: LaskarColors.surfaceCard,
        side: const BorderSide(color: LaskarColors.outlineSubtle),
        minimumSize: const Size.fromHeight(46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
  );
}