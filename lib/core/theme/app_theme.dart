import 'package:flutter/material.dart';

/// Tema gelap iOS-premium "Auralys" Jaylircy (tanpa blur/BackdropFilter).
///
/// Palet:
///   background  #08080C  (base, dengan glow ambient radial)
///   surface     #14141B  (kartu)
///   group       #171720  (grup iOS inset)
///   surfaceUp   #1B1B24  (surface lebih terang)
///   seed        #7C3AED / accentPurple #8B5CF6
///   accent2     #22D3EE  (cyan)
///   text        #FFFFFF / #9A9AA8 / #6E6E7A
///
/// Tidak ada Border.all tebal di kartu; pemisah pakai garis tipis #24242E.
/// Transparansi memakai warna hex alpha (bukan Opacity widget di list).
abstract class AppTheme {
  static const Color background = Color(0xFF08080C);
  static const Color surface = Color(0xFF14141B);
  static const Color surfaceElevated = Color(0xFF1B1B24);
  static const Color group = Color(0xFF171720);
  static const Color insetGroup = Color(0xFF15151C);
  static const Color dockSurface = Color(0xDD15151D);

  static const Color seed = Color(0xFF7C3AED);
  static const Color accentPurple = Color(0xFF8B5CF6);
  static const Color accent2 = Color(0xFF22D3EE);

  static const Color glassSurface = Color(0xDD15151D);
  static const Color glassBorder = Color(0x1AFFFFFF);
  static const Color glassGradientStart = Color(0x14FFFFFF);
  static const Color glassGradientEnd = Color(0x00000000);

  static const Color textOnDark = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9A9AA8);
  static const Color textMuted = Color(0xFF6E6E7A);
  static const Color divider = Color(0xFF24242E);
  static const Color chipSurface = Color(0xFF1A1A22);

  static const Color skeleton = Color(0xFF16161E);

  static const double cardRadius = 18.0;
  static const double groupRadius = 22.0;
  static const double albumRadius = 16.0;
  static const double smallRadius = 12.0;
  static const double pillRadius = 999.0;

  /// Tipografi iOS (system font, weight + tracking jelas).
  static const TextStyle largeTitle = TextStyle(
    color: textOnDark,
    fontSize: 34,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.5,
    height: 1.1,
  );
  static const TextStyle sectionTitle = TextStyle(
    color: textOnDark,
    fontSize: 21,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.3,
    height: 1.2,
  );
  static const TextStyle cardTitle = TextStyle(
    color: textOnDark,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
  );
  static const TextStyle subtitle = TextStyle(
    color: textSecondary,
    fontSize: 12,
    height: 1.3,
  );
  static const TextStyle small = TextStyle(
    color: textMuted,
    fontSize: 11,
    height: 1.3,
  );

  /// Tema Material 3 gelap + elemen Cupertino (search/refresh/nav).
  static ThemeData get dark {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
    ).copyWith(
      surface: surface,
      onSurface: textOnDark,
      primary: accentPurple,
      secondary: accent2,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      cardColor: surface,
      dividerColor: divider,
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: textOnDark,
          fontWeight: FontWeight.bold,
          fontSize: 34,
          letterSpacing: -0.5,
        ),
        titleLarge: TextStyle(
          color: textOnDark,
          fontWeight: FontWeight.bold,
          fontSize: 21,
          letterSpacing: -0.3,
        ),
        titleMedium: TextStyle(
          color: textOnDark,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        bodyLarge: TextStyle(color: textOnDark, fontSize: 15),
        bodyMedium: TextStyle(color: textSecondary, fontSize: 13),
        labelLarge: TextStyle(
          color: textOnDark,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentPurple,
          foregroundColor: textOnDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(pillRadius),
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textOnDark,
          side: const BorderSide(color: glassBorder, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(pillRadius),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: divider, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: divider, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: accentPurple, width: 1.5),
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

  /// Panel glass transparan (tanpa blur, tanpa border tebal).
  static BoxDecoration get glassDecoration => BoxDecoration(
        color: glassSurface,
        borderRadius: BorderRadius.circular(groupRadius),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[glassGradientStart, glassGradientEnd],
          stops: <double>[0.0, 0.3],
        ),
      );

  /// Kartu list tanpa outline (hanya fill + radius).
  static BoxDecoration get cardDecoration => BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(cardRadius),
      );

  /// Grup iOS inset (radius besar, fill, tanpa border).
  static BoxDecoration get groupDecoration => BoxDecoration(
        color: group,
        borderRadius: BorderRadius.circular(groupRadius),
      );

  /// Warna teks primer di latar gelap.
  static Color get onBackground => textOnDark;

  /// Warna teks sekunder di latar gelap.
  static Color get onBackgroundSecondary => textSecondary;
}
