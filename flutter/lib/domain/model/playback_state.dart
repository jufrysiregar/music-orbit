import 'play_mode.dart';
import 'song.dart';

/// Port of `PlaybackState.kt` — the immutable snapshot the player UI renders.
class PlaybackState {
  const PlaybackState({
    this.currentSong,
    this.isPlaying = false,
    this.currentPosition = 0,
    this.duration = 0,
    this.playMode = PlayMode.sequential,
  });

  final Song? currentSong;
  final bool isPlaying;
  final int currentPosition; // milliseconds
  final int duration; // milliseconds
  final PlayMode playMode;

  PlaybackState copyWith({
    Song? currentSong,
    bool? isPlaying,
    int? currentPosition,
    int? duration,
    PlayMode? playMode,
    bool clearSong = false,
  }) {
    return PlaybackState(
      currentSong: clearSong ? null : (currentSong ?? this.currentSong),
      isPlaying: isPlaying ?? this.isPlaying,
      currentPosition: currentPosition ?? this.currentPosition,
      duration: duration ?? this.duration,
      playMode: playMode ?? this.playMode,
    );
  }
}
