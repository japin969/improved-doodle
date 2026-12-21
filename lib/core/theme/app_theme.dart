import 'package:flutter/material.dart';

/// Tema gelap Jaylircy (Material 3, tanpa blur).
///
/// Palet: seed ungu [0xFF7C3AED], background [0xFF0D0D12],
/// surface [0xFF1A1A24].
abstract class AppTheme {
  static const Color seed = Color(0xFF7C3AED);
  static const Color background = Color(0xFF0D0D12);
  static const Color surface = Color(0xFF1A1A24);

  static ThemeData get dark {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
    ).copyWith(surface: surface);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
    );
  }
}
