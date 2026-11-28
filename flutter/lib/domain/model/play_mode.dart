/// Port of `PlayMode.kt`.
enum PlayMode {
  repeatOne, // Ulangi 1 Lagu
  sequential, // Urutan Normal
  shuffle; // Acak / Random

  /// Cycles: SEQUENTIAL -> SHUFFLE -> REPEAT_ONE -> SEQUENTIAL
  /// (matches PlayerViewModel.cyclePlayMode).
  PlayMode get next {
    switch (this) {
      case PlayMode.sequential:
        return PlayMode.shuffle;
      case PlayMode.shuffle:
        return PlayMode.repeatOne;
      case PlayMode.repeatOne:
        return PlayMode.sequential;
    }
  }

  String get storageKey => name.toUpperCase();

  static PlayMode fromKey(String? key) {
    switch (key) {
      case 'REPEAT_ONE':
        return PlayMode.repeatOne;
      case 'SHUFFLE':
        return PlayMode.shuffle;
      case 'SEQUENTIAL':
      default:
        return PlayMode.sequential;
    }
  }
}
