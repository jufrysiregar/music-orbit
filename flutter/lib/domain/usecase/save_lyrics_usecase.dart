import '../model/lyrics.dart';
import '../repository/lyrics_repository.dart';

/// Port of `SaveLyricsUseCase.kt`.
class SaveLyricsUseCase {
  const SaveLyricsUseCase(this._lyricsRepository);
  final LyricsRepository _lyricsRepository;

  Future<void> call(Lyrics lyrics) => _lyricsRepository.saveLyrics(lyrics);
}
