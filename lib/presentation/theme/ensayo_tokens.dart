import 'package:flutter/material.dart';

/// V2 values shared by the light and dark themes. Colors stay in each theme.
abstract final class EnsayoFonts {
  static const display = 'Manrope';
  static const ui = 'Inter';
}

/// Corner radii from the V2 (Material 3 Expressive) shape scale.
abstract final class EnsayoRadius {
  static const small = 8.0;
  static const medium = 12.0;
  static const large = 16.0;
  static const largeIncreased = 20.0;
  static const extraLarge = 28.0;
  static const extraLargeIncreased = 32.0;
  static const hero = 44.0;
  static const full = 1000.0;
}

abstract final class EnsayoSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 28.0;
}

/// Manrope carries the big editorial numbers and headings; Inter does the
/// rest. Sizes come from the V2 Pencil frames.
TextTheme ensayoTextTheme(ColorScheme scheme) {
  TextStyle display(double size, double tracking) => TextStyle(
    fontFamily: EnsayoFonts.display,
    fontSize: size,
    fontWeight: FontWeight.w800,
    letterSpacing: tracking,
    height: 1.1,
    color: scheme.onSurface,
  );
  TextStyle ui(
    double size,
    FontWeight weight, {
    double tracking = 0,
    Color? color,
  }) => TextStyle(
    fontFamily: EnsayoFonts.ui,
    fontSize: size,
    fontWeight: weight,
    letterSpacing: tracking,
    color: color ?? scheme.onSurface,
  );

  return TextTheme(
    displayLarge: display(88, -4),
    // Sized so an HH:MM:SS timer still fits on one line at 390 pt.
    displayMedium: display(64, -2),
    displaySmall: display(44, 0),
    headlineLarge: display(42, -1),
    headlineMedium: display(34, -0.8),
    headlineSmall: display(24, 0),
    titleLarge: display(22, 0),
    titleMedium: ui(16, FontWeight.w700),
    titleSmall: ui(14, FontWeight.w700),
    bodyLarge: ui(16, FontWeight.w400),
    bodyMedium: ui(14, FontWeight.w400, tracking: 0.25),
    bodySmall: ui(12, FontWeight.w400, color: scheme.onSurfaceVariant),
    labelLarge: ui(14, FontWeight.w600, tracking: 0.1),
    labelMedium: ui(12, FontWeight.w500, tracking: 0.5),
    // Uppercase section labels and status pills.
    labelSmall: ui(
      11,
      FontWeight.w700,
      tracking: 1,
      color: scheme.onSurfaceVariant,
    ),
  );
}
