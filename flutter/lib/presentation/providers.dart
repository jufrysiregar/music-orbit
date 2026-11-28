import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/db/database_helper.dart';
import '../data/db/db_change_bus.dart';
import '../data/platform/equalizer_engine.dart';
import '../data/platform/music_scanner.dart';
import '../data/platform/now_playing_widget_bridge.dart';
import '../data/platform/orbit_audio_handler.dart';
import '../data/repository/lyrics_repository_impl.dart';
import '../data/repository/preferences_repository_impl.dart';
import '../data/repository/song_repository_impl.dart';
import '../domain/model/song.dart';
import '../domain/repository/lyrics_repository.dart';
import '../domain/repository/preferences_repository.dart';
import '../domain/repository/song_repository.dart';
import '../domain/usecase/get_lyrics_usecase.dart';
import '../domain/usecase/get_sorted_songs_usecase.dart';
import '../domain/usecase/scan_music_usecase.dart';
import '../domain/usecase/save_lyrics_usecase.dart';

// ── Bootstrap overrides (set in main() once initialised) ─────────────────────
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError());
final audioHandlerProvider = Provider<OrbitAudioHandler>((ref) => throw UnimplementedError());

// ── Data singletons ──────────────────────────────────────────────────────────
final databaseHelperProvider = Provider<DatabaseHelper>((ref) => DatabaseHelper.instance);
final dbChangeBusProvider = Provider<DbChangeBus>((ref) => DbChangeBus.instance);
final musicScannerProvider = Provider<MusicScanner>((ref) => MusicScanner());
final equalizerEngineProvider = Provider<EqualizerEngine>((ref) => EqualizerEngine());
final nowPlayingBridgeProvider = Provider<NowPlayingWidgetBridge>((ref) => NowPlayingWidgetBridge.instance);

// ── Repositories ─────────────────────────────────────────────────────────────
final songRepositoryProvider = Provider<SongRepository>((ref) => SongRepositoryImpl(
      ref.watch(databaseHelperProvider),
      ref.watch(dbChangeBusProvider),
    ));

final lyricsRepositoryProvider = Provider<LyricsRepository>((ref) => LyricsRepositoryImpl(
      ref.watch(databaseHelperProvider),
      ref.watch(dbChangeBusProvider),
    ));

final preferencesRepositoryProvider = Provider<PreferencesRepository>((ref) =>
    PreferencesRepositoryImpl(ref.watch(sharedPreferencesProvider)));

// ── Use cases ────────────────────────────────────────────────────────────────
final getSortedSongsUseCaseProvider = Provider((ref) => GetSortedSongsUseCase(ref.watch(songRepositoryProvider)));
final scanMusicUseCaseProvider = Provider((ref) => ScanMusicUseCase(
      ref.watch(songRepositoryProvider),
      ref.watch(musicScannerProvider),
      ref.watch(lyricsRepositoryProvider),
    ));
final getLyricsUseCaseProvider = Provider((ref) => GetLyricsUseCase(ref.watch(lyricsRepositoryProvider)));
final saveLyricsUseCaseProvider = Provider((ref) => SaveLyricsUseCase(ref.watch(lyricsRepositoryProvider)));

/// Songs currently in the Trash (isDeleted = 1).
final deletedSongsProvider = StreamProvider<List<Song>>(
    (ref) => ref.watch(songRepositoryProvider).getDeletedSongs());
