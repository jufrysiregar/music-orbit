import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/model/play_mode.dart';
import '../../domain/model/sort_order.dart';
import '../../domain/repository/preferences_repository.dart';

/// Port of `PreferencesRepositoryImpl.kt`, backed by `shared_preferences`.
///
/// SharedPreferences is not reactive, so each key is paired with a broadcast controller
/// that re-emits whenever a value is written — giving the same live-stream behaviour the
/// KMP `ObservableSettings` flows provided.
class PreferencesRepositoryImpl implements PreferencesRepository {
  PreferencesRepositoryImpl(this._prefs);
  final SharedPreferences _prefs;

  static const _kLastPlayed = 'last_played_song_id';
  static const _kLastPosition = 'last_played_position_ms';
  static const _kSortOrder = 'sort_order';
  static const _kPlayMode = 'play_mode';
  static const _kTheme = 'theme';
  static const _kLanguage = 'language';
  static const _kSleepTimer = 'sleep_timer';
  static const _kEqPreset = 'eq_preset';
  static const _kEqBands = 'eq_bands';
  static const _kEqEnabled = 'eq_enabled';
  static const _kFavorites = 'favorites';

  final Map<String, StreamController<void>> _buses = {};

  StreamController<void> _bus(String key) =>
      _buses.putIfAbsent(key, () => StreamController<void>.broadcast());

  void _emit(String key) => _bus(key).add(null);

  /// Emits the current value immediately, then again whenever [key] changes.
  Stream<T> _stream<T>(String key, T Function() read) async* {
    yield read();
    yield* _bus(key).stream.map((_) => read());
  }

  Set<int> _readFavorites() {
    final raw = _prefs.getString(_kFavorites) ?? '';
    return raw
        .split(',')
        .map((e) => int.tryParse(e.trim()))
        .whereType<int>()
        .toSet();
  }

  // ── Sort Order ─────────────────────────────────────────────────────────────
  @override
  Stream<SortOrder> getSortOrder() => _stream(
      _kSortOrder, () => SortOrder.fromKey(_prefs.getString(_kSortOrder)));

  @override
  Future<void> saveSortOrder(SortOrder order) async {
    await _prefs.setString(_kSortOrder, order.storageKey);
    _emit(_kSortOrder);
  }

  // ── Play Mode ──────────────────────────────────────────────────────────────
  @override
  Stream<PlayMode> getPlayMode() =>
      _stream(_kPlayMode, () => PlayMode.fromKey(_prefs.getString(_kPlayMode)));

  @override
  Future<void> savePlayMode(PlayMode mode) async {
    await _prefs.setString(_kPlayMode, mode.storageKey);
    _emit(_kPlayMode);
  }

  // ── Theme ──────────────────────────────────────────────────────────────────
  @override
  Stream<String> getTheme() =>
      _stream(_kTheme, () => _prefs.getString(_kTheme) ?? 'SYSTEM');

  @override
  Future<void> saveTheme(String theme) async {
    await _prefs.setString(_kTheme, theme);
    _emit(_kTheme);
  }

  // ── Last Played Song ───────────────────────────────────────────────────────
  @override
  Future<int?> getLastPlayedSongId() async {
    final v = _prefs.getInt(_kLastPlayed);
    return (v != null && v > 0) ? v : null;
  }

  @override
  Future<void> saveLastPlayedSongId(int id) => _prefs.setInt(_kLastPlayed, id);

  // ── Last Played Position ─────────────────────────────────────────────────────
  @override
  Future<int> getLastPlayedPositionMs() async => _prefs.getInt(_kLastPosition) ?? 0;

  @override
  Future<void> saveLastPlayedPositionMs(int ms) => _prefs.setInt(_kLastPosition, ms);

  // ── Sleep Timer ────────────────────────────────────────────────────────────
  @override
  Stream<int> getSleepTimerMinutes() =>
      _stream(_kSleepTimer, () => _prefs.getInt(_kSleepTimer) ?? 0);

  @override
  Future<void> saveSleepTimerMinutes(int minutes) async {
    await _prefs.setInt(_kSleepTimer, minutes);
    _emit(_kSleepTimer);
  }

  // ── Equalizer Preset ───────────────────────────────────────────────────────
  @override
  Stream<String> getEqualizerPreset() =>
      _stream(_kEqPreset, () => _prefs.getString(_kEqPreset) ?? 'Normal');

  @override
  Future<void> saveEqualizerPreset(String preset) async {
    await _prefs.setString(_kEqPreset, preset);
    _emit(_kEqPreset);
  }

  // ── Equalizer Enabled ──────────────────────────────────────────────────────
  @override
  Stream<bool> getEqualizerEnabled() =>
      _stream(_kEqEnabled, () => _prefs.getBool(_kEqEnabled) ?? false);

  @override
  Future<void> saveEqualizerEnabled(bool enabled) async {
    await _prefs.setBool(_kEqEnabled, enabled);
    _emit(_kEqEnabled);
  }

  // ── Equalizer Bands ────────────────────────────────────────────────────────
  @override
  Stream<String> getEqualizerBands() =>
      _stream(_kEqBands, () => _prefs.getString(_kEqBands) ?? '[]');

  @override
  Future<void> saveEqualizerBands(String bandsJson) async {
    await _prefs.setString(_kEqBands, bandsJson);
    _emit(_kEqBands);
  }

  // ── Language ───────────────────────────────────────────────────────────────
  @override
  Stream<String> getLanguage() =>
      _stream(_kLanguage, () => _prefs.getString(_kLanguage) ?? 'id');

  @override
  Future<void> saveLanguage(String lang) async {
    await _prefs.setString(_kLanguage, lang);
    _emit(_kLanguage);
  }

  // ── Favorites ──────────────────────────────────────────────────────────────
  @override
  Stream<Set<int>> getFavorites() => _stream(_kFavorites, _readFavorites);

  @override
  Future<void> toggleFavorite(int id) async {
    final current = _readFavorites();
    if (!current.add(id)) current.remove(id);
    await _prefs.setString(_kFavorites, current.join(','));
    _emit(_kFavorites);
  }
}
