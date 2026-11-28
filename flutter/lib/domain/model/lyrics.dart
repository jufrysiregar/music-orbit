/// Port of `Lyrics.kt`.
class Lyrics {
  const Lyrics({
    required this.songId,
    required this.lyricsText,
    this.hasLrc = false,
  });

  final int songId;
  final String lyricsText;
  final bool hasLrc; // true if a .lrc file is linked

  Lyrics copyWith({String? lyricsText, bool? hasLrc}) => Lyrics(
        songId: songId,
        lyricsText: lyricsText ?? this.lyricsText,
        hasLrc: hasLrc ?? this.hasLrc,
      );
}
