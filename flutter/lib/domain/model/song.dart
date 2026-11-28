/// Port of `Song.kt` (domain model persisted in the DB).
class Song {
  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.duration, // milliseconds
    required this.filePath, // content URI used for playback
    this.albumArtUri,
    this.playCount = 0,
    required this.dateAdded, // epoch millis
    this.hasLyrics = false,
    this.isDeleted = false,
  });

  final int id;
  final String title;
  final String artist;
  final String album;
  final int duration;
  final String filePath;
  final String? albumArtUri;
  final int playCount;
  final int dateAdded;
  final bool hasLyrics;
  final bool isDeleted; // soft-delete (Trash) flag

  Song copyWith({
    String? title,
    String? artist,
    String? album,
    int? duration,
    String? filePath,
    String? albumArtUri,
    bool clearAlbumArt = false,
    int? playCount,
    int? dateAdded,
    bool? hasLyrics,
    bool? isDeleted,
  }) {
    return Song(
      id: id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      duration: duration ?? this.duration,
      filePath: filePath ?? this.filePath,
      albumArtUri: clearAlbumArt ? null : (albumArtUri ?? this.albumArtUri),
      playCount: playCount ?? this.playCount,
      dateAdded: dateAdded ?? this.dateAdded,
      hasLyrics: hasLyrics ?? this.hasLyrics,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }
}
