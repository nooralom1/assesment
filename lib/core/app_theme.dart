import 'package:flutter/material.dart';

abstract final class AppSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const radius = 20.0;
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
          primary: dark ? const Color(0xFF22B8D6) : const Color(0xFF0891B2),
          onPrimary: dark ? const Color(0xFF041A22) : Colors.white,
          primaryContainer: dark
              ? const Color(0xFF103744)
              : const Color(0xFFE6F6FA),
          onPrimaryContainer: dark
              ? const Color(0xFF9BE7F7)
              : const Color(0xFF0A5C70),
          secondary: dark ? const Color(0xFF0E7490) : const Color(0xFF0E7490),
          surface: dark ? const Color(0xFF11222C) : Colors.white,
          surfaceContainerLow: dark
              ? const Color(0xFF0C181F)
              : const Color(0xFFF8FAFC),
          surfaceContainerHighest: dark
              ? const Color(0xFF1A303B)
              : const Color(0xFFE9F1F4),
          onSurface: dark ? const Color(0xFFEBF4F8) : const Color(0xFF0F2530),
          onSurfaceVariant: dark
              ? const Color(0xFF8FA7B3)
              : const Color(0xFF566B76),
          error: dark ? const Color(0xFFFF8A8E) : const Color(0xFFE5484D),
          errorContainer: dark
              ? const Color(0xFF4C2024)
              : const Color(0xFFFEECEE),
          outlineVariant: dark
              ? const Color(0xFF1E333E)
              : const Color(0xFFE1EBEF),
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark
          ? const Color(0xFF081217)
          : const Color(0xFFF3F7F9),
      appBarTheme: AppBarTheme(
        backgroundColor: dark
            ? const Color(0xFF081217)
            : const Color(0xFFF3F7F9),
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        elevation: 0,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark
            ? const Color(0xFF1D313C)
            : const Color(0xFF0F2530),
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
