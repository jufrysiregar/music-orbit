import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/model/lyrics.dart';
import '../../domain/model/song.dart';
import '../../domain/repository/song_repository.dart';
import '../../domain/usecase/get_lyrics_usecase.dart';
import '../../domain/usecase/save_lyrics_usecase.dart';
import '../providers.dart';

class LyricsState {
  const LyricsState({this.lyrics, this.song, this.inputText = ''});
  final Lyrics? lyrics;
  final Song? song;
  final String inputText;

  LyricsState copyWith({Lyrics? lyrics, bool clearLyrics = false, Song? song, String? inputText}) =>
      LyricsState(
        lyrics: clearLyrics ? null : (lyrics ?? this.lyrics),
        song: song ?? this.song,
        inputText: inputText ?? this.inputText,
      );
}

/// Port of `LyricsViewModel.kt`. Family by song id.
class LyricsController extends StateNotifier<LyricsState> {
  LyricsController(this._songId, this._getLyrics, this._saveLyrics, this._songs) : super(const LyricsState());

  final int _songId;
  final GetLyricsUseCase _getLyrics;
  final SaveLyricsUseCase _saveLyrics;
  final SongRepository _songs;

  Future<void> loadLyrics() async {
    final song = await _songs.getSongById(_songId) as Song?;
    final lyrics = await _getLyrics(_songId);
    state = state.copyWith(
      song: song,
      lyrics: lyrics,
      clearLyrics: lyrics == null,
      inputText: lyrics?.lyricsText ?? '',
    );
  }

  void onInputTextChange(String text) => state = state.copyWith(inputText: text);

  Future<void> saveLyrics() async {
    final text = state.inputText.trim();
    if (text.isEmpty) return;
    final saved = Lyrics(songId: _songId, lyricsText: text);
    await _saveLyrics(saved);
    state = state.copyWith(lyrics: saved);
  }

  /// Google Search URL: "Lirik [Title] [Artist]".
  String buildSearchUrl() {
    final s = state.song;
    if (s == null) return 'https://www.google.com';
    final q = Uri.encodeComponent('Lirik ${s.title} ${s.artist}');
    return 'https://www.google.com/search?q=$q';
  }
}

final lyricsControllerProvider = StateNotifierProvider.family<LyricsController, LyricsState, int>(
  (ref, songId) => LyricsController(
    songId,
    ref.watch(getLyricsUseCaseProvider),
    ref.watch(saveLyricsUseCaseProvider),
    ref.watch(songRepositoryProvider),
  ),
);
