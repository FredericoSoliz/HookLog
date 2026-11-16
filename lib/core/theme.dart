import 'package:flutter/material.dart';

/// Material 3 light and dark themes built from the brand colors.
class AppTheme {
  AppTheme._();

  static const Color seed = Color(0xFF006782);
  static const Color sand = Color(0xFFF3E2C7);
  static const Color coral = Color(0xFFB4532F);

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  /// Builds a theme for the given brightness from the seed color.
  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: colorScheme,
      appBarTheme: const AppBarTheme(centerTitle: false),
    );
  }
}
