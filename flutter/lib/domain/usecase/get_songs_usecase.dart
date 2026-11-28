import '../model/song.dart';
import '../repository/song_repository.dart';

/// Port of `GetSongsUseCase.kt` — returns all songs with hasLyrics resolved.
class GetSongsUseCase {
  const GetSongsUseCase(this._songRepository);
  final SongRepository _songRepository;

  Stream<List<Song>> call() => _songRepository.getSongsWithLyrics();
}
