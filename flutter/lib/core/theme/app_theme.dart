import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_typography.dart';
import 'theme_choice.dart';

/// Builds the Material 3 [ThemeData] for the two variants, mirroring `Theme.kt`
/// (DarkColorScheme / LightColorScheme + OrbitShapes). Brand consistency is used
/// over Material You dynamic color, exactly like the original.
class AppTheme {
  AppTheme._();

  /// App-wide corner radius scale for the premium, soft-edged look (`OrbitShapes`).
  static const RoundedRectangleBorder extraSmall = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10)));
  static const RoundedRectangleBorder small = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14)));
  static const RoundedRectangleBorder medium = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20)));
  static const RoundedRectangleBorder large = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(28)));
  static const RoundedRectangleBorder extraLarge = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(36)));

  static const darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.orbitCyan, // glowing cyan
    onPrimary: Color(0xFF052A33), // dark teal for contrast on cyan
    primaryContainer: Color(0xFF0E3A45),
    onPrimaryContainer: Color(0xFFB8F5FF),
    secondary: AppColors.orbitMagenta, // silver
    onSecondary: AppColors.spaceBackground,
    secondaryContainer: AppColors.spaceSurfaceVariant,
    onSecondaryContainer: AppColors.orbitMagenta,
    tertiary: AppColors.orbitViolet, // cobalt
    onTertiary: Color(0xFFFFFFFF),
    error: Color(0xFFFF6B6B),
    onError: Color(0xFF000000),
    background: AppColors.spaceBackground,
    onBackground: AppColors.spaceOnSurface,
    surface: AppColors.spaceSurface,
    onSurface: AppColors.spaceOnSurface,
    surfaceVariant: AppColors.spaceSurfaceVariant,
    onSurfaceVariant: AppColors.spaceOnSurfaceMuted,
    outline: AppColors.spaceOutline,
    outlineVariant: AppColors.spaceOutline,
  );

  static const lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.dayPrimary,
    onPrimary: AppColors.daySurface,
    primaryContainer: AppColors.dayPrimaryContainer,
    onPrimaryContainer: AppColors.dayOnPrimaryContainer,
    secondary: AppColors.daySecondary,
    onSecondary: AppColors.daySurface,
    secondaryContainer: AppColors.daySecondaryContainer,
    onSecondaryContainer: AppColors.dayOnSurface,
    tertiary: AppColors.dayTertiary,
    onTertiary: AppColors.daySurface,
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    background: AppColors.dayBackground,
    onBackground: AppColors.dayOnSurface,
    surface: AppColors.daySurface,
    onSurface: AppColors.dayOnSurface,
    surfaceVariant: AppColors.daySurfaceVariant,
    onSurfaceVariant: AppColors.dayOnSurfaceMuted,
    outline: AppColors.dayOutline,
    outlineVariant: AppColors.dayOutline,
  );

  static ThemeData dark() => _build(darkScheme);
  static ThemeData light() => _build(lightScheme);

  /// Theme-aware accent gradient for prominent surfaces (play button). Derives from the
  /// active color scheme so every theme (brand + character) stays visually consistent.
  static LinearGradient accentGradient(ColorScheme s) => LinearGradient(
        colors: [s.primary, s.tertiary],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  /// Theme-aware brand wordmark colors (logo text). Reads well on both light & dark schemes.
  static List<Color> wordmarkColors(ColorScheme s) => [s.primary, s.tertiary, s.secondary];

  // ── Character theme schemes ────────────────────────────────────────────────
  static const feminine1Scheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.fem1Primary,
    onPrimary: Colors.white,
    primaryContainer: AppColors.fem1PrimaryContainer,
    onPrimaryContainer: AppColors.fem1OnPrimaryContainer,
    secondary: AppColors.fem1Secondary,
    onSecondary: Colors.white,
    secondaryContainer: AppColors.fem1SurfaceVariant,
    onSecondaryContainer: AppColors.fem1OnSurface,
    tertiary: AppColors.fem1Tertiary,
    onTertiary: Colors.white,
    error: Color(0xFFB3261E),
    onError: Colors.white,
    background: AppColors.fem1Background,
    onBackground: AppColors.fem1OnSurface,
    surface: AppColors.fem1Surface,
    onSurface: AppColors.fem1OnSurface,
    surfaceVariant: AppColors.fem1SurfaceVariant,
    onSurfaceVariant: AppColors.fem1OnSurfaceMuted,
    outline: AppColors.fem1Outline,
    outlineVariant: AppColors.fem1Outline,
  );

  static const feminine2Scheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.fem2Primary,
    onPrimary: Color(0xFF3A1E30),
    primaryContainer: AppColors.fem2PrimaryContainer,
    onPrimaryContainer: AppColors.fem2OnPrimaryContainer,
    secondary: AppColors.fem2Secondary,
    onSecondary: Color(0xFF241A2E),
    secondaryContainer: AppColors.fem2SurfaceVariant,
    onSecondaryContainer: AppColors.fem2OnSurface,
    tertiary: AppColors.fem2Tertiary,
    onTertiary: Colors.white,
    error: Color(0xFFFF8AA8),
    onError: Colors.black,
    background: AppColors.fem2Background,
    onBackground: AppColors.fem2OnSurface,
    surface: AppColors.fem2Surface,
    onSurface: AppColors.fem2OnSurface,
    surfaceVariant: AppColors.fem2SurfaceVariant,
    onSurfaceVariant: AppColors.fem2OnSurfaceMuted,
    outline: AppColors.fem2Outline,
    outlineVariant: AppColors.fem2Outline,
  );

  static const gentle1Scheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.gen1Primary,
    onPrimary: Colors.white,
    primaryContainer: AppColors.gen1PrimaryContainer,
    onPrimaryContainer: AppColors.gen1OnPrimaryContainer,
    secondary: AppColors.gen1Secondary,
    onSecondary: Colors.white,
    secondaryContainer: AppColors.gen1SurfaceVariant,
    onSecondaryContainer: AppColors.gen1OnSurface,
    tertiary: AppColors.gen1Tertiary,
    onTertiary: Colors.white,
    error: Color(0xFFB3261E),
    onError: Colors.white,
    background: AppColors.gen1Background,
    onBackground: AppColors.gen1OnSurface,
    surface: AppColors.gen1Surface,
    onSurface: AppColors.gen1OnSurface,
    surfaceVariant: AppColors.gen1SurfaceVariant,
    onSurfaceVariant: AppColors.gen1OnSurfaceMuted,
    outline: AppColors.gen1Outline,
    outlineVariant: AppColors.gen1Outline,
  );

  static const gentle2Scheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.gen2Primary,
    onPrimary: Colors.white,
    primaryContainer: AppColors.gen2PrimaryContainer,
    onPrimaryContainer: AppColors.gen2OnPrimaryContainer,
    secondary: AppColors.gen2Secondary,
    onSecondary: Color(0xFF0B1120),
    secondaryContainer: AppColors.gen2SurfaceVariant,
    onSecondaryContainer: AppColors.gen2OnSurface,
    tertiary: AppColors.gen2Tertiary,
    onTertiary: Colors.white,
    error: Color(0xFFFF6B6B),
    onError: Colors.black,
    background: AppColors.gen2Background,
    onBackground: AppColors.gen2OnSurface,
    surface: AppColors.gen2Surface,
    onSurface: AppColors.gen2OnSurface,
    surfaceVariant: AppColors.gen2SurfaceVariant,
    onSurfaceVariant: AppColors.gen2OnSurfaceMuted,
    outline: AppColors.gen2Outline,
    outlineVariant: AppColors.gen2Outline,
  );

  /// Resolve a [ThemeSpec] for a [ThemeChoice]. `system` uses the platform brightness to
  /// pick the standard Light/Dark spec (no starfield).
  static ThemeSpec specFor(ThemeChoice choice, {Brightness platformBrightness = Brightness.light}) {
    switch (choice) {
      case ThemeChoice.system:
        final dark = platformBrightness == Brightness.dark;
        return ThemeSpec(data: _build(dark ? darkScheme : lightScheme), showStars: false, isDark: dark);
      case ThemeChoice.light:
        return ThemeSpec(data: _build(lightScheme), showStars: false, isDark: false);
      case ThemeChoice.dark:
        return ThemeSpec(data: _build(darkScheme), showStars: false, isDark: true);
      case ThemeChoice.orbit1:
        // Signature Music Orbit — light + starfield (the current brand look).
        return ThemeSpec(data: _build(lightScheme), showStars: true, isDark: false);
      case ThemeChoice.orbit2:
        // Signature Music Orbit — dark + starfield.
        return ThemeSpec(data: _build(darkScheme), showStars: true, isDark: true);
      case ThemeChoice.feminine1:
        return ThemeSpec(data: _build(feminine1Scheme), showStars: false, isDark: false);
      case ThemeChoice.feminine2:
        return ThemeSpec(data: _build(feminine2Scheme), showStars: false, isDark: false);
      case ThemeChoice.gentle1:
        return ThemeSpec(data: _build(gentle1Scheme), showStars: false, isDark: true);
      case ThemeChoice.gentle2:
        return ThemeSpec(data: _build(gentle2Scheme), showStars: false, isDark: true);
    }
  }

  static ThemeData _build(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.background,
      canvasColor: scheme.background,
      splashFactory: InkSparkle.splashFactory,
      textTheme: AppTypography.textTheme(scheme.brightness),
      // Root surface tint so a transparent Scaffold never reveals the black window (Light-Mode "black bleed").
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        foregroundColor: scheme.onSurface,
        titleTextStyle: AppTypography.textTheme(scheme.brightness).titleLarge?.copyWith(
              color: scheme.onSurface,
            ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: medium,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceVariant,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
        trackHeight: 4,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? scheme.primary : (isDark ? const Color(0xFFB8C0CF) : Colors.white),
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? scheme.primary.withValues(alpha: 0.5) : scheme.surfaceVariant,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(shape: medium),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: scheme.primary),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? AppColors.spaceSurface : scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: large,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: isDark ? AppColors.spaceSurfaceHigh : scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: small,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? AppColors.spaceSurfaceHigh : AppColors.dayOnSurface,
        contentTextStyle: TextStyle(color: isDark ? AppColors.spaceOnSurface : Colors.white),
        shape: small,
      ),
    );
  }
}
