import 'song.dart';

/// Port of `SongData.kt` — the transfer object returned by the scanner before persistence.
///
/// [realFilePath] locates sibling `.lrc`/`.txt` files during scanning; it is NOT persisted.
class SongData {
  const SongData({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.duration,
    required this.filePath, // content URI used for playback
    this.albumArtUri,
    required this.dateAdded,
    this.realFilePath,
  });

  final int id;
  final String title;
  final String artist;
  final String album;
  final int duration;
  final String filePath;
  final String? albumArtUri;
  final int dateAdded;
  final String? realFilePath;

  /// Converts scanned data into a persistable [Song] (playCount starts at 0).
  Song toSong() => Song(
        id: id,
        title: title,
        artist: artist,
        album: album,
        duration: duration,
        filePath: filePath,
        albumArtUri: albumArtUri,
        playCount: 0,
        dateAdded: dateAdded,
      );
}
