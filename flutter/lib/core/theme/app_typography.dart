import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography — mirrors the KMP `Type.kt`: Sora for headlines, Outfit for body.
/// `google_fonts` loads them at runtime (with a graceful fallback to the platform
/// sans-serif if offline), matching the Compose `GoogleFont.Provider` behaviour.
class AppTypography {
  AppTypography._();

  static TextTheme textTheme(Brightness brightness) {
    final base = ThemeData(brightness: brightness).textTheme;
    final body = GoogleFonts.outfitTextTheme(base);
    final headline = GoogleFonts.soraTextTheme(base);

    // Map the Google Font families onto the Material text roles used across the app,
    // preserving the exact sizes / weights / letter-spacing from Type.kt.
    return base
        .copyWith(
          displayLarge: headline.displayLarge?.copyWith(
            fontWeight: FontWeight.w800,
            fontSize: 40,
            letterSpacing: -0.5,
          ),
          headlineLarge: headline.headlineLarge?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 30,
            letterSpacing: -0.25,
          ),
          headlineMedium: headline.headlineMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 26,
          ),
          headlineSmall: headline.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 22,
          ),
          titleLarge: headline.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            letterSpacing: 0.1,
          ),
          titleMedium: body.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            letterSpacing: 0.15,
          ),
          titleSmall: body.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            letterSpacing: 0.1,
          ),
          bodyLarge: body.bodyLarge?.copyWith(
            fontWeight: FontWeight.w400,
            fontSize: 16,
            letterSpacing: 0.3,
          ),
          bodyMedium: body.bodyMedium?.copyWith(
            fontWeight: FontWeight.w400,
            fontSize: 14,
            letterSpacing: 0.25,
          ),
          bodySmall: body.bodySmall?.copyWith(
            fontWeight: FontWeight.w400,
            fontSize: 12,
            letterSpacing: 0.4,
          ),
          labelLarge: body.labelLarge?.copyWith(
            fontWeight: FontWeight.w500,
            fontSize: 14,
            letterSpacing: 0.1,
          ),
          labelMedium: body.labelMedium?.copyWith(
            fontWeight: FontWeight.w500,
            fontSize: 12,
            letterSpacing: 0.5,
          ),
          labelSmall: body.labelSmall?.copyWith(
            fontWeight: FontWeight.w500,
            fontSize: 11,
            letterSpacing: 0.5,
          ),
        );
  }

  /// The headline (Sora) family for brand wordmarks, matching `headlineFontFamily`.
  static TextStyle brandWordmark({required double fontSize, double letterSpacing = -0.5}) =>
      GoogleFonts.sora(fontSize: fontSize, fontWeight: FontWeight.w800, letterSpacing: letterSpacing);
}
