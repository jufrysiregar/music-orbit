import 'package:home_widget/home_widget.dart';

/// Port of `NowPlayingStore.kt`, bridged through `home_widget`.
///
/// The Flutter player publishes the current track + play state into the shared prefs
/// that the native Android Glance widget reads, then triggers a widget redraw. This is
/// how the home-screen widget (artwork, title/artist, transport) stays in sync with
/// playback even when the app UI is not in the foreground.
class NowPlayingWidgetBridge {
  NowPlayingWidgetBridge._();
  static final NowPlayingWidgetBridge instance = NowPlayingWidgetBridge._();

  // Fully-qualified provider class. home_widget's `androidName` is resolved as
  // "<packageName>.<androidName>", but the provider lives in the `.widget` subpackage, so we
  // must pass `qualifiedAndroidName` (used as-is) — otherwise Class.forName fails and the
  // widget never redraws (the "widget UI is dead" bug).
  static const String _qualifiedWidgetName =
      'com.musicorbit.musicorbit.widget.MusicWidgetReceiver';

  bool _hasSong = false;
  String _title = '';
  String _artist = '';
  bool _isPlaying = false;
  String? _artUri;

  Future<void> init() async {
    await HomeWidget.setAppGroupId('com.musicorbit.musicorbit');
  }

  /// Push the active theme's colors to the widget so its background + text + button icons
  /// follow the selected theme and stay readable. RemoteViews cannot render a runtime
  /// gradient drawable, so the widget uses the theme's solid background + accent colors
  /// (a deliberate, documented simplification of the "gradient" requirement).
  Future<void> pushThemeColors({
    required int background,
    required int titleColor,
    required int artistColor,
    required int iconColor,
    required int buttonBackground,
  }) async {
    await HomeWidget.saveWidgetData<int>('mo_bg', background);
    await HomeWidget.saveWidgetData<int>('mo_text', titleColor);
    await HomeWidget.saveWidgetData<int>('mo_text2', artistColor);
    await HomeWidget.saveWidgetData<int>('mo_icon', iconColor);
    await HomeWidget.saveWidgetData<int>('mo_btn_bg', buttonBackground);
    await HomeWidget.updateWidget(qualifiedAndroidName: _qualifiedWidgetName);
  }

  /// Publish a snapshot; only writes + refreshes when a visible field actually changed.
  Future<void> update({
    required String title,
    required String artist,
    required bool isPlaying,
    required bool hasSong,
    int? trackId,
    String? albumArtUri,
  }) async {
    if (_title == title &&
        _artist == artist &&
        _isPlaying == isPlaying &&
        _hasSong == hasSong &&
        _artUri == albumArtUri) {
      return;
    }
    _title = title;
    _artist = artist;
    _isPlaying = isPlaying;
    _hasSong = hasSong;
    _artUri = albumArtUri;
    await HomeWidget.saveWidgetData<String>('mo_title', title);
    await HomeWidget.saveWidgetData<String>('mo_artist', artist);
    await HomeWidget.saveWidgetData<bool>('mo_playing', isPlaying);
    await HomeWidget.saveWidgetData<bool>('mo_has_song', hasSong);
    await HomeWidget.saveWidgetData<int>('mo_track_id', trackId ?? -1);
    await HomeWidget.saveWidgetData<String>('mo_art_uri', albumArtUri ?? '');
    await HomeWidget.updateWidget(qualifiedAndroidName: _qualifiedWidgetName);
  }

  /// Update only the play state, keeping the current title / artist (instant icon flip).
  Future<void> setPlaying(bool isPlaying) async {
    if (_isPlaying == isPlaying) return;
    _isPlaying = isPlaying;
    await HomeWidget.saveWidgetData<bool>('mo_playing', isPlaying);
    await HomeWidget.updateWidget(qualifiedAndroidName: _qualifiedWidgetName);
  }
}
