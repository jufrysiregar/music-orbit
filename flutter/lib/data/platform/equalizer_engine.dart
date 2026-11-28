import 'package:flutter/services.dart';

/// Port of `EqualizerEngine.android.kt` + its companion `PRESETS`.
///
/// Talks to a native `android.media.audiofx.Equalizer` bound to the player's audio
/// session id through a MethodChannel (the brief's "native AudioEffect via MethodChannel"
/// option), so band counts / frequencies / ranges and the preset scaling match the
/// KMP implementation exactly.
class EqualizerEngine {
  static const MethodChannel _channel = MethodChannel('musicorbit/equalizer');

  /// Preset band levels as percentages (-100..100) relative to the device range.
  /// Ordered: bass-low, bass, low-mid, mid, high-mid, treble-low, treble, treble-high.
  static const Map<String, List<int>> presets = {
    'Normal': [0, 0, 0, 0, 0, 0, 0, 0],
    'Pop': [-2, 0, 3, 5, 4, 1, 0, -1],
    'Rock': [5, 4, 2, -1, -2, 1, 4, 5],
    'Jazz': [3, 2, 0, 2, 3, 3, 2, 1],
    'Classical': [4, 3, 1, 0, -1, -2, 0, 3],
    'Dance': [6, 5, 1, -2, -2, 1, 4, 3],
    'Hip-Hop': [6, 5, 1, 0, -2, 1, 2, 3],
    'Vocal': [-3, -2, 1, 4, 5, 4, 2, 0],
    'Acoustic': [2, 1, 0, 1, 2, 2, 1, 0],
    'Electronic': [5, 4, 0, -2, 1, 3, 5, 4],
  };

  static const List<String> presetNames = [
    'Normal', 'Pop', 'Rock', 'Jazz', 'Classical', 'Dance', 'Hip-Hop', 'Vocal', 'Acoustic', 'Electronic',
  ];

  int _minLevel = -1500;
  int _maxLevel = 1500;
  bool _enabled = false;
  bool _available = false;

  int get minLevel => _minLevel;
  int get maxLevel => _maxLevel;
  bool get isAvailable => _available;

  /// Binds (idempotently) to the given session and reads the device range.
  Future<void> initialize(int audioSessionId) async {
    try {
      final range = await _channel.invokeMethod<List<dynamic>>('initialize', {'sessionId': audioSessionId});
      if (range != null && range.length >= 2) {
        _minLevel = (range[0] as num).toInt();
        _maxLevel = (range[1] as num).toInt();
        _available = true;
      } else {
        _available = false;
      }
    } catch (_) {
      _available = false;
    }
  }

  Future<List<int>> getBandLevels() async {
    if (!_available) return const [];
    try {
      final bands = await _channel.invokeMethod<List<dynamic>>('getBandLevels');
      return (bands ?? const []).map((e) => (e as num).toInt()).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<List<int>> getBandFrequencies() async {
    if (!_available) return const [];
    try {
      final freqs = await _channel.invokeMethod<List<dynamic>>('getBandFrequencies');
      return (freqs ?? const []).map((e) => (e as num).toInt()).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> setBandLevel(int bandIndex, int levelMilliDb) async {
    if (!_available) return;
    final clamped = levelMilliDb.clamp(_minLevel, _maxLevel);
    try {
      await _channel.invokeMethod('setBandLevel', {'band': bandIndex, 'level': clamped});
    } catch (_) {}
  }

  /// Scales the preset percentages to the device range and applies each band
  /// (identical math to the KMP `applyPreset`).
  Future<void> applyPreset(String presetName) async {
    if (!_available) return;
    final preset = presets[presetName] ?? presets['Normal']!;
    final bandLevels = await getBandLevels();
    final numBands = bandLevels.isEmpty ? preset.length : bandLevels.length;
    for (var i = 0; i < numBands; i++) {
      final v = preset[i % preset.length];
      final scaled = v >= 0 ? (v * _maxLevel / 100).round() : (v * -_minLevel / 100).round();
      final clamped = scaled.clamp(_minLevel, _maxLevel);
      try {
        await _channel.invokeMethod('setBandLevel', {'band': i, 'level': clamped});
      } catch (_) {}
    }
  }

  Future<void> setEnabled(bool enabled) async {
    _enabled = enabled;
    try {
      await _channel.invokeMethod('setEnabled', {'enabled': enabled});
    } catch (_) {}
  }

  Future<bool> isEnabled() async {
    if (!_available) return false;
    try {
      final v = await _channel.invokeMethod<bool>('isEnabled');
      return v ?? _enabled;
    } catch (_) {
      return _enabled;
    }
  }

  Future<void> release() async {
    try {
      await _channel.invokeMethod('release');
    } catch (_) {}
    _available = false;
  }
}
