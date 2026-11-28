import '../../domain/model/lyrics.dart';
import '../../domain/repository/lyrics_repository.dart';
import '../db/database_helper.dart';
import '../db/db_change_bus.dart';

/// Port of `LyricsRepositoryImpl.kt`.
class LyricsRepositoryImpl implements LyricsRepository {
  LyricsRepositoryImpl(this._db, this._bus);
  final DatabaseHelper _db;
  final DbChangeBus _bus;

  @override
  Future<Lyrics?> getLyricsBySongId(int songId) async {
    final row = await _db.getLyricsBySongId(songId);
    if (row == null) return null;
    return Lyrics(
      songId: (row['songId'] as num).toInt(),
      lyricsText: row['lyricsText'] as String,
      hasLrc: (row['hasLrc'] as num).toInt() != 0,
    );
  }

  @override
  Future<void> saveLyrics(Lyrics lyrics) async {
    await _db.upsertLyrics({
      'songId': lyrics.songId,
      'lyricsText': lyrics.lyricsText,
      'hasLrc': lyrics.hasLrc ? 1 : 0,
    });
    _bus.notify();
  }

  @override
  Future<void> deleteLyrics(int songId) async {
    await _db.deleteLyrics(songId);
    _bus.notify();
  }
}
