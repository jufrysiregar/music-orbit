import 'dart:async';
import 'dart:io';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../domain/model/lyrics.dart';
import '../../domain/model/song_data.dart';

/// Port of `MusicScanner.android.kt`.
///
/// Scans the device library via MediaStore (`on_audio_query`), applies the same
/// ID3-with-filename fallback rules, and finds sibling `.lrc` / `.txt` lyrics files.
class MusicScanner {
  MusicScanner({OnAudioQuery? query}) : _query = query ?? OnAudioQuery();

  final OnAudioQuery _query;

  /// Single-flight MUTEX for the native `querySongs` call. `on_audio_query` stores one
  /// global method-channel reply object, so two overlapping `querySongs` calls submit the
  /// reply twice and crash the process with IllegalStateException("Reply already submitted").
  /// STATIC (not per-instance) because the plugin-side reply slot is global. A second caller
  /// simply AWAITS the in-flight query instead of touching the channel again.
  static Completer<List<SongModel>?>? _ongoingQuery;

  static const String _unknownArtist = 'Artis tidak diketahui';
  static const String _unknownAlbum = 'Album tidak diketahui';

  /// True only when the OS audio permission is actually granted (READ_MEDIA_AUDIO on
  /// Android 13+, READ_EXTERNAL_STORAGE on <= 12). Never queries MediaStore before this.
  Future<bool> _hasAudioPermission() async {
    try {
      if (await Permission.audio.isGranted) return true;
      if (await Permission.storage.isGranted) return true;
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Runs `querySongs` under the shared mutex. Returns the song list, or **null** on
  /// failure / cancellation — callers must treat null as "skip, do not prune".
  Future<List<SongModel>?> _querySongsLocked() async {
    final ongoing = _ongoingQuery;
    if (ongoing != null) return ongoing.future; // await the in-flight native query

    final completer = Completer<List<SongModel>?>();
    _ongoingQuery = completer;
    try {
      // NOTE: we deliberately do NOT call _query.permissionsStatus()/permissionsRequest() here.
      // Those are separate method-channel calls sharing the same static reply object as
      // querySongs; overlapping them is what triggers the fatal "Reply already submitted".
      // Permission is already granted by the gate, so we query directly.
      final files = await _query.querySongs(
        sortType: SongSortType.DATE_ADDED,
        orderType: OrderType.DESC_OR_GREATER,
      );
      completer.complete(files);
      return files;
    } catch (_) {
      completer.complete(null);
      return null;
    } finally {
      _ongoingQuery = null;
    }
  }

  /// Returns the scanned songs, or **null** if permission is missing or the scan errored
  /// (e.g. transient MediaStore failure). Callers must NOT prune the DB when this is null.
  Future<List<SongData>?> scanAudioFiles() async {
    // Do not touch on_audio_query until audio access is truly granted.
    if (!await _hasAudioPermission()) return null;

    try {
      final files = await _querySongsLocked();
      if (files == null) return null; // native scan failed -> caller must skip pruning

      final results = <SongData>[];
      for (final f in files) {
        final durationMs = f.duration ?? 0;
        // Mirror the original MediaStore selection: DURATION >= 10000 AND IS_MUSIC != 0.
        if (durationMs < 10000) continue;
        if (f.isMusic == false) continue;

        final id = f.id;
        final realPath = f.data; // filesystem path (used for .lrc/.txt sibling lookup)
        final playUri = f.uri ?? '';

        final rawTitle = (f.title ?? '').trim();
        final rawArtist = (f.artist ?? '').trim();
        final rawAlbum = (f.album ?? '').trim();

        final title = (rawTitle.isNotEmpty && rawTitle != '<unknown>')
            ? rawTitle
            : _fileNameFallback(realPath, id);
        final artist = (rawArtist.isNotEmpty && rawArtist != '<unknown>')
            ? rawArtist
            : _tryId3Artist(realPath);
        final album = (rawAlbum.isNotEmpty && rawAlbum != '<unknown>')
            ? rawAlbum
            : _unknownAlbum;

        // MediaStore DATE_ADDED is in seconds; original stored epoch millis.
        final dateAdded = (f.dateAdded ?? 0) * 1000;
        // Album art content uri (same construction as the KMP scanner).
        final albumArtUri = f.albumId != null
            ? 'content://media/external/audio/albumart/${f.albumId}'
            : null;

        results.add(SongData(
          id: id,
          title: title,
          artist: artist,
          album: album,
          duration: durationMs,
          filePath: playUri,
          albumArtUri: albumArtUri,
          dateAdded: dateAdded,
          realFilePath: (realPath != null && realPath.isNotEmpty) ? realPath : null,
        ));
      }
      return results;
    } catch (_) {
      return null; // scan failed -> caller must skip pruning
    }
  }

  /// Look for sibling `.lrc` / `.txt` files matching each song's real path (.lrc wins).
  Future<List<Lyrics>> scanLyricsForSongs(List<SongData> songs) async {
    final out = <Lyrics>[];
    var i = 0;
    for (final song in songs) {
      final realPath = song.realFilePath;
      if (realPath == null) continue;
      final lyrics = await _findLyricsForFile(song.id, realPath);
      if (lyrics != null) out.add(lyrics);
      // Yield to the event loop periodically so the UI isolate can paint the spinner /
      // stay responsive instead of freezing while scanning many files.
      if ((++i % 12) == 0) await Future<void>.delayed(Duration.zero);
    }
    return out;
  }

  // All file access is ASYNC (dart:io runs it on the background I/O pool) so it never blocks
  // the UI isolate — synchronous reads were what froze the loading spinner during the scan.
  Future<Lyrics?> _findLyricsForFile(int songId, String audioFilePath) async {
    final File audioFile;
    try {
      audioFile = File(audioFilePath);
    } catch (_) {
      return null;
    }
    final bool audioExists;
    try {
      audioExists = await audioFile.exists();
    } catch (_) {
      return null;
    }
    if (!audioExists) return null;

    final name = audioFile.uri.pathSegments.last;
    final dot = name.lastIndexOf('.');
    final baseName = dot > 0 ? name.substring(0, dot) : name;
    final parent = audioFile.parent;

    Future<Lyrics?> tryRead(String fileName, bool isLrc) async {
      try {
        final file = File('${parent.path}/$fileName');
        if (!await file.exists()) return null;
        final raw = (await file.readAsString()).trim();
        final text = isLrc ? _stripLrcTimestamps(raw) : raw;
        if (text.trim().isEmpty) return null;
        return Lyrics(songId: songId, lyricsText: text, hasLrc: isLrc);
      } catch (_) {
        return null; // may fail on Android 10+ scoped storage
      }
    }

    // 1. .lrc  2. .LRC  3. .txt  4. .TXT
    for (final entry in [
      ('$baseName.lrc', true),
      ('$baseName.LRC', true),
      ('$baseName.txt', false),
      ('$baseName.TXT', false),
    ]) {
      final l = await tryRead(entry.$1, entry.$2);
      if (l != null) return l;
    }

    // 5. folder-level lyrics.lrc / Lyrics.txt (common for albums)
    for (final entry in [
      ('lyrics.lrc', true),
      ('Lyrics.lrc', true),
      ('lyrics.txt', false),
      ('Lyrics.txt', false),
    ]) {
      final l = await tryRead(entry.$1, entry.$2);
      if (l != null) return l;
    }

    return null;
  }

  /// Remove LRC timestamp markers (e.g. [00:01.23]) and metadata lines ([ar:..]).
  static final RegExp _lrcLine = RegExp(r'\[\d{2}:\d{2}[.:]\d{2,3}\](.*)');

  String _stripLrcTimestamps(String text) {
    final lines = <String>[];
    for (final line in text.split('\n')) {
      final match = _lrcLine.firstMatch(line);
      if (match != null) {
        final t = match.group(1)?.trim();
        if (t != null && t.isNotEmpty) lines.add(t);
      } else if (line.startsWith('[')) {
        // metadata line — skip
      } else {
        final t = line.trim();
        if (t.isNotEmpty) lines.add(t);
      }
    }
    return lines.isEmpty ? text : lines.join('\n');
  }

  String _fileNameFallback(String filePath, int id) {
    if (filePath.isEmpty) return 'Lagu $id';
    final name = File(filePath).uri.pathSegments.last;
    final dot = name.lastIndexOf('.');
    final base = dot > 0 ? name.substring(0, dot) : name;
    final cleaned = base.replaceAll('_', ' ').replaceAll('-', ' ').trim();
    return cleaned.isEmpty ? 'Lagu $id' : cleaned;
  }

  /// Last-resort ID3 artist read from the real file (MediaMetadataRetriever equivalent).
  String _tryId3Artist(String filePath) {
    if (filePath.isEmpty || filePath.startsWith('content://')) return _unknownArtist;
    try {
      final meta = readMetadata(File(filePath));
      final artist = meta.artist ?? meta.albumArtist;
      final trimmed = artist?.trim();
      if (trimmed != null && trimmed.isNotEmpty && trimmed != '<unknown>') return trimmed;
      return _unknownArtist;
    } catch (_) {
      return _unknownArtist;
    }
  }
}
