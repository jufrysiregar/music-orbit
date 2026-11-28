import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/i18n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../controllers/settings_controller.dart';
import '../widgets/glass_card.dart';
import '../widgets/orbit_background.dart';
import '../widgets/pressable.dart';

/// Port of `AboutScreen.kt`.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _sendFeedback() async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'mjuffrisiregar@gmail.com',
      query: 'subject=Aplikasi Music Orbit&body=${Uri.encodeComponent("Hi! I\'d like to share feedback regarding the Music Orbit app...")}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
    // No email app available -> silently ignore (mirrors the original Toast).
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(strings.aboutTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: strings.back,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: Stack(
        children: [
          const OrbitBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GlassCard(
                    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(28))),
                    contentPadding: 28,
                    glow: true,
                    child: Column(
                      children: [
                        Container(
                          width: 92,
                          height: 92,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [BoxShadow(color: AppColors.orbitViolet.withValues(alpha: 0.5), blurRadius: 18, spreadRadius: 0)],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Image.asset('assets/app_logo.png', fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: scheme.surfaceVariant)),
                        ),
                        const SizedBox(height: 18),
                        _GradientWordmark(
                          text: 'Music Orbit',
                          fontSize: 28,
                        ),
                        const SizedBox(height: 6),
                        Text(strings.versionLabel, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                        const SizedBox(height: 28),
                        const Divider(),
                        const SizedBox(height: 20),
                        Text(
                          "MJS - Universitas Potensi Utama '19 - Informatika",
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(child: _GlassLinkButton(label: 'LinkedIn', onTap: () => _openUrl('https://www.linkedin.com/in/mjuffrisiregar/'))),
                      const SizedBox(width: 12),
                      Expanded(child: _GlassLinkButton(label: 'Email', onTap: _sendFeedback)),
                      const SizedBox(width: 12),
                      Expanded(child: _GlassLinkButton(label: 'porto.', onTap: () => _openUrl('https://mjs-portofolio.vercel.app/'))),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassLinkButton extends StatelessWidget {
  const _GlassLinkButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Pressable(
      onTap: onTap,
      child: SizedBox(
        height: 52,
        child: GlassCard(
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
          contentPadding: 0,
          child: Center(
            child: Text(label, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: scheme.onSurface, fontWeight: FontWeight.w600)),
          ),
        ),
      ),
    );
  }
}

class _GradientWordmark extends StatelessWidget {
  const _GradientWordmark({required this.text, required this.fontSize});
  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // In light mode the cyan/silver tones fade into the white card, so use darker cobalt/
    // indigo/sky blues that stay readable from the first to the last letter.
    final colors = isDark
        ? const [AppColors.orbitViolet, AppColors.orbitCyan, AppColors.orbitMagenta]
        : const [AppColors.orbitIndigo, AppColors.dayPrimary, AppColors.daySecondary];
    final style = AppTypography.brandWordmark(fontSize: fontSize);
    return ShaderMask(
      shaderCallback: (bounds) => LinearGradient(colors: colors).createShader(bounds),
      blendMode: BlendMode.srcIn,
      child: Text(text, style: style),
    );
  }
}
