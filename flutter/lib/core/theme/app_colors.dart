import 'package:flutter/material.dart';

/// Titanium / Obsidian palette — ported byte-for-byte from the KMP `Color.kt`.
///
/// Dark = "Obsidian Void": deep charcoal (#0D0F14) + dark metallic glass, glowing-cyan & silver.
/// Light = "Titanium Slate": platinum slate (#F1F5F9..#E2E8F0) + frosted white glass, deep-cobalt.
/// No pink / purple. These tokens back the whole design.
class AppColors {
  AppColors._();

  // ── Accent hues (shared by both variants) ─────────────────────────────────
  static const orbitViolet = Color(0xFF2563EB); // deep cobalt blue (primary brand / metallic)
  static const orbitIndigo = Color(0xFF1D4ED8); // cobalt-700
  static const orbitCyan = Color(0xFF00F0FF); // glowing cyan
  static const orbitMagenta = Color(0xFFC8CEDA); // silver
  static const orbitBlue = Color(0xFF0284C7); // sky cyan

  // ── Dark ("Obsidian Void") ────────────────────────────────────────────────
  static const spaceBackground = Color(0xFF0D0F14); // deep space charcoal
  static const spaceSurface = Color(0xFF12151C);
  static const spaceSurfaceVariant = Color(0xFF1E222D); // dark metallic glass cards
  static const spaceSurfaceHigh = Color(0xFF262B3A);
  static const spaceOnSurface = Color(0xFFE6EAF2); // silver-white text
  static const spaceOnSurfaceMuted = Color(0xFF9AA6B8); // muted silver
  static const spaceOutline = Color(0xFF2A3140);

  // ── Light ("Titanium Slate") ──────────────────────────────────────────────
  static const dayBackground = Color(0xFFF1F5F9); // platinum slate canvas
  static const daySurface = Color(0xFFFFFFFF); // frosted white glass
  static const daySurfaceVariant = Color(0xFFE2E8F0); // slate-200
  static const dayOnSurface = Color(0xFF0F172A); // slate-900 text
  static const dayOnSurfaceMuted = Color(0xFF475569); // slate-600
  static const dayOutline = Color(0xFFCBD5E1); // slate-300 metallic border

  // ── Light-mode accents (cobalt / sky / cyan) ──────────────────────────────
  static const dayPrimary = Color(0xFF2563EB); // deep cobalt blue
  static const dayPrimaryContainer = Color(0xFFDBEAFE); // blue-100
  static const dayOnPrimaryContainer = Color(0xFF1E3A8A); // blue-900
  static const daySecondary = Color(0xFF0284C7); // sky-600
  static const daySecondaryContainer = Color(0xFFE0F2FE); // sky-100
  static const dayTertiary = Color(0xFF0891B2); // cyan-700

  // Favorite accent (heart) — used by the player favorite button + burst.
  static const favorite = Color(0xFFFF4D6D);

  // ── Gradient helpers ──────────────────────────────────────────────────────

  /// Aurora gradient used on prominent surfaces (player, hero, buttons) — cobalt → sky → cyan.
  static LinearGradient auroraGradient() => const LinearGradient(
        colors: [orbitViolet, orbitBlue, orbitCyan],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  /// Cobalt → silver accent sweep.
  static LinearGradient neonGradient() => const LinearGradient(
        colors: [orbitViolet, orbitMagenta],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  /// Cyan → cobalt → silver sweep for seek bars / progress.
  static LinearGradient seekGradient() => const LinearGradient(
        colors: [orbitCyan, orbitViolet, orbitMagenta],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      );
}
