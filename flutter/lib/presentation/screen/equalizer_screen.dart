import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/equalizer_controller.dart';
import '../controllers/player_controller.dart';
import '../controllers/settings_controller.dart';
import '../widgets/glass_card.dart';
import '../widgets/orbit_background.dart';

/// Port of `EqualizerScreen.kt`. Uses a native `AudioEffect` equalizer (via MethodChannel)
/// bound to the live player session, exactly like the KMP `EqualizerEngine`.
class EqualizerScreen extends ConsumerStatefulWidget {
  const EqualizerScreen({super.key});

  @override
  ConsumerState<EqualizerScreen> createState() => _EqualizerScreenState();
}

class _EqualizerScreenState extends ConsumerState<EqualizerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sessionId = ref.read(playerControllerProvider.notifier).audioSessionId;
      ref.read(equalizerControllerProvider.notifier).initialize(sessionId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final strings = ref.watch(appStringsProvider);
    final state = ref.watch(equalizerControllerProvider);
    final controller = ref.read(equalizerControllerProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(strings.equalizer),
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
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Enable toggle
                GlassCard(
                  contentPadding: 14,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(strings.enableEqualizer, style: Theme.of(context).textTheme.titleMedium),
                      Switch(value: state.isEnabled, onChanged: controller.onEnabledChanged),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Preset chips
                GlassCard(
                  contentPadding: 14,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(strings.preset, style: Theme.of(context).textTheme.labelLarge),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 40,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: controller.presets.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, i) {
                            final preset = controller.presets[i];
                            return Opacity(
                              opacity: state.isEnabled ? 1 : 0.5,
                              child: FilterChip(
                                label: Text(preset),
                                selected: preset == state.selectedPreset,
                                onSelected: state.isEnabled ? (_) => controller.onPresetSelected(preset) : null,
                                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (state.bandLevels.isEmpty)
                  GlassCard(
                    contentPadding: 16,
                    child: Text(strings.eqUnavailable, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
                  )
                else
                  GlassCard(
                    contentPadding: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(strings.bandFrequencies, style: Theme.of(context).textTheme.labelLarge),
                        const SizedBox(height: 6),
                        for (var index = 0; index < state.bandLevels.length; index++)
                          _BandSlider(
                            label: index < state.bandFrequencies.length
                                ? (state.bandFrequencies[index] >= 1000
                                    ? '${state.bandFrequencies[index] ~/ 1000} kHz'
                                    : '${state.bandFrequencies[index]} Hz')
                                : '${strings.bandWord} ${index + 1}',
                            level: state.bandLevels[index],
                            min: state.minLevel,
                            max: state.maxLevel,
                            enabled: state.isEnabled,
                            onChanged: (v) => controller.onBandLevelChange(index, v),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BandSlider extends StatelessWidget {
  const _BandSlider({
    required this.label,
    required this.level,
    required this.min,
    required this.max,
    required this.enabled,
    required this.onChanged,
  });

  final String label;
  final int level;
  final int min;
  final int max;
  final bool enabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelMedium),
            Text('${level ~/ 100} dB', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.primary)),
          ],
        ),
        Slider(
          value: level.toDouble().clamp(min.toDouble(), max.toDouble()),
          min: min.toDouble(),
          max: max.toDouble(),
          divisions: ((max - min) ~/ 10).clamp(1, 100),
          onChanged: enabled ? (v) => onChanged(v.round()) : null,
        ),
      ],
    );
  }
}
