import 'package:flutter/material.dart';

/// The 9 selectable themes.
enum ThemeGroup { standard, orbit, character }

/// The 9 selectable themes.
///
/// - Standard group (clean, NO starfield): system, light, dark.
/// - Signature Music Orbit group (WITH cosmic starfield): orbit1 (light), orbit2 (dark).
/// - Character themes (clean UI, NO starfield, no ornaments): feminine1/2, gentle1/2.
enum ThemeChoice {
  system,
  light,
  dark,
  orbit1,
  orbit2,
  feminine1,
  feminine2,
  gentle1,
  gentle2;

  /// Only the two signature Music Orbit themes render the animated starfield.
  bool get showStars => this == ThemeChoice.orbit1 || this == ThemeChoice.orbit2;

  /// Which visual group this theme belongs to (drives the background treatment).
  ThemeGroup get group => switch (this) {
        ThemeChoice.system || ThemeChoice.light || ThemeChoice.dark => ThemeGroup.standard,
        ThemeChoice.orbit1 || ThemeChoice.orbit2 => ThemeGroup.orbit,
        _ => ThemeGroup.character,
      };

  /// Whether this choice is a dark surface (for text/icon contrast decisions).
  /// Character themes: Feminine 1 & Gentle 1 are LIGHT; Feminine 2 & Gentle 2 are DARK.
  /// `system` resolves against the platform brightness at runtime (see AppTheme).
  bool get isDarkSurface => switch (this) {
        ThemeChoice.dark ||
        ThemeChoice.orbit2 ||
        ThemeChoice.feminine2 ||
        ThemeChoice.gentle2 =>
          true,
        _ => false,
      };

  /// The value persisted to SharedPreferences (canonical = UPPER enum name).
  String get storageKey => name.toUpperCase();

  static ThemeChoice fromKey(String? key) {
    final upper = key?.toUpperCase();
    for (final c in ThemeChoice.values) {
      if (c.name.toUpperCase() == upper) return c;
    }
    // Back-compat with the earlier 3-value scheme.
    switch (upper) {
      case 'LIGHT':
        return ThemeChoice.light;
      case 'DARK':
        return ThemeChoice.dark;
      case 'SYSTEM':
      default:
        return ThemeChoice.system;
    }
  }
}

/// A resolved theme: the concrete [ThemeData] plus whether the starfield should render.
class ThemeSpec {
  const ThemeSpec({required this.data, required this.showStars, required this.isDark});
  final ThemeData data;
  final bool showStars;
  final bool isDark;
}
