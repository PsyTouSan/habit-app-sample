import 'package:flutter/material.dart';

/// Light and dark Material 3 themes.
///
/// Both schemes share a blue-green seed and a soft orange accent.
/// Surfaces stay off pure white and pure black so text keeps contrast.
abstract final class AppTheme {
  static const Color seed = Color(0xFF1F7A72);
  static const Color accent = Color(0xFFE09A62);

  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    ).copyWith(
      primary: isLight ? const Color(0xFF1F7A72) : const Color(0xFF8ED4CB),
      onPrimary: isLight ? const Color(0xFFF7FBFA) : const Color(0xFF062E2B),
      secondary: isLight ? accent : const Color(0xFFF0C09A),
      onSecondary: const Color(0xFF3D2918),
      surface: isLight ? const Color(0xFFF3F6F5) : const Color(0xFF1A2422),
      onSurface: isLight ? const Color(0xFF1C2422) : const Color(0xFFE6EEEC),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
    );
  }
}
