import '../model/lyrics.dart';
import '../repository/lyrics_repository.dart';

/// Port of `GetLyricsUseCase.kt`.
class GetLyricsUseCase {
  const GetLyricsUseCase(this._lyricsRepository);
  final LyricsRepository _lyricsRepository;

  Future<Lyrics?> call(int songId) => _lyricsRepository.getLyricsBySongId(songId);
}
