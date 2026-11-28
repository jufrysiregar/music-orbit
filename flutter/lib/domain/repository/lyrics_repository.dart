import '../model/lyrics.dart';

/// Port of `LyricsRepository.kt`.
abstract class LyricsRepository {
  Future<Lyrics?> getLyricsBySongId(int songId);
  Future<void> saveLyrics(Lyrics lyrics);
  Future<void> deleteLyrics(int songId);
}
