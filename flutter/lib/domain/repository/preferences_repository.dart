import '../model/play_mode.dart';
import '../model/sort_order.dart';

/// Port of `PreferencesRepository.kt`.
abstract class PreferencesRepository {
  // Sort Order
  Stream<SortOrder> getSortOrder();
  Future<void> saveSortOrder(SortOrder order);

  // Play Mode
  Stream<PlayMode> getPlayMode();
  Future<void> savePlayMode(PlayMode mode);

  // Theme: "LIGHT" | "DARK" | "SYSTEM"
  Stream<String> getTheme();
  Future<void> saveTheme(String theme);

  // Last Played Song
  Future<int?> getLastPlayedSongId();
  Future<void> saveLastPlayedSongId(int id);

  // Last Played Position (milliseconds within the last song, for resume)
  Future<int> getLastPlayedPositionMs();
  Future<void> saveLastPlayedPositionMs(int ms);

  // Sleep Timer (minutes; 0 = off)
  Stream<int> getSleepTimerMinutes();
  Future<void> saveSleepTimerMinutes(int minutes);

  // Equalizer
  Stream<String> getEqualizerPreset();
  Future<void> saveEqualizerPreset(String preset);

  Stream<bool> getEqualizerEnabled();
  Future<void> saveEqualizerEnabled(bool enabled);

  // JSON array string e.g. "[0,-200,300,200,-100]"
  Stream<String> getEqualizerBands();
  Future<void> saveEqualizerBands(String bandsJson);

  // Language: "id" | "en"
  Stream<String> getLanguage();
  Future<void> saveLanguage(String lang);

  // Favorites
  Stream<Set<int>> getFavorites();
  Future<void> toggleFavorite(int id);
}
