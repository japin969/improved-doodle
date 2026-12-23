import 'package:flutter/material.dart';

/// Tema gelap iOS-style "glass" Jaylircy (tanpa blur/BackdropFilter).
///
/// Palet wajib:
///   background  0xFF0D0D12  (hitam kehitam-an, latar utama)
///   surface     0xFF1A1A24  (kartu/panel glass)
///   seed        0xFF7C3AED  (ungu aksen utama)
///   accent2     0xFF22D3EE  (cyan aksen sekunder)
///
/// Semua "transparansi" dicapai dengan warna hex alpha + border tipis +
/// gradient highlight halus — TIDAK pakai BackdropFilter/ImageFiltered/blur.
abstract class AppTheme {
  static const Color background = Color(0xFF0D0D12);
  static const Color surface = Color(0xFF1A1A24);
  static const Color surfaceElevated = Color(0xFF242430);
  static const Color seed = Color(0xFF7C3AED);
  static const Color accent2 = Color(0xFF22D3EE);

  static const Color glassSurface = Color(0xCC0D0D12);
  static const Color glassBorder = Color(0x1AFFFFFF);
  static const Color glassGradientStart = Color(0x14FFFFFF);
  static const Color glassGradientEnd = Color(0x00000000);

  static const Color textOnDark = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8A8A99);
  static const Color textMuted = Color(0xFF5C5C6E);

  static const double cardRadius = 16.0;
  static const double pillRadius = 20.0;
  static const double albumRadius = 16.0;

  /// Tema Material 3 gelap + elemen Cupertino (search/refresh/nav).
  static ThemeData get dark {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
    ).copyWith(
      surface: surface,
      onSurface: textOnDark,
      primary: seed,
      secondary: accent2,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      cardColor: surface,
      dividerColor: glassBorder,
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: textOnDark, fontWeight: FontWeight.bold),
        displayMedium:
            TextStyle(color: textOnDark, fontWeight: FontWeight.bold),
        titleLarge: TextStyle(
            color: textOnDark, fontWeight: FontWeight.w700, fontSize: 18),
        titleMedium: TextStyle(
            color: textOnDark, fontWeight: FontWeight.w600, fontSize: 16),
        bodyLarge: TextStyle(color: textOnDark, fontSize: 16),
        bodyMedium: TextStyle(color: textSecondary, fontSize: 14),
        labelLarge: TextStyle(
            color: textOnDark, fontWeight: FontWeight.w600, fontSize: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: seed,
          foregroundColor: textOnDark,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(pillRadius)),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textOnDark,
          side: const BorderSide(color: glassBorder, width: 1),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(pillRadius)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(pillRadius),
          borderSide: const BorderSide(color: glassBorder, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(pillRadius),
          borderSide: const BorderSide(color: glassBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(pillRadius),
          borderSide: const BorderSide(color: seed, width: 1.5),
        ),
        hintStyle: const TextStyle(color: textMuted),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }

  /// Dekorasi "glass container" reusable (kartu/panel tanpa blur).
  static BoxDecoration get glassDecoration => BoxDecoration(
        color: glassSurface,
        borderRadius: BorderRadius.circular(cardRadius),
        border: Border.all(color: glassBorder, width: 1),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [glassGradientStart, glassGradientEnd],
          stops: [0.0, 0.3],
        ),
      );

  /// Dekorasi kartu rata (tanpa gradient halus di atas, untuk daftar item).
  static BoxDecoration get cardDecoration => BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(cardRadius),
        border: Border.all(color: glassBorder, width: 1),
      );

  /// Warna teks primer di latar gelap.
  static Color get onBackground => textOnDark;

  /// Warna teks sekunder di latar gelap.
  static Color get onBackgroundSecondary => textSecondary;
}
