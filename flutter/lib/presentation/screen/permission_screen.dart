import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/theme/app_colors.dart';
import '../../data/platform/platform_bootstrap.dart';
import '../controllers/settings_controller.dart';
import '../navigation/app_router.dart';
import '../providers.dart';
import '../widgets/glass_card.dart';
import '../widgets/orbit_background.dart';

/// Port of `PermissionScreen.kt` — the first-run gate, now rendered as the app's initial
/// route. Automatically requests audio access and (Android 13+) notification access on entry;
/// shows a splash while the system dialogs are up, with a language switch on the landing screen.
/// Once audio is granted it replaces itself with the Home route on the SAME navigator, so the
/// system back gesture keeps behaving correctly (Home is then the root and Back exits, like the
/// original). Like the original there is no fake "grant" button — the request fires
/// automatically; a real "open settings" action appears only when permanently denied.
class PermissionGate extends ConsumerStatefulWidget {
  const PermissionGate({super.key});

  @override
  ConsumerState<PermissionGate> createState() => _PermissionGateState();
}

class _PermissionGateState extends ConsumerState<PermissionGate> {
  bool _audioGranted = false;
  bool _permanentlyDenied = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _request());
  }

  Future<void> _request() async {
    bool granted = false;
    bool deniedPermanent = false;
    try {
      var audio = await Permission.audio.request();
      if (!audio.isGranted) {
        // Older Android (<= 12): READ_MEDIA_AUDIO maps to storage.
        audio = await Permission.storage.request();
      }
      granted = audio.isGranted;
      deniedPermanent = audio.isPermanentlyDenied;

      if (granted) {
        // Ask for notifications once (POST_NOTIFICATIONS) — safe, non-blocking.
        try {
          await Permission.notification.request();
        } catch (_) {}
      }
    } catch (e) {
      debugPrint('[PermissionGate] request failed: $e');
      granted = false;
    }

    if (granted) {
      // Now that audio access is confirmed, start the heavy platform services (foreground
      // media service / notification, widget bridge). Doing this BEFORE grant could crash.
      try {
        await initPlatformServices(ref.read(audioHandlerProvider));
      } catch (e) {
        debugPrint('[PermissionGate] platform init failed: $e');
      }
      if (!mounted) return;
      setState(() => _audioGranted = true);
      // Replace the gate with Home on the shared navigator.
      Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (_) => false);
    } else {
      if (!mounted) return;
      setState(() => _permanentlyDenied = deniedPermanent);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_audioGranted) {
      // Home route is already on top; keep a transparent placeholder while it pops in.
      return const SizedBox.shrink();
    }
    return _Splash(permanentlyDenied: _permanentlyDenied, onRetry: _request);
  }
}

class _Splash extends ConsumerWidget {
  const _Splash({required this.permanentlyDenied, required this.onRetry});
  final bool permanentlyDenied;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final strings = ref.watch(appStringsProvider);
    final lang = ref.watch(languageValueProvider).value ?? 'id';

    return Scaffold(
      backgroundColor: scheme.background,
      body: Stack(
        children: [
          const OrbitBackground(),
          GestureDetector(
            // Tap anywhere to (re-)request, mirroring the original's re-entry behaviour.
            behavior: HitTestBehavior.opaque,
            onTap: permanentlyDenied ? () => openAppSettings() : onRetry,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: GlassCard(
                  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(28))),
                  contentPadding: 28,
                  glow: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [BoxShadow(color: AppColors.orbitViolet.withValues(alpha: 0.5), blurRadius: 18)],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset('assets/app_logo.png', fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: scheme.surfaceVariant)),
                      ),
                      const SizedBox(height: 16),
                      Text(strings.permissionTitle, style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 16),
                      Text(strings.permissionBody, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                      if (permanentlyDenied) ...[
                        const SizedBox(height: 16),
                        FilledButton(onPressed: () => openAppSettings(), child: const Text('Buka Pengaturan')),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _LanguageToggle(
                  currentLang: lang,
                  onSelect: (newLang) => ref.read(preferencesRepositoryProvider).saveLanguage(newLang),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle({required this.currentLang, required this.onSelect});
  final String currentLang;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final target = currentLang == 'en' ? 'Bahasa Indonesia' : 'English';
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(50),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: TextButton(
        onPressed: () => onSelect(currentLang == 'en' ? 'id' : 'en'),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language, size: 18),
            const SizedBox(width: 6),
            Text(target),
          ],
        ),
      ),
    );
  }
}
