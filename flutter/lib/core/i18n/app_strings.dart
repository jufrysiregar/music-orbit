/// Central UI string table — a faithful port of `AppStrings.kt`.
///
/// The active [AppStrings] is chosen from the saved language preference so switching
/// language anywhere instantly re-renders every screen (via the Riverpod `appStringsProvider`).
class AppStrings {
  const AppStrings({
    required this.tagline,
    required this.search,
    required this.sort,
    required this.settings,
    required this.back,
    required this.clear,
    required this.closeSearch,
    required this.searchHint,
    required this.noSongs,
    required this.rescan,
    required this.sortNewest,
    required this.sortMostPlayed,
    required this.sortTitleAz,
    required this.sortArtist,
    required this.sortFavorites,
    required this.sleepLabel,
    required this.noSong,
    required this.previous,
    required this.next,
    required this.play,
    required this.pause,
    required this.equalizer,
    required this.lyrics,
    required this.modeSequential,
    required this.modeShuffle,
    required this.modeRepeatOne,
    required this.modePrefix,
    required this.editInfoTitle,
    required this.songTitleLabel,
    required this.artistLabel,
    required this.cancel,
    required this.save,
    required this.changePhoto,
    required this.editOrPaste,
    required this.noLyricsHint,
    required this.pasteHere,
    required this.pastePlaceholder,
    required this.searchLyrics,
    required this.saveLyrics,
    required this.searchLyricsGoogle,
    required this.editLyrics,
    required this.settingsTitle,
    required this.sleepTimer,
    required this.sleepOff,
    required this.minutesUnit,
    required this.themeTitle,
    required this.themeLight,
    required this.themeDark,
    required this.themeSystem,
    required this.aboutApp,
    required this.pickTheme,
    required this.sleepTitle,
    required this.sleepDesc,
    required this.sleepCustom,
    required this.aboutTitle,
    required this.versionLabel,
    required this.enableEqualizer,
    required this.preset,
    required this.bandFrequencies,
    required this.eqUnavailable,
    required this.bandWord,
    required this.permissionTitle,
    required this.permissionBody,
    required this.languageOption,
    required this.languageTitle,
    required this.langIndonesian,
    required this.langEnglish,
    required this.favorite,
  });

  final String tagline;
  final String search;
  final String sort;
  final String settings;
  final String back;
  final String clear;
  final String closeSearch;
  final String searchHint;
  final String noSongs;
  final String rescan;
  final String sortNewest;
  final String sortMostPlayed;
  final String sortTitleAz;
  final String sortArtist;
  final String sortFavorites;
  final String sleepLabel;
  final String noSong;
  final String previous;
  final String next;
  final String play;
  final String pause;
  final String equalizer;
  final String lyrics;
  final String modeSequential;
  final String modeShuffle;
  final String modeRepeatOne;
  final String modePrefix;
  final String editInfoTitle;
  final String songTitleLabel;
  final String artistLabel;
  final String cancel;
  final String save;
  final String changePhoto;
  final String editOrPaste;
  final String noLyricsHint;
  final String pasteHere;
  final String pastePlaceholder;
  final String searchLyrics;
  final String saveLyrics;
  final String searchLyricsGoogle;
  final String editLyrics;
  final String settingsTitle;
  final String sleepTimer;
  final String sleepOff;
  final String minutesUnit;
  final String themeTitle;
  final String themeLight;
  final String themeDark;
  final String themeSystem;
  final String aboutApp;
  final String pickTheme;
  final String sleepTitle;
  final String sleepDesc;
  final String sleepCustom;
  final String aboutTitle;
  final String versionLabel;
  final String enableEqualizer;
  final String preset;
  final String bandFrequencies;
  final String eqUnavailable;
  final String bandWord;
  final String permissionTitle;
  final String permissionBody;
  final String languageOption;
  final String languageTitle;
  final String langIndonesian;
  final String langEnglish;
  final String favorite;
}

const AppStrings indonesianStrings = AppStrings(
  tagline: 'Musikmu, orbitmu',
  search: 'Cari',
  sort: 'Urutkan',
  settings: 'Pengaturan',
  back: 'Kembali',
  clear: 'Hapus',
  closeSearch: 'Tutup pencarian',
  searchHint: 'Cari lagu atau artis...',
  noSongs: 'Tidak ada musik ditemukan',
  rescan: 'Pindai Ulang',
  sortNewest: 'Terbaru',
  sortMostPlayed: 'Paling sering diputar',
  sortTitleAz: 'A - Z',
  sortArtist: 'Artis',
  sortFavorites: 'Favorit',
  sleepLabel: 'Tidur',
  noSong: 'Tidak ada lagu',
  previous: 'Sebelumnya',
  next: 'Berikutnya',
  play: 'Putar',
  pause: 'Jeda',
  equalizer: 'Equalizer',
  lyrics: 'Lirik',
  modeSequential: 'Berurut',
  modeShuffle: 'Acak',
  modeRepeatOne: 'Sekali',
  modePrefix: 'Mode',
  editInfoTitle: 'Edit Informasi Lagu',
  songTitleLabel: 'Judul Lagu',
  artistLabel: 'Artis / Penyanyi',
  cancel: 'Batal',
  save: 'Simpan',
  changePhoto: 'Ganti foto',
  editOrPaste: 'Edit atau tempel lirik baru:',
  noLyricsHint: 'Belum ada lirik. Cari di Google lalu tempel di bawah.',
  pasteHere: 'Tempel lirik di sini...',
  pastePlaceholder: 'Salin lirik dari browser, lalu tempel di sini',
  searchLyrics: 'Cari Lirik',
  saveLyrics: 'Simpan Lirik',
  searchLyricsGoogle: 'Cari Lirik di Google',
  editLyrics: 'Edit Lirik',
  settingsTitle: 'Pengaturan',
  sleepTimer: 'Pengaturan Waktu Tidur',
  sleepOff: 'Tidak aktif',
  minutesUnit: 'menit',
  themeTitle: 'Tema',
  themeLight: 'Terang',
  themeDark: 'Gelap',
  themeSystem: 'Sistem',
  aboutApp: 'Tentang Aplikasi',
  pickTheme: 'Pilih Tema',
  sleepTitle: 'Waktu Tidur',
  sleepDesc: 'Musik akan berhenti otomatis setelah waktu yang dipilih.',
  sleepCustom: 'Kustom',
  aboutTitle: 'Tentang Aplikasi',
  versionLabel: 'Versi 1.1.1',
  enableEqualizer: 'Aktifkan Equalizer',
  preset: 'Preset',
  bandFrequencies: 'Band Frekuensi',
  eqUnavailable: 'Equalizer tidak tersedia. Putar lagu terlebih dahulu.',
  bandWord: 'Band',
  permissionTitle: 'Izin Akses Musik',
  permissionBody:
      'Music Orbit perlu izin untuk membaca file audio di perangkat kamu supaya bisa menampilkan dan memutar musik, serta menampilkan kontrol di notifikasi.',
  languageOption: 'Bahasa',
  languageTitle: 'Bahasa',
  langIndonesian: 'Bahasa Indonesia',
  langEnglish: 'English',
  favorite: 'Favorit',
);

const AppStrings englishStrings = AppStrings(
  tagline: 'Your music, your orbit',
  search: 'Search',
  sort: 'Sort',
  settings: 'Settings',
  back: 'Back',
  clear: 'Clear',
  closeSearch: 'Close search',
  searchHint: 'Search song or artist...',
  noSongs: 'No music found',
  rescan: 'Rescan',
  sortNewest: 'Newest',
  sortMostPlayed: 'Most played',
  sortTitleAz: 'A - Z',
  sortArtist: 'Artist',
  sortFavorites: 'Favorites',
  sleepLabel: 'Sleep',
  noSong: 'No song',
  previous: 'Previous',
  next: 'Next',
  play: 'Play',
  pause: 'Pause',
  equalizer: 'Equalizer',
  lyrics: 'Lyrics',
  modeSequential: 'Sequential',
  modeShuffle: 'Shuffle',
  modeRepeatOne: 'Repeat one',
  modePrefix: 'Mode',
  editInfoTitle: 'Edit Song Info',
  songTitleLabel: 'Song Title',
  artistLabel: 'Artist / Singer',
  cancel: 'Cancel',
  save: 'Save',
  changePhoto: 'Change photo',
  editOrPaste: 'Edit or paste new lyrics:',
  noLyricsHint: 'No lyrics yet. Search on Google then paste below.',
  pasteHere: 'Paste lyrics here...',
  pastePlaceholder: 'Copy lyrics from browser, then paste here',
  searchLyrics: 'Search Lyrics',
  saveLyrics: 'Save Lyrics',
  searchLyricsGoogle: 'Search Lyrics on Google',
  editLyrics: 'Edit Lyrics',
  settingsTitle: 'Settings',
  sleepTimer: 'Sleep Timer',
  sleepOff: 'Off',
  minutesUnit: 'min',
  themeTitle: 'Theme',
  themeLight: 'Light',
  themeDark: 'Dark',
  themeSystem: 'System',
  aboutApp: 'About App',
  pickTheme: 'Choose Theme',
  sleepTitle: 'Sleep Time',
  sleepDesc: 'Music will stop automatically after the selected time.',
  sleepCustom: 'Custom',
  aboutTitle: 'About App',
  versionLabel: 'Version 1.1.1',
  enableEqualizer: 'Enable Equalizer',
  preset: 'Preset',
  bandFrequencies: 'Frequency Bands',
  eqUnavailable: 'Equalizer unavailable. Play a song first.',
  bandWord: 'Band',
  permissionTitle: 'Music Access Permission',
  permissionBody:
      'Music Orbit needs permission to read audio files on your device so it can show and play music, and display controls in the notification.',
  languageOption: 'Language',
  languageTitle: 'Language',
  langIndonesian: 'Bahasa Indonesia',
  langEnglish: 'English',
  favorite: 'Favorite',
);

AppStrings stringsFor(String lang) => lang == 'en' ? englishStrings : indonesianStrings;
