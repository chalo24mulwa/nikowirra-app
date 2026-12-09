import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Brand colors ported 1:1 from WIRRA's web theme (src/app/globals.css
/// `@theme inline` block) so NikoWirra looks identical to the website.
class WirraColors {
  WirraColors._();

  static const navy = Color(0xFF0B1F3A);
  static const navyDark = Color(0xFF061329);
  static const navyLight = Color(0xFF15335C);
  static const orange = Color(0xFFF4791E);
  static const gold = Color(0xFFFFC23C);
  static const foreground = Color(0xFF0B1527);

  /// Matches the web CTA button gradient (orange -> gold, 90deg).
  static const ctaGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [orange, gold],
  );

  /// Matches the web hero gradient (navy -> navyLight -> orange, 135deg).
  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navy, navyLight, orange],
    stops: [0.0, 0.55, 1.0],
  );

  /// Website convention: a base color at reduced opacity for text hierarchy
  /// (e.g. `text-navy/60`). Mirrors Color.withValues(alpha:) call sites.
  static Color navyAlpha(double alpha) => navy.withValues(alpha: alpha);
}

/// Website card convention: `rounded-2xl border border-black/5 bg-white
/// shadow-sm`. Radius/border/shadow constants shared by WirraCard and any
/// widget (shell sidebar, dropdowns) that needs the identical surface.
class WirraSurface {
  WirraSurface._();

  static const radius = 16.0; // rounded-2xl
  static const pillRadius = 999.0; // rounded-full
  static final border = Border.all(color: Colors.black.withValues(alpha: 0.05));
  static final shadow = [
    BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 6, offset: const Offset(0, 1)),
  ];
  static final shadowMd = [
    BoxShadow(color: Colors.black.withValues(alpha: 0.10), blurRadius: 14, offset: const Offset(0, 4)),
  ];
}

ThemeData buildWirraTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: WirraColors.navy,
    primary: WirraColors.navy,
    secondary: WirraColors.orange,
    tertiary: WirraColors.gold,
    brightness: Brightness.light,
  );

  // Geist is WIRRA's web font (next/font/google), available on Google
  // Fonts — see src/app/layout.tsx. google_fonts bundles/fetches it so the
  // app's typography matches the website's weight/size scale exactly.
  final base = GoogleFonts.geistTextTheme();
  final textTheme = base.copyWith(
    displaySmall: base.displaySmall?.copyWith(fontWeight: FontWeight.w800, color: WirraColors.navy), // hero H1
    headlineSmall: base.headlineSmall?.copyWith(fontWeight: FontWeight.w700, color: WirraColors.navy), // section/dashboard H1
    titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: WirraColors.navy), // card titles
    bodyMedium: base.bodyMedium?.copyWith(color: WirraColors.foreground),
    bodySmall: base.bodySmall?.copyWith(color: WirraColors.navyAlpha(0.6)), // meta/caption text
    labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w600), // button labels
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: Colors.white,
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white.withValues(alpha: 0.9),
      foregroundColor: WirraColors.navy,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.titleMedium?.copyWith(fontSize: 18),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: WirraColors.orange,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(WirraSurface.pillRadius)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: WirraColors.navy),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(WirraSurface.radius),
        side: BorderSide(color: Colors.black.withValues(alpha: 0.05)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: WirraColors.navy.withValues(alpha: 0.15)),
      ),
    ),
  );
}
