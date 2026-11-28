import 'dart:async';

import '../../domain/model/song.dart';
import '../../domain/model/song_data.dart';
import '../../domain/repository/song_repository.dart';
import '../db/database_helper.dart';
import '../db/db_change_bus.dart';

/// Port of `SongRepositoryImpl.kt`, with reactive re-emission via [DbChangeBus].
class SongRepositoryImpl implements SongRepository {
  SongRepositoryImpl(this._db, this._bus);
  final DatabaseHelper _db;
  final DbChangeBus _bus;

  Song _fromSongRow(Map<String, Object?> r, {bool? hasLyrics}) => Song(
        id: (r['id'] as num).toInt(),
        title: r['title'] as String,
        artist: r['artist'] as String,
        album: r['album'] as String,
        duration: (r['duration'] as num).toInt(),
        filePath: r['filePath'] as String,
        albumArtUri: r['albumArtUri'] as String?,
        playCount: (r['playCount'] as num?)?.toInt() ?? 0,
        dateAdded: (r['dateAdded'] as num).toInt(),
        hasLyrics: hasLyrics ?? false,
        isDeleted: (r['isDeleted'] as num?)?.toInt() != 0,
      );

  Stream<List<Song>> _reactive(Future<List<Song>> Function() query) async* {
    yield await query();
    yield* _bus.changes.asyncMap((_) => query());
  }

  @override
  Stream<List<Song>> getAllSongs() =>
      _reactive(() async => (await _db.getAllSongs()).map((r) => _fromSongRow(r)).toList());

  @override
  Stream<List<Song>> getSongsWithLyrics() => _reactive(() async {
        final rows = await _db.getSongsWithLyrics();
        return rows
            .map((r) => _fromSongRow(r, hasLyrics: r['l_text'] != null))
            .toList();
      });

  @override
  Stream<List<Song>> searchSongs(String query) => _reactive(() async {
        final rows = await _db.searchSongs(query);
        return rows.map((r) => _fromSongRow(r)).toList();
      });

  @override
  Stream<List<Song>> getDeletedSongs() => _reactive(() async {
        final rows = await _db.getDeletedSongs();
        return rows.map((r) => _fromSongRow(r, hasLyrics: true)).toList();
      });

  @override
  Future<void> softDeleteSongs(List<int> ids) async {
    await _db.setDeletedFlag(ids, true);
    _bus.notify();
  }

  @override
  Future<void> restoreSongs(List<int> ids) async {
    await _db.setDeletedFlag(ids, false);
    _bus.notify();
  }

  @override
  Future<void> hardDeleteSongs(List<int> ids) async {
    await _db.hardDeleteSongs(ids);
    _bus.notify();
  }

  @override
  Future<void> upsertSong(Song song) async {
    await _db.upsertSong({
      'id': song.id,
      'title': song.title,
      'artist': song.artist,
      'album': song.album,
      'duration': song.duration,
      'filePath': song.filePath,
      'albumArtUri': song.albumArtUri,
      'playCount': song.playCount,
      'dateAdded': song.dateAdded,
    });
    _bus.notify();
  }

  @override
  Future<void> upsertSongs(List<SongData> songs) async {
    await _db.upsertSongsInTransaction(
      songs
          .map((s) => {
                'id': s.id,
                'title': s.title,
                'artist': s.artist,
                'album': s.album,
                'duration': s.duration,
                'filePath': s.filePath,
                'albumArtUri': s.albumArtUri,
                'playCount': 0,
                'dateAdded': s.dateAdded,
              })
          .toList(),
    );
    _bus.notify();
  }

  @override
  Future<void> incrementPlayCount(int songId) async {
    await _db.incrementPlayCount(songId);
    _bus.notify();
  }

  @override
  Future<void> deleteSongsNotIn(Set<int> keepIds) async {
    await _db.deleteSongsNotIn(keepIds);
    _bus.notify();
  }

  @override
  Future<Song?> getSongById(int songId) async {
    final row = await _db.getSongById(songId);
    return row == null ? null : _fromSongRow(row);
  }
}
