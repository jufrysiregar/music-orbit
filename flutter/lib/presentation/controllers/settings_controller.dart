import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/app_strings.dart';
import '../../core/theme/theme_choice.dart';
import '../../domain/repository/preferences_repository.dart';
import '../providers.dart';

/// Port of `SettingsViewModel.kt`.
class SettingsController {
  SettingsController(this._prefs);
  final PreferencesRepository _prefs;

  Stream<String> get theme => _prefs.getTheme();
  Stream<int> get sleepTimerMinutes => _prefs.getSleepTimerMinutes();
  Stream<String> get language => _prefs.getLanguage();

  Future<void> saveTheme(String theme) => _prefs.saveTheme(theme);
  Future<void> saveSleepTimer(int minutes) => _prefs.saveSleepTimerMinutes(minutes);
  Future<void> saveLanguage(String lang) => _prefs.saveLanguage(lang);
}

final settingsControllerProvider = Provider<SettingsController>(
    (ref) => SettingsController(ref.watch(preferencesRepositoryProvider)));

/// Reactive theme value (raw storage key: "SYSTEM" | "LIGHT" | "DARK" | "ORBIT_1" | ... ).
final themeValueProvider = StreamProvider<String>(
    (ref) => ref.watch(preferencesRepositoryProvider).getTheme());

/// The resolved [ThemeChoice] (9 options).
final themeChoiceProvider = Provider<ThemeChoice>(
    (ref) => ThemeChoice.fromKey(ref.watch(themeValueProvider).value));

/// Whether the animated cosmic starfield should render for the current theme.
/// Only the two signature Music Orbit themes (Tema 1 / Tema 2) show stars.
final starsEnabledProvider = Provider<bool>((ref) => ref.watch(themeChoiceProvider).showStars);

/// Reactive language value ("id" | "en" | "zh" | "ja" | "ko"). Default Indonesian.
final languageValueProvider = StreamProvider<String>(
    (ref) => ref.watch(preferencesRepositoryProvider).getLanguage());

/// Reactive sleep-timer minutes (0 = off).
final sleepMinutesProvider = StreamProvider<int>(
    (ref) => ref.watch(preferencesRepositoryProvider).getSleepTimerMinutes());

/// The active string table, chosen from the saved language so switching language
/// instantly re-renders every screen (mirrors the KMP `LocalStrings`).
final appStringsProvider = Provider<AppStrings>((ref) {
  final lang = ref.watch(languageValueProvider).value ?? 'id';
  return stringsFor(lang);
});
