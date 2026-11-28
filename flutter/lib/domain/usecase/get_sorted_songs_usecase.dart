import '../model/song.dart';
import '../repository/song_repository.dart';

/// Port of `GetSortedSongsUseCase.kt` — delegates to getSongsWithLyrics so the hasLyrics
/// flag is always resolved. Sorting is applied in the Home view-model to support reactive
/// sort changes without re-querying the database.
class GetSortedSongsUseCase {
  const GetSortedSongsUseCase(this._songRepository);
  final SongRepository _songRepository;

  Stream<List<Song>> call() => _songRepository.getSongsWithLyrics();
}
