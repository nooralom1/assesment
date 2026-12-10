import 'package:flutter/material.dart';

abstract final class AppSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const radius = 18.0;
  static const iconTile = 48.0;
}

abstract final class AppTheme {
  static ThemeData of(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: const Color(0xFF0891B2),
          brightness: brightness,
        ).copyWith(
          primary: dark ? const Color(0xFF71D5EA) : const Color(0xFF087E9A),
          onPrimary: dark ? const Color(0xFF0F2530) : Colors.white,
          primaryContainer: dark
              ? const Color(0xFF153E49)
              : const Color(0xFFE6F6FA),
          onPrimaryContainer: dark
              ? const Color(0xFFB5EEFA)
              : const Color(0xFF0F5363),
          surface: dark ? const Color(0xFF14242D) : Colors.white,
          onSurface: dark ? const Color(0xFFE9F2F6) : const Color(0xFF0F2530),
          error: dark ? const Color(0xFFFFA4A7) : const Color(0xFFB3262D),
          errorContainer: dark
              ? const Color(0xFF55282D)
              : const Color(0xFFFDE8E9),
          outlineVariant: dark
              ? const Color(0xFF354850)
              : const Color(0xFFDDE7EB),
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark
          ? const Color(0xFF0D1921)
          : const Color(0xFFF5F8FA),
      appBarTheme: AppBarTheme(
        backgroundColor: dark
            ? const Color(0xFF0D1921)
            : const Color(0xFFF5F8FA),
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        side: BorderSide(color: scheme.outlineVariant),
        selectedColor: scheme.primaryContainer,
        backgroundColor: scheme.surface,
        labelPadding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpace.md),
        ),
      ),
    );
  }
}
