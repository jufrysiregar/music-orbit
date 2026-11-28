import 'song.dart';

/// Port of `QueueItem.kt` — a playable queue entry carrying everything the platform
/// player needs to play audio AND drive the rich system UI (notification artwork,
/// lock-screen / Bluetooth metadata).
class QueueItem {
  const QueueItem({
    required this.filePath,
    required this.songId,
    this.title = '',
    this.artist = '',
    this.album,
    this.artworkUri,
  });

  final String filePath;
  final int songId;
  final String title;
  final String artist;
  final String? album;
  final String? artworkUri;
}

/// Shared mapping so the player and the widget build queue entries identically.
QueueItem songToQueueItem(Song song) => QueueItem(
      filePath: song.filePath,
      songId: song.id,
      title: song.title,
      artist: song.artist,
      album: song.album,
      artworkUri: song.albumArtUri,
    );
