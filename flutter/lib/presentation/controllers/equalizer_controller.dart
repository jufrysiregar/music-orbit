import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/util/equalizer_codec.dart';
import '../../data/platform/equalizer_engine.dart';
import '../../domain/repository/preferences_repository.dart';
import '../providers.dart';

class EqualizerState {
  const EqualizerState({
    this.isEnabled = false,
    this.selectedPreset = 'Normal',
    this.bandLevels = const [],
    this.bandFrequencies = const [],
    this.minLevel = -1500,
    this.maxLevel = 1500,
  });

  final bool isEnabled;
  final String selectedPreset;
  final List<int> bandLevels;
  final List<int> bandFrequencies;
  final int minLevel;
  final int maxLevel;

  EqualizerState copyWith({
    bool? isEnabled,
    String? selectedPreset,
    List<int>? bandLevels,
    List<int>? bandFrequencies,
    int? minLevel,
    int? maxLevel,
  }) =>
      EqualizerState(
        isEnabled: isEnabled ?? this.isEnabled,
        selectedPreset: selectedPreset ?? this.selectedPreset,
        bandLevels: bandLevels ?? this.bandLevels,
        bandFrequencies: bandFrequencies ?? this.bandFrequencies,
        minLevel: minLevel ?? this.minLevel,
        maxLevel: maxLevel ?? this.maxLevel,
      );
}

/// Port of `EqualizerViewModel.kt`.
class EqualizerController extends StateNotifier<EqualizerState> {
  EqualizerController(this._eq, this._prefs) : super(const EqualizerState());

  final EqualizerEngine _eq;
  final PreferencesRepository _prefs;

  List<String> get presets => EqualizerEngine.presetNames;

  /// Bind the engine to the live session and restore persisted state.
  Future<void> initialize(int audioSessionId) async {
    await _eq.initialize(audioSessionId);
    final enabled = await _prefs.getEqualizerEnabled().first;
    final preset = await _prefs.getEqualizerPreset().first;
    final bands = EqualizerCodec.fromJson(await _prefs.getEqualizerBands().first);
    if (bands.isNotEmpty) {
      for (var i = 0; i < bands.length; i++) {
        await _eq.setBandLevel(i, bands[i]);
      }
    } else {
      await _eq.applyPreset(preset);
    }
    await _eq.setEnabled(enabled);
    state = state.copyWith(
      isEnabled: await _eq.isEnabled(),
      selectedPreset: preset,
      bandLevels: await _eq.getBandLevels(),
      bandFrequencies: await _eq.getBandFrequencies(),
      minLevel: _eq.minLevel,
      maxLevel: _eq.maxLevel,
    );
  }

  Future<void> onPresetSelected(String preset) async {
    await _eq.applyPreset(preset);
    final levels = await _eq.getBandLevels();
    state = state.copyWith(selectedPreset: preset, bandLevels: levels);
    await _prefs.saveEqualizerPreset(preset);
    await _prefs.saveEqualizerBands(EqualizerCodec.toJson(levels));
  }

  Future<void> onBandLevelChange(int bandIndex, int level) async {
    await _eq.setBandLevel(bandIndex, level);
    final updated = [...state.bandLevels];
    if (bandIndex < updated.length) updated[bandIndex] = level;
    state = state.copyWith(bandLevels: updated);
    await _prefs.saveEqualizerBands(EqualizerCodec.toJson(updated));
  }

  Future<void> onEnabledChanged(bool enabled) async {
    await _eq.setEnabled(enabled);
    state = state.copyWith(isEnabled: await _eq.isEnabled());
    await _prefs.saveEqualizerEnabled(enabled);
  }
}

final equalizerControllerProvider = StateNotifierProvider<EqualizerController, EqualizerState>(
  (ref) => EqualizerController(ref.watch(equalizerEngineProvider), ref.watch(preferencesRepositoryProvider)),
);
