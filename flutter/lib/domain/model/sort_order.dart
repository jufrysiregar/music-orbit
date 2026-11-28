/// Port of `SortOrder.kt`.
enum SortOrder {
  dateAdded,
  playCount,
  title,
  favorites,
  artist;

  String get storageKey => switch (this) {
        SortOrder.dateAdded => 'DATE_ADDED',
        SortOrder.playCount => 'PLAY_COUNT',
        SortOrder.title => 'TITLE',
        SortOrder.favorites => 'FAVORITES',
        SortOrder.artist => 'ARTIST',
      };

  static SortOrder fromKey(String? key) {
    switch (key) {
      case 'PLAY_COUNT':
        return SortOrder.playCount;
      case 'TITLE':
        return SortOrder.title;
      case 'FAVORITES':
        return SortOrder.favorites;
      case 'ARTIST':
        return SortOrder.artist;
      case 'DATE_ADDED':
      default:
        return SortOrder.dateAdded;
    }
  }
}
