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

  // ── Character theme palettes (clean UI, no starfield) ─────────────────────

  // Feminine 1 — Soft Rose / Blush Pink (light).
  static const fem1Background = Color(0xFFFFF4F6);
  static const fem1Surface = Color(0xFFFFFFFF);
  static const fem1SurfaceVariant = Color(0xFFFCE7EC);
  static const fem1OnSurface = Color(0xFF3A2530);
  static const fem1OnSurfaceMuted = Color(0xFF7A5A66);
  static const fem1Outline = Color(0xFFF3CDD6);
  static const fem1Primary = Color(0xFFE0568C); // rose
  static const fem1PrimaryContainer = Color(0xFFFBD5E1);
  static const fem1OnPrimaryContainer = Color(0xFF5C1E38);
  static const fem1Secondary = Color(0xFFC86FA6);
  static const fem1Tertiary = Color(0xFFB14E86);

  // Feminine 2 — dark feminine (Deep Plum / Charcoal + Rose & Lilac accents).
  static const fem2Background = Color(0xFF1A1322);
  static const fem2Surface = Color(0xFF241A2E);
  static const fem2SurfaceVariant = Color(0xFF33253F);
  static const fem2OnSurface = Color(0xFFF2EAF7);
  static const fem2OnSurfaceMuted = Color(0xFFB6A6C6);
  static const fem2Outline = Color(0xFF463558);
  static const fem2Primary = Color(0xFFE07FB0); // rose on dark
  static const fem2PrimaryContainer = Color(0xFF4A2E44);
  static const fem2OnPrimaryContainer = Color(0xFFFBD5E1);
  static const fem2Secondary = Color(0xFFB18AE0); // lilac
  static const fem2Tertiary = Color(0xFF9575CD);

  // Gentle 1 — light masculine (Cool Platinum / Graphite + Steel-blue & Amber metallic).
  static const gen1Background = Color(0xFFEDF1F5);
  static const gen1Surface = Color(0xFFFFFFFF);
  static const gen1SurfaceVariant = Color(0xFFDCE3EA);
  static const gen1OnSurface = Color(0xFF1A2027);
  static const gen1OnSurfaceMuted = Color(0xFF55616E);
  static const gen1Outline = Color(0xFFC2CCD6);
  static const gen1Primary = Color(0xFF3E5C76); // steel blue
  static const gen1PrimaryContainer = Color(0xFFD3DEE8);
  static const gen1OnPrimaryContainer = Color(0xFF17293A);
  static const gen1Secondary = Color(0xFFB07A2E); // metallic amber
  static const gen1Tertiary = Color(0xFF5B7085);

  // Gentle 2 — Deep Midnight Navy / Charcoal (dark).
  static const gen2Background = Color(0xFF0B1120);
  static const gen2Surface = Color(0xFF111A2E);
  static const gen2SurfaceVariant = Color(0xFF1C2740);
  static const gen2OnSurface = Color(0xFFE4E9F4);
  static const gen2OnSurfaceMuted = Color(0xFF93A0BC);
  static const gen2Outline = Color(0xFF27334F);
  static const gen2Primary = Color(0xFF4F8DD6); // steel blue
  static const gen2PrimaryContainer = Color(0xFF1E3355);
  static const gen2OnPrimaryContainer = Color(0xFFBFD8F5);
  static const gen2Secondary = Color(0xFF5EEAD4);
  static const gen2Tertiary = Color(0xFF3B82C4);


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
