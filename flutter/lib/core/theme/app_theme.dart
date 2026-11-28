import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_typography.dart';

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
