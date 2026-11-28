import '../model/song.dart';
import '../model/song_data.dart';

/// Port of `SongRepository.kt`.
abstract class SongRepository {
  /// All songs sorted by title (A-Z).
  Stream<List<Song>> getAllSongs();

  /// All songs with the hasLyrics flag resolved via LEFT JOIN with the Lyrics table.
  Stream<List<Song>> getSongsWithLyrics();

  /// Live search by title or artist (case-insensitive, real-time).
  Stream<List<Song>> searchSongs(String query);

  /// Insert or replace a single song (used for metadata edits).
  Future<void> upsertSong(Song song);

  /// Bulk insert / replace after a scan.
  Future<void> upsertSongs(List<SongData> songs);

  /// Increment play count by 1.
  Future<void> incrementPlayCount(int songId);

  /// Remove songs whose id is NOT in [keepIds] (used to prune files deleted from the
  /// device's File Manager). Lyrics cascade-delete via the foreign key.
  Future<void> deleteSongsNotIn(Set<int> keepIds);

  /// Single song lookup, or null if not found.
  Future<Song?> getSongById(int songId);
}
