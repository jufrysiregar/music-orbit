/// Central UI string table — ported/extended from `AppStrings.kt`.
///
/// The active [AppStrings] is chosen from the saved language preference so switching
/// language anywhere instantly re-renders every screen (via the Riverpod `appStringsProvider`).
/// 5 languages: Indonesian (default), English, Simplified Chinese, Japanese, Korean.
import '../theme/theme_choice.dart';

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
    required this.mostPlayedEmpty,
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
    required this.themeOrbit1,
    required this.themeOrbit2,
    required this.themeFeminine1,
    required this.themeFeminine2,
    required this.themeGentle1,
    required this.themeGentle2,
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
    required this.langChinese,
    required this.langJapanese,
    required this.langKorean,
    required this.favorite,
    required this.deleteAction,
    required this.deletedSongs,
    required this.noDeletedSongs,
    required this.deleteConfirmTitle,
    required this.deleteConfirmBody,
    required this.yes,
    required this.no,
    required this.selectedSuffix,
    required this.restore,
    required this.permanentDelete,
    required this.permanentDeleteTitle,
    required this.permanentDeleteBody,
    required this.deletedToast,
    required this.restoredToast,
    required this.deleteFailedToast,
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
  final String mostPlayedEmpty;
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
  final String themeOrbit1;
  final String themeOrbit2;
  final String themeFeminine1;
  final String themeFeminine2;
  final String themeGentle1;
  final String themeGentle2;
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
  final String langChinese;
  final String langJapanese;
  final String langKorean;
  final String favorite;
  final String deleteAction;
  final String deletedSongs;
  final String noDeletedSongs;
  final String deleteConfirmTitle;
  final String deleteConfirmBody;
  final String yes;
  final String no;
  final String selectedSuffix;
  final String restore;
  final String permanentDelete;
  final String permanentDeleteTitle;
  final String permanentDeleteBody;
  final String deletedToast;
  final String restoredToast;
  final String deleteFailedToast;

  /// Localized label for a [ThemeChoice] (used by the fixed-order theme selector).
  String themeLabelFor(ThemeChoice choice) => switch (choice) {
        ThemeChoice.light => themeLight,
        ThemeChoice.dark => themeDark,
        ThemeChoice.system => themeSystem,
        ThemeChoice.orbit1 => themeOrbit1,
        ThemeChoice.orbit2 => themeOrbit2,
        ThemeChoice.feminine1 => themeFeminine1,
        ThemeChoice.feminine2 => themeFeminine2,
        ThemeChoice.gentle1 => themeGentle1,
        ThemeChoice.gentle2 => themeGentle2,
      };
}

const AppStrings indonesianStrings = AppStrings(
  tagline: 'Musikmu, orbitmu',
  search: 'Cari', sort: 'Urutkan', settings: 'Pengaturan', back: 'Kembali', clear: 'Hapus',
  closeSearch: 'Tutup pencarian', searchHint: 'Cari lagu atau artis...', noSongs: 'Tidak ada musik ditemukan',
  mostPlayedEmpty: 'Belum ada lagu yang sering diputar',
  rescan: 'Pindai Ulang', sortNewest: 'Terbaru', sortMostPlayed: 'Paling sering diputar', sortTitleAz: 'A - Z',
  sortArtist: 'Artis', sortFavorites: 'Favorit', sleepLabel: 'Tidur', noSong: 'Tidak ada lagu',
  previous: 'Sebelumnya', next: 'Berikutnya', play: 'Putar', pause: 'Jeda', equalizer: 'Equalizer',
  lyrics: 'Lirik', modeSequential: 'Berurut', modeShuffle: 'Acak', modeRepeatOne: 'Sekali', modePrefix: 'Mode',
  editInfoTitle: 'Edit Informasi Lagu', songTitleLabel: 'Judul Lagu', artistLabel: 'Artis / Penyanyi',
  cancel: 'Batal', save: 'Simpan', changePhoto: 'Ganti foto', editOrPaste: 'Edit atau tempel lirik baru:',
  noLyricsHint: 'Belum ada lirik. Cari di Google lalu tempel di bawah.', pasteHere: 'Tempel lirik di sini...',
  pastePlaceholder: 'Salin lirik dari browser, lalu tempel di sini', searchLyrics: 'Cari Lirik',
  saveLyrics: 'Simpan Lirik', searchLyricsGoogle: 'Cari Lirik di Google', editLyrics: 'Edit Lirik',
  settingsTitle: 'Pengaturan', sleepTimer: 'Pengatur Waktu Tidur', sleepOff: 'Tidak aktif', minutesUnit: 'menit',
  themeTitle: 'Tema', themeLight: 'Terang', themeDark: 'Gelap', themeSystem: 'Sistem',
  themeOrbit1: 'Tema 1 Musik Orbit', themeOrbit2: 'Tema 2 Musik Orbit', themeFeminine1: 'Feminim 1',
  themeFeminine2: 'Feminim 2', themeGentle1: 'Gentle 1', themeGentle2: 'Gentle 2',
  aboutApp: 'Tentang Aplikasi', pickTheme: 'Pilih Tema', sleepTitle: 'Waktu Tidur',
  sleepDesc: 'Musik akan berhenti otomatis setelah waktu yang dipilih.', sleepCustom: 'Kustom',
  aboutTitle: 'Tentang Aplikasi', versionLabel: 'Versi 1.0.6', enableEqualizer: 'Aktifkan Equalizer',
  preset: 'Preset', bandFrequencies: 'Band Frekuensi', eqUnavailable: 'Equalizer tidak tersedia. Putar lagu terlebih dahulu.',
  bandWord: 'Band', permissionTitle: 'Izin Akses Musik',
  permissionBody: 'Music Orbit perlu izin untuk membaca file audio di perangkat kamu supaya bisa menampilkan dan memutar musik, serta menampilkan kontrol di notifikasi.',
  languageOption: 'Bahasa', languageTitle: 'Bahasa', langIndonesian: 'Bahasa Indonesia', langEnglish: 'English',
  langChinese: '简体中文', langJapanese: '日本語', langKorean: '한국어', favorite: 'Favorit',
  deleteAction: 'Hapus', deletedSongs: 'Lagu yang Dihapus', noDeletedSongs: 'Tidak ada lagu yang dihapus',
  deleteConfirmTitle: 'Hapus Lagu', deleteConfirmBody: 'Apakah Anda ingin menghapus lagu ini?',
  yes: 'Iya', no: 'Tidak', selectedSuffix: 'dipilih', restore: 'Pulihkan', permanentDelete: 'Hapus Permanen',
  permanentDeleteTitle: 'Hapus Permanen', permanentDeleteBody: 'File audio akan dihapus permanen dari perangkat. Lanjutkan?',
  deletedToast: 'Lagu dipindahkan ke Lagu yang Dihapus', restoredToast: 'Lagu dipulihkan', deleteFailedToast: 'Gagal menghapus file',
);

const AppStrings englishStrings = AppStrings(
  tagline: 'Your music, your orbit',
  search: 'Search', sort: 'Sort', settings: 'Settings', back: 'Back', clear: 'Clear',
  closeSearch: 'Close search', searchHint: 'Search song or artist...', noSongs: 'No music found',
  mostPlayedEmpty: 'No frequently played songs yet',
  rescan: 'Rescan', sortNewest: 'Newest', sortMostPlayed: 'Most played', sortTitleAz: 'A - Z',
  sortArtist: 'Artist', sortFavorites: 'Favorites', sleepLabel: 'Sleep', noSong: 'No song',
  previous: 'Previous', next: 'Next', play: 'Play', pause: 'Pause', equalizer: 'Equalizer',
  lyrics: 'Lyrics', modeSequential: 'Sequential', modeShuffle: 'Shuffle', modeRepeatOne: 'Repeat one', modePrefix: 'Mode',
  editInfoTitle: 'Edit Song Info', songTitleLabel: 'Song Title', artistLabel: 'Artist / Singer',
  cancel: 'Cancel', save: 'Save', changePhoto: 'Change photo', editOrPaste: 'Edit or paste new lyrics:',
  noLyricsHint: 'No lyrics yet. Search on Google then paste below.', pasteHere: 'Paste lyrics here...',
  pastePlaceholder: 'Copy lyrics from browser, then paste here', searchLyrics: 'Search Lyrics',
  saveLyrics: 'Save Lyrics', searchLyricsGoogle: 'Search Lyrics on Google', editLyrics: 'Edit Lyrics',
  settingsTitle: 'Settings', sleepTimer: 'Sleep Timer', sleepOff: 'Off', minutesUnit: 'min',
  themeTitle: 'Theme', themeLight: 'Light', themeDark: 'Dark', themeSystem: 'System',
  themeOrbit1: 'Music Orbit Theme 1', themeOrbit2: 'Music Orbit Theme 2', themeFeminine1: 'Feminine 1',
  themeFeminine2: 'Feminine 2', themeGentle1: 'Gentle 1', themeGentle2: 'Gentle 2',
  aboutApp: 'About App', pickTheme: 'Choose Theme', sleepTitle: 'Sleep Time',
  sleepDesc: 'Music will stop automatically after the selected time.', sleepCustom: 'Custom',
  aboutTitle: 'About App', versionLabel: 'Version 1.0.6', enableEqualizer: 'Enable Equalizer',
  preset: 'Preset', bandFrequencies: 'Frequency Bands', eqUnavailable: 'Equalizer unavailable. Play a song first.',
  bandWord: 'Band', permissionTitle: 'Music Access Permission',
  permissionBody: 'Music Orbit needs permission to read audio files on your device so it can show and play music, and display controls in the notification.',
  languageOption: 'Language', languageTitle: 'Language', langIndonesian: 'Bahasa Indonesia', langEnglish: 'English',
  langChinese: '简体中文', langJapanese: '日本語', langKorean: '한국어', favorite: 'Favorite',
  deleteAction: 'Delete', deletedSongs: 'Deleted Songs', noDeletedSongs: 'No deleted songs',
  deleteConfirmTitle: 'Delete Song', deleteConfirmBody: 'Do you want to delete this song?',
  yes: 'Yes', no: 'No', selectedSuffix: 'selected', restore: 'Restore', permanentDelete: 'Delete Permanently',
  permanentDeleteTitle: 'Delete Permanently', permanentDeleteBody: 'The audio file will be permanently removed from the device. Continue?',
  deletedToast: 'Song moved to Deleted Songs', restoredToast: 'Song restored', deleteFailedToast: 'Failed to delete file',
);

const AppStrings chineseStrings = AppStrings(
  tagline: '你的音乐，你的轨道',
  search: '搜索', sort: '排序', settings: '设置', back: '返回', clear: '清除',
  closeSearch: '关闭搜索', searchHint: '搜索歌曲或艺术家...', noSongs: '未找到音乐',
  mostPlayedEmpty: '还没有常听的歌曲',
  rescan: '重新扫描', sortNewest: '最新', sortMostPlayed: '最常播放', sortTitleAz: 'A - Z',
  sortArtist: '艺术家', sortFavorites: '收藏', sleepLabel: '睡眠', noSong: '无歌曲',
  previous: '上一首', next: '下一首', play: '播放', pause: '暂停', equalizer: '均衡器',
  lyrics: '歌词', modeSequential: '顺序', modeShuffle: '随机', modeRepeatOne: '单曲循环', modePrefix: '模式',
  editInfoTitle: '编辑歌曲信息', songTitleLabel: '歌曲标题', artistLabel: '艺术家 / 歌手',
  cancel: '取消', save: '保存', changePhoto: '更换图片', editOrPaste: '编辑或粘贴新歌词：',
  noLyricsHint: '暂无歌词。请在谷歌搜索后粘贴到下方。', pasteHere: '在此粘贴歌词...',
  pastePlaceholder: '从浏览器复制歌词，然后粘贴到这里', searchLyrics: '搜索歌词',
  saveLyrics: '保存歌词', searchLyricsGoogle: '在谷歌搜索歌词', editLyrics: '编辑歌词',
  settingsTitle: '设置', sleepTimer: '睡眠定时', sleepOff: '关闭', minutesUnit: '分钟',
  themeTitle: '主题', themeLight: '浅色', themeDark: '深色', themeSystem: '系统',
  themeOrbit1: 'Music Orbit 主题 1', themeOrbit2: 'Music Orbit 主题 2', themeFeminine1: '柔美 1',
  themeFeminine2: '柔美 2', themeGentle1: '沉稳 1', themeGentle2: '沉稳 2',
  aboutApp: '关于应用', pickTheme: '选择主题', sleepTitle: '睡眠时间',
  sleepDesc: '音乐将在所选时间后自动停止。', sleepCustom: '自定义',
  aboutTitle: '关于应用', versionLabel: '版本 1.0.6', enableEqualizer: '启用均衡器',
  preset: '预设', bandFrequencies: '频段', eqUnavailable: '均衡器不可用。请先播放歌曲。',
  bandWord: '频段', permissionTitle: '音乐访问权限',
  permissionBody: 'Music Orbit 需要权限读取设备上的音频文件，以便显示和播放音乐，并在通知中显示控制。',
  languageOption: '语言', languageTitle: '语言', langIndonesian: 'Bahasa Indonesia', langEnglish: 'English',
  langChinese: '简体中文', langJapanese: '日本語', langKorean: '한국어', favorite: '收藏',
  deleteAction: '删除', deletedSongs: '已删除的歌曲', noDeletedSongs: '没有已删除的歌曲',
  deleteConfirmTitle: '删除歌曲', deleteConfirmBody: '您想删除这首歌曲吗？',
  yes: '是', no: '否', selectedSuffix: '已选择', restore: '恢复', permanentDelete: '永久删除',
  permanentDeleteTitle: '永久删除', permanentDeleteBody: '音频文件将从设备永久移除。继续吗？',
  deletedToast: '歌曲已移至已删除', restoredToast: '歌曲已恢复', deleteFailedToast: '删除文件失败',
);

const AppStrings japaneseStrings = AppStrings(
  tagline: 'あなたの音楽、あなたの軌道',
  search: '検索', sort: '並び替え', settings: '設定', back: '戻る', clear: 'クリア',
  closeSearch: '検索を閉じる', searchHint: '曲またはアーティストを検索...', noSongs: '音楽が見つかりません',
  mostPlayedEmpty: 'よく再生する曲はまだありません',
  rescan: '再スキャン', sortNewest: '最新', sortMostPlayed: '再生回数順', sortTitleAz: 'A - Z',
  sortArtist: 'アーティスト', sortFavorites: 'お気に入り', sleepLabel: 'スリープ', noSong: '曲なし',
  previous: '前へ', next: '次へ', play: '再生', pause: '一時停止', equalizer: 'イコライザー',
  lyrics: '歌詞', modeSequential: '順序', modeShuffle: 'シャッフル', modeRepeatOne: '1曲リピート', modePrefix: 'モード',
  editInfoTitle: '曲情報を編集', songTitleLabel: '曲名', artistLabel: 'アーティスト / 歌手',
  cancel: 'キャンセル', save: '保存', changePhoto: '写真を変更', editOrPaste: '歌詞を編集または貼り付け：',
  noLyricsHint: '歌詞がありません。Googleで検索して下に貼り付けてください。', pasteHere: 'ここに歌詞を貼り付け...',
  pastePlaceholder: 'ブラウザから歌詞をコピーしてここに貼り付け', searchLyrics: '歌詞を検索',
  saveLyrics: '歌詞を保存', searchLyricsGoogle: 'Googleで歌詞を検索', editLyrics: '歌詞を編集',
  settingsTitle: '設定', sleepTimer: 'スリープタイマー', sleepOff: 'オフ', minutesUnit: '分',
  themeTitle: 'テーマ', themeLight: 'ライト', themeDark: 'ダーク', themeSystem: 'システム',
  themeOrbit1: 'Music Orbit テーマ 1', themeOrbit2: 'Music Orbit テーマ 2', themeFeminine1: 'フェミニン 1',
  themeFeminine2: 'フェミニン 2', themeGentle1: 'ジェントル 1', themeGentle2: 'ジェントル 2',
  aboutApp: 'アプリ情報', pickTheme: 'テーマを選択', sleepTitle: 'スリープ時間',
  sleepDesc: '選択した時間の後、音楽は自動的に停止します。', sleepCustom: 'カスタム',
  aboutTitle: 'アプリ情報', versionLabel: 'バージョン 1.0.6', enableEqualizer: 'イコライザーを有効化',
  preset: 'プリセット', bandFrequencies: '周波数バンド', eqUnavailable: 'イコライザーを利用できません。まず曲を再生してください。',
  bandWord: 'バンド', permissionTitle: '音楽アクセスの許可',
  permissionBody: 'Music Orbit は音楽の表示・再生と通知の操作表示のため、デバイス上の音声ファイルの読み取り許可が必要です。',
  languageOption: '言語', languageTitle: '言語', langIndonesian: 'Bahasa Indonesia', langEnglish: 'English',
  langChinese: '简体中文', langJapanese: '日本語', langKorean: '한국어', favorite: 'お気に入り',
  deleteAction: '削除', deletedSongs: '削除した曲', noDeletedSongs: '削除した曲はありません',
  deleteConfirmTitle: '曲を削除', deleteConfirmBody: 'この曲を削除しますか？',
  yes: 'はい', no: 'いいえ', selectedSuffix: '選択', restore: '復元', permanentDelete: '完全に削除',
  permanentDeleteTitle: '完全に削除', permanentDeleteBody: '音声ファイルはデバイスから完全に削除されます。続行しますか？',
  deletedToast: '曲を削除した曲に移動しました', restoredToast: '曲を復元しました', deleteFailedToast: 'ファイルの削除に失敗しました',
);

const AppStrings koreanStrings = AppStrings(
  tagline: '당신의 음악, 당신의 궤도',
  search: '검색', sort: '정렬', settings: '설정', back: '뒤로', clear: '지우기',
  closeSearch: '검색 닫기', searchHint: '노래 또는 아티스트 검색...', noSongs: '음악을 찾을 수 없습니다',
  mostPlayedEmpty: '자주 재생한 곡이 아직 없습니다',
  rescan: '다시 스캔', sortNewest: '최신', sortMostPlayed: '자주 재생', sortTitleAz: 'A - Z',
  sortArtist: '아티스트', sortFavorites: '즐겨찾기', sleepLabel: '수면', noSong: '노래 없음',
  previous: '이전', next: '다음', play: '재생', pause: '일시정지', equalizer: '이퀄라이저',
  lyrics: '가사', modeSequential: '순서', modeShuffle: '셔플', modeRepeatOne: '한 곡 반복', modePrefix: '모드',
  editInfoTitle: '노래 정보 편집', songTitleLabel: '노래 제목', artistLabel: '아티스트 / 가수',
  cancel: '취소', save: '저장', changePhoto: '사진 변경', editOrPaste: '가사를 편집하거나 붙여넣기:',
  noLyricsHint: '가사가 없습니다. Google에서 검색한 뒤 아래에 붙여넣으세요.', pasteHere: '여기에 가사 붙여넣기...',
  pastePlaceholder: '브라우저에서 가사를 복사한 뒤 여기에 붙여넣기', searchLyrics: '가사 검색',
  saveLyrics: '가사 저장', searchLyricsGoogle: 'Google에서 가사 검색', editLyrics: '가사 편집',
  settingsTitle: '설정', sleepTimer: '수면 타이머', sleepOff: '꺼짐', minutesUnit: '분',
  themeTitle: '테마', themeLight: '라이트', themeDark: '다크', themeSystem: '시스템',
  themeOrbit1: 'Music Orbit 테마 1', themeOrbit2: 'Music Orbit 테마 2', themeFeminine1: '페미닌 1',
  themeFeminine2: '페미닌 2', themeGentle1: '젠틀 1', themeGentle2: '젠틀 2',
  aboutApp: '앱 정보', pickTheme: '테마 선택', sleepTitle: '수면 시간',
  sleepDesc: '선택한 시간 후 음악이 자동으로 중지됩니다.', sleepCustom: '사용자 지정',
  aboutTitle: '앱 정보', versionLabel: '버전 1.0.6', enableEqualizer: '이퀄라이저 활성화',
  preset: '프리셋', bandFrequencies: '주파수 대역', eqUnavailable: '이퀄라이저를 사용할 수 없습니다. 먼저 노래를 재생하세요.',
  bandWord: '대역', permissionTitle: '음악 접근 권한',
  permissionBody: 'Music Orbit은(는) 음악 표시·재생과 알림 제어 표시를 위해 기기의 오디오 파일 읽기 권한이 필요합니다.',
  languageOption: '언어', languageTitle: '언어', langIndonesian: 'Bahasa Indonesia', langEnglish: 'English',
  langChinese: '简体中文', langJapanese: '日本語', langKorean: '한국어', favorite: '즐겨찾기',
  deleteAction: '삭제', deletedSongs: '삭제된 노래', noDeletedSongs: '삭제된 노래가 없습니다',
  deleteConfirmTitle: '노래 삭제', deleteConfirmBody: '이 노래를 삭제하시겠습니까?',
  yes: '예', no: '아니요', selectedSuffix: '선택됨', restore: '복원', permanentDelete: '영구 삭제',
  permanentDeleteTitle: '영구 삭제', permanentDeleteBody: '오디오 파일이 기기에서 영구적으로 삭제됩니다. 계속하시겠습니까?',
  deletedToast: '노래가 삭제된 노래로 이동했습니다', restoredToast: '노래가 복원되었습니다', deleteFailedToast: '파일 삭제 실패',
);

/// Supported language codes (fixed order for the selector; Indonesian is the default).
const List<String> supportedLanguages = ['id', 'en', 'zh', 'ja', 'ko'];

AppStrings stringsFor(String lang) {
  switch (lang) {
    case 'en':
      return englishStrings;
    case 'zh':
      return chineseStrings;
    case 'ja':
      return japaneseStrings;
    case 'ko':
      return koreanStrings;
    case 'id':
    default:
      return indonesianStrings;
  }
}
