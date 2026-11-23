import 'package:flutter/material.dart';

/// Color scheme definitions for light and dark themes
///
/// This file contains the ColorScheme definitions used throughout the app.
/// Separated from theme.dart for better organization and maintainability.
class ThemeColors {
  /// The LihLih orange of every filled button, switch and floating button
  /// (the owner's pick, 2026-11-23: #B8470F read as maroon, the logo's
  /// #FF8A33 too light).
  static const Color brandOrange = Color(0xFFE5641A);

  /// Small orange text, or white text on orange, on a light chip.
  static const Color brandOrangeOnLight = Color(0xFFA33E0C);

  /// Green for good news on the page: Material's green reads at 2.8:1 on cream.
  static Color success(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF81C784)
      : const Color(0xFF1B5E20);

  /// Blue for information on the page: Material's blue reads at 3:1 on cream.
  static Color info(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF90CAF9)
      : const Color(0xFF1565C0);

  /// A status color (Colors.green, Colors.red...) readable as text or icon on
  /// the page or on its own faint tint: its 900 shade in light mode (the
  /// deeper brand orange for the oranges), its 200 shade in dark mode.
  static Color readable(BuildContext context, Color color) {
    if (color is! MaterialColor) return color;
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (dark) return color.shade200;
    const oranges = [Colors.orange, Colors.amber, Colors.deepOrange, Colors.yellow];
    return oranges.contains(color) ? brandOrangeOnLight : color.shade900;
  }
  // Light mode fill color for text fields and cards
  static Color getLightFillColor() => const Color(0xFFFEF6E6);

  /// Light theme color scheme
  static ColorScheme lightScheme() {
    return const ColorScheme(
      brightness: Brightness.light,

      // Primary: the deepened brand orange, readable as text on cream and
      // under white text (the old #FFB870 read at 1.6:1 as text)
      primary: brandOrange,
      surfaceTint: brandOrange,

      // White on the brand orange
      onPrimary: Color(0xFFFFFFFF),

      // Container that complements primary (darker orange for solid controls)
      primaryContainer: Color(0xFFFF8A33),
      onPrimaryContainer: Color(0xFFFFFFFF),

      // Secondary - warm brown for accents
      secondary: Color(0xFF8E5A2F),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFFFD9B0),
      onSecondaryContainer: Color(0xFF4B2B12),

      // Tertiary - muted olive accent (freshness / small accent)
      tertiary: Color(0xFF6B7A00),
      onTertiary: Color(0xFFFFFFFF),
      tertiaryContainer: Color(0xFFDDEB4E),
      onTertiaryContainer: Color(0xFF2B3000),

      // Error
      error: Color(0xFFBA1A1A),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFFFDAD6),
      onErrorContainer: Color(0xFF93000A),

      // Surfaces / background (warm cream family)
      surface: Color(0xFFFEF8F1),
      onSurface: Color(0xFF231A11),
      onSurfaceVariant: Color(0xFF554434),

      // Outlines / variants
      outline: Color(0xFF887361),
      outlineVariant: Color(0xFFDBC2AD),

      // Misc
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFF392E25),

      // Inverse / fixed colors (useful for elevated surfaces or tone-contrasts)
      inversePrimary: Color(0xFFFF8A33),

      primaryFixed: Color(0xFFFFE5CC),
      onPrimaryFixed: Color(0xFF2C1600),
      primaryFixedDim: Color(0xFFFFB870),
      onPrimaryFixedVariant: Color(0xFF6A3E00),

      secondaryFixed: Color(0xFFFFE5CC),
      onSecondaryFixed: Color(0xFF2C1600),
      secondaryFixedDim: Color(0xFFF6BB81),
      onSecondaryFixedVariant: Color(0xFF663D0E),

      tertiaryFixed: Color(0xFFDDEB4E),
      onTertiaryFixed: Color(0xFF1A1E00),
      tertiaryFixedDim: Color(0xFFC0D033),
      onTertiaryFixedVariant: Color(0xFF444B00),

      // Surface container steps (subtle warm layers)
      surfaceDim: Color(0xFFE9D7C9),
      surfaceBright: Color(0xFFFEF8F1),
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFFFF1E7),
      surfaceContainer: Color(0xFFFDEBDC),
      surfaceContainerHigh: Color(0xFFF7E5D7),
      surfaceContainerHighest: Color(0xFFF1DFD1),
    );
  }

  /// Dark theme color scheme
  static ColorScheme darkScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,

      // The same button orange as in light mode, white on it (the owner's
      // ask, 2026-11-23: the pale peach is gone); on black it reads at 6:1
      primary: brandOrange,
      surfaceTint: Color(0xFFFFB870),
      onPrimary: Color(0xFFFFFFFF),
      // Container used for stronger primary surfaces (darker warm brown)
      primaryContainer: Color(0xFF7A3F00),
      onPrimaryContainer: Color(0xFFFFFFFF),

      // Secondary (warm beige / peach accents)
      secondary: Color(0xFFFFD9B0),
      onSecondary: Color(0xFF3B2310),
      secondaryContainer: Color(0xFF6A3F1D),
      onSecondaryContainer: Color(0xFFFFF8F5),

      // Tertiary (muted olive/fresh accent tuned for dark)
      tertiary: Color(0xFFDDEB4E),
      onTertiary: Color(0xFF1A1E00),
      tertiaryContainer: Color(0xFF444B00),
      onTertiaryContainer: Color(0xFFFFF8F5),

      // Error
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      errorContainer: Color(0xFF93000A),
      onErrorContainer: Color(0xFFFFDAD6),

      // Surfaces / background (pure black)
      surface: Color(0xFF000000),
      onSurface: Color(0xFFFFFFFF),
      onSurfaceVariant: Color(0xFFCCCCCC),

      // Outlines / variants
      outline: Color(0xFFA18C83),
      outlineVariant: Color(0xFF53433C),

      // Misc
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFFEEE0DA),

      // Inverse / fixed colors
      inversePrimary: Color(0xFFFF8A33),

      primaryFixed: Color(0xFFFFDBCB),
      onPrimaryFixed: Color(0xFF341100),
      primaryFixedDim: Color(0xFFFFB691),
      onPrimaryFixedVariant: Color(0xFF733510),

      secondaryFixed: Color(0xFFFFDBCB),
      onSecondaryFixed: Color(0xFF2E1507),
      secondaryFixedDim: Color(0xFFECBCA5),
      onSecondaryFixedVariant: Color(0xFF603F2D),

      tertiaryFixed: Color(0xFFE7E887),
      onTertiaryFixed: Color(0xFF121200),
      tertiaryFixedDim: Color(0xFFCBD033),
      onTertiaryFixedVariant: Color(0xFF383800),

      // Subtle surface steps for depth on dark backgrounds
      surfaceDim: Color(0xFF000000),
      surfaceBright: Color(0xFF1A1A1A),
      surfaceContainerLowest: Color(0xFF000000),
      surfaceContainerLow: Color(0xFF0D0D0D),
      surfaceContainer: Color(0xFF1A1A1A),
      surfaceContainerHigh: Color(0xFF262626),
      surfaceContainerHighest: Color(0xFF333333),
    );
  }
}
