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
          primary: dark ? const Color(0xFF38BDF8) : const Color(0xFF0891B2),
          onPrimary: dark ? const Color(0xFF08202B) : Colors.white,
          primaryContainer: dark
              ? const Color(0xFF133A47)
              : const Color(0xFFE6F6FA),
          onPrimaryContainer: dark
              ? const Color(0xFFB5EEFA)
              : const Color(0xFF0A5C70),
          secondary: dark ? const Color(0xFF22D3EE) : const Color(0xFF0E7490),
          surface: dark ? const Color(0xFF13222B) : Colors.white,
          surfaceContainerLow: dark
              ? const Color(0xFF0F1B22)
              : const Color(0xFFF8FAFC),
          surfaceContainerHighest: dark
              ? const Color(0xFF1E323D)
              : const Color(0xFFE9F1F4),
          onSurface: dark ? const Color(0xFFEAF3F7) : const Color(0xFF0F2530),
          onSurfaceVariant: dark
              ? const Color(0xFF94A9B4)
              : const Color(0xFF566B76),
          error: dark ? const Color(0xFFFF8A8E) : const Color(0xFFE5484D),
          errorContainer: dark
              ? const Color(0xFF4C2024)
              : const Color(0xFFFEECEE),
          outlineVariant: dark
              ? const Color(0xFF243944)
              : const Color(0xFFE1EBEF),
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark
          ? const Color(0xFF0B151B)
          : const Color(0xFFF3F7F9),
      appBarTheme: AppBarTheme(
        backgroundColor: dark
            ? const Color(0xFF0B151B)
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
