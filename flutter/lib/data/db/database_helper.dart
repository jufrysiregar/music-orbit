import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// SQLite access layer — a faithful port of `MusicOrbitDatabase.sq`.
///
/// Schema, queries and column names are identical to the SQLDelight module so the
/// data shape and behaviour match the KMP app exactly.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const String _dbName = 'musicorbit.db';
  static const int _dbVersion = 2;

  Database? _database;
  Future<Database>? _opening;

  /// Memoised open: concurrent callers await the SAME future, so the database is opened
  /// exactly once. Without this, parallel startup queries (scan write + player/library reads)
  /// each see a null handle and race to openDatabase() -> multiple handles -> SQLITE_BUSY.
  Future<Database> get database async {
    final existing = _database;
    if (existing != null) return existing;
    return _opening ??= _open();
  }

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), _dbName);
    final db = await openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async {
        // Required for Lyrics -> Song ON DELETE CASCADE to actually fire.
        await db.execute('PRAGMA foreign_keys = ON');
        // Wait instead of erroring on transient lock contention.
        await db.execute('PRAGMA busy_timeout = 5000');
      },
      onCreate: (db, version) async {
        await db.execute(_createSong);
        await db.execute(_createLyrics);
      },
      onUpgrade: (db, oldV, newV) async {
        // v2: add the soft-delete (Trash) flag.
        if (oldV < 2) {
          await db.execute('ALTER TABLE Song ADD COLUMN isDeleted INTEGER NOT NULL DEFAULT 0');
        }
      },
    );
    _database = db;
    return db;
  }

  static const String _createSong = '''
    CREATE TABLE IF NOT EXISTS Song (
      id          INTEGER NOT NULL PRIMARY KEY,
      title       TEXT    NOT NULL,
      artist      TEXT    NOT NULL,
      album       TEXT    NOT NULL,
      duration    INTEGER NOT NULL,
      filePath    TEXT    NOT NULL,
      albumArtUri TEXT,
      playCount   INTEGER NOT NULL DEFAULT 0,
      dateAdded   INTEGER NOT NULL,
      isDeleted   INTEGER NOT NULL DEFAULT 0
    )
  ''';

  static const String _createLyrics = '''
    CREATE TABLE IF NOT EXISTS Lyrics (
      songId      INTEGER NOT NULL PRIMARY KEY REFERENCES Song(id) ON DELETE CASCADE,
      lyricsText  TEXT    NOT NULL,
      hasLrc      INTEGER NOT NULL DEFAULT 0
    )
  ''';

  // ── Song queries ───────────────────────────────────────────────────────────

  /// getAllSongs: SELECT * FROM Song ORDER BY title ASC
  Future<List<Map<String, Object?>>> getAllSongs() async =>
      (await database).query('Song', where: 'isDeleted = 0', orderBy: 'title ASC');

  /// getSongsByDateAdded / ByPlayCount / ByArtist (kept for parity; sorting also
  /// happens in-memory in the Home view-model like the original).
  Future<List<Map<String, Object?>>> getSongsByDateAdded() async =>
      (await database).query('Song', where: 'isDeleted = 0', orderBy: 'dateAdded DESC');

  Future<List<Map<String, Object?>>> getSongsByPlayCount() async =>
      (await database).query('Song', where: 'isDeleted = 0', orderBy: 'playCount DESC');

  Future<List<Map<String, Object?>>> getSongsByArtist() async =>
      (await database).query('Song', where: 'isDeleted = 0', orderBy: 'artist ASC');

  /// Deleted (Trash) songs.
  Future<List<Map<String, Object?>>> getDeletedSongs() async =>
      (await database).query('Song', where: 'isDeleted = 1', orderBy: 'title ASC');

  /// searchSongs: WHERE (title LIKE %q% OR artist LIKE %q%) AND isDeleted = 0
  Future<List<Map<String, Object?>>> searchSongs(String query) async =>
      (await database).query(
        'Song',
        where: 'isDeleted = 0 AND (title LIKE ? OR artist LIKE ?)',
        whereArgs: ['%$query%', '%$query%'],
      );

  /// getSongsWithLyrics: active (non-deleted) songs LEFT JOIN Lyrics.
  Future<List<Map<String, Object?>>> getSongsWithLyrics() async =>
      (await database).rawQuery(
        'SELECT s.*, l.lyricsText AS l_text, l.hasLrc AS l_hasLrc '
        'FROM Song s LEFT JOIN Lyrics l ON s.id = l.songId WHERE s.isDeleted = 0',
      );

  /// Soft-delete (move to Trash) / restore / hard-delete by id list.
  Future<void> setDeletedFlag(List<int> ids, bool deleted) async {
    if (ids.isEmpty) return;
    final placeholders = List.filled(ids.length, '?').join(',');
    await (await database).rawUpdate(
      'UPDATE Song SET isDeleted = ? WHERE id IN ($placeholders)',
      [deleted ? 1 : 0, ...ids],
    );
  }

  Future<void> hardDeleteSongs(List<int> ids) async {
    if (ids.isEmpty) return;
    final placeholders = List.filled(ids.length, '?').join(',');
    // Lyrics cascade via foreign key.
    await (await database).delete('Song', where: 'id IN ($placeholders)', whereArgs: ids);
  }

  Future<void> upsertSong(Map<String, Object?> values) async =>
      (await database).insert('Song', values, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<void> upsertSongsInTransaction(List<Map<String, Object?>> rows) async {
    final db = await database;
    await db.transaction((txn) async {
      for (final row in rows) {
        // Preserve the existing playCount on re-scan: a scan runs on startup / resume /
        // pull-to-refresh, and overwriting playCount to 0 each time was what broke the
        // "Paling sering diputar" (Most played) sort. New songs still start at 0 (the row's
        // value); only metadata columns are refreshed for already-known songs.
        await txn.rawInsert(
          'INSERT INTO Song(id, title, artist, album, duration, filePath, albumArtUri, playCount, dateAdded) '
          'VALUES(?, ?, ?, ?, ?, ?, ?, ?, ?) '
          'ON CONFLICT(id) DO UPDATE SET '
          'title=excluded.title, artist=excluded.artist, album=excluded.album, '
          'duration=excluded.duration, filePath=excluded.filePath, '
          'albumArtUri=excluded.albumArtUri, dateAdded=excluded.dateAdded',
          [
            row['id'],
            row['title'],
            row['artist'],
            row['album'],
            row['duration'],
            row['filePath'],
            row['albumArtUri'],
            row['playCount'],
            row['dateAdded'],
          ],
        );
      }
    });
  }

  Future<void> incrementPlayCount(int songId) async =>
      (await database).rawUpdate(
        'UPDATE Song SET playCount = playCount + 1 WHERE id = ?',
        [songId],
      );

  /// Delete every song whose id is not in [keepIds] (prune files removed from the device).
  /// Lyrics rows for removed songs cascade-delete (foreign key + ON DELETE CASCADE).
  Future<void> deleteSongsNotIn(Set<int> keepIds) async {
    final db = await database;
    if (keepIds.isEmpty) {
      await db.delete('Song');
      return;
    }
    final placeholders = List.filled(keepIds.length, '?').join(',');
    await db.delete(
      'Song',
      where: 'id NOT IN ($placeholders)',
      whereArgs: keepIds.toList(),
    );
  }

  Future<Map<String, Object?>?> getSongById(int id) async {
    final rows = await (await database).query('Song', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : rows.first;
  }

  // ── Lyrics queries ───────────────────────────────────────────────────────────

  Future<Map<String, Object?>?> getLyricsBySongId(int songId) async {
    final rows = await (await database).query('Lyrics', where: 'songId = ?', whereArgs: [songId], limit: 1);
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> upsertLyrics(Map<String, Object?> values) async =>
      (await database).insert('Lyrics', values, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<void> deleteLyrics(int songId) async =>
      (await database).delete('Lyrics', where: 'songId = ?', whereArgs: [songId]);
}
