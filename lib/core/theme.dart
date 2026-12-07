import 'package:flutter/material.dart';

/// Brand colors ported 1:1 from WIRRA's web theme (src/app/globals.css
/// `@theme inline` block) so NikoWirra looks identical to the website.
class WirraColors {
  WirraColors._();

  static const navy = Color(0xFF0B1F3A);
  static const navyDark = Color(0xFF061329);
  static const navyLight = Color(0xFF15335C);
  static const orange = Color(0xFFF4791E);
  static const gold = Color(0xFFFFC23C);

  /// Matches the web CTA button gradient (orange -> gold, 90deg).
  static const ctaGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [orange, gold],
  );

  /// Matches the web hero gradient (navy -> navyLight -> orange).
  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navy, navyLight, orange],
  );
}

ThemeData buildWirraTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: WirraColors.navy,
    primary: WirraColors.navy,
    secondary: WirraColors.orange,
    tertiary: WirraColors.gold,
    brightness: Brightness.light,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: WirraColors.navy,
      elevation: 0,
      centerTitle: false,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: WirraColors.orange,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: WirraColors.navy),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: WirraColors.navy.withValues(alpha: 0.15)),
      ),
    ),
    fontFamily: 'Roboto',
  );
}
