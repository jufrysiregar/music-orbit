import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/util/equalizer_codec.dart';
import '../../data/platform/equalizer_engine.dart';
import '../../data/platform/now_playing_widget_bridge.dart';
import '../../data/platform/orbit_audio_handler.dart';
import '../../domain/model/playback_state.dart';
import '../../domain/model/queue_item.dart';
import '../../domain/model/song.dart';
import '../../domain/repository/preferences_repository.dart';
import '../../domain/repository/song_repository.dart';
import '../../presentation/providers.dart';

/// Port of `PlayerViewModel.kt` — the single source of truth for playback UI state.
class PlayerController extends StateNotifier<PlaybackState> {
  PlayerController(this._ref)
      : _handler = _ref.read(audioHandlerProvider),
        _songs = _ref.read(songRepositoryProvider),
        _prefs = _ref.read(preferencesRepositoryProvider),
        _eq = _ref.read(equalizerEngineProvider),
        _bridge = _ref.read(nowPlayingBridgeProvider),
        super(const PlaybackState()) {
    _restoreLastState();
    _bindPlaybackListener();
    _rebuildQueueFromPlayer();
    _startPositionPolling();
    _observeSleepTimer();
    _restoreEqualizer();
  }

  final Ref _ref;
  final OrbitAudioHandler _handler;
  final SongRepository _songs;
  final PreferencesRepository _prefs;
  final EqualizerEngine _eq;
  final NowPlayingWidgetBridge _bridge;

  List<Song> _queue = <Song>[];

  /// Fast id -> Song lookup so the active track is resolved by its MEDIA ID (what the player
  /// is actually playing), never by a list index. This keeps the footer / Main Player stable
  /// while the Home list is re-sorted (index churn would otherwise show the wrong song).
  Map<int, Song> _songById = <int, Song>{};
  int? _lastRecordedId;
  DateTime? _lastRecordedAt;

  /// The track a programmatic switch (first tap / cold-start restore) is heading to. While it
  /// is set, `currentIndexStream` events for any OTHER id are swallowed: just_audio transiently
  /// emits `currentIndex == 0` while `setAudioSource(initialIndex: N)` loads on a cold start,
  /// which used to clobber the optimistically-set currentSong with song #0 / the restored song.
  int? _expectedSongId;

  /// The single source of truth for "which song is shown in the footer / Main Player".
  /// It is ONLY changed by explicit user actions (tap a song, Next/Prev) or a genuine
  /// auto-advance (track completed). It is NEVER derived from list index, scroll, or sort.
  int? _currentSongId;

  /// While a queue reorder (from a sort change) is running, just_audio's currentIndexStream
  /// fires transiently as items move. Suppress currentSong updates during that window so the
  /// footer never flickers through wrong songs; the active track is restored from
  /// [_currentSongId] afterwards.
  bool _suppressIndexUpdate = false;

  void _setQueue(List<Song> songs) {
    _queue = songs;
    _songById = {for (final s in songs) s.id: s};
  }

  /// Resolve the active song strictly by [_currentSongId] (falls back to the handler's media
  /// id once, then to the persisted last track). A reorder / scroll cannot change this.
  Song? _resolveCurrentSong() {
    final byId = _currentSongId == null ? null : _songById[_currentSongId];
    if (byId != null) return byId;
    final id = _handler.getCurrentMediaId();
    if (id != null) {
      final s = _songById[id];
      if (s != null) return s;
    }
    return state.currentSong;
  }

  Timer? _positionTimer;
  Timer? _persistTimer;
  Timer? _sleepTimer;
  StreamSubscription<bool>? _playIntentSub;
  StreamSubscription<int>? _indexSub;

  /// Exposed so the Equalizer screen can bind to the live session.
  int get audioSessionId => _handler.audioSessionId;

  // ── record a track as played exactly once ──────────────────────────────────
  void _recordPlayback(Song song) {
    // A single play action fires _recordPlayback from more than one path (e.g. playFromQueue
    // AND the currentIndexStream). Debounce SAME-song repeats that arrive within 2 s so one
    // listen counts once — but a deliberate replay of the same track after that window
    // (same day or days later) is still counted, so playCount keeps accumulating permanently.
    final now = DateTime.now();
    if (_lastRecordedId == song.id &&
        _lastRecordedAt != null &&
        now.difference(_lastRecordedAt!) < const Duration(seconds: 2)) {
      return;
    }
    _lastRecordedId = song.id;
    _lastRecordedAt = now;
    _songs.incrementPlayCount(song.id);
    _prefs.saveLastPlayedSongId(song.id);
    // A brand-new track always starts from 00:00; the resume position is re-saved as it plays.
    _prefs.saveLastPlayedPositionMs(0);
  }

  /// Persist the exact resume point (song id + current position) right now.
  /// Called on pause, manual seek, periodically while playing, and on background/detach.
  void persistNow() {
    final song = state.currentSong;
    if (song == null) return;
    _prefs.saveLastPlayedSongId(song.id);
    _prefs.saveLastPlayedPositionMs(state.currentPosition);
  }

  Future<void> _restoreEqualizer() async {
    final sessionId = audioSessionId;
    if (sessionId == 0) return;
    await _eq.initialize(sessionId);
    final enabled = await _prefs.getEqualizerEnabled().first;
    final preset = await _prefs.getEqualizerPreset().first;
    final bands = EqualizerCodec.fromJson(await _prefs.getEqualizerBands().first);
    if (bands.isNotEmpty) {
      for (var i = 0; i < bands.length; i++) {
        await _eq.setBandLevel(i, bands[i]);
      }
    } else {
      await _eq.applyPreset(preset);
    }
    await _eq.setEnabled(enabled);
  }

  // ── restore persisted last track + play mode ───────────────────────────────
  Future<void> _restoreLastState() async {
    final lastId = await _prefs.getLastPlayedSongId();
    if (lastId != null) {
      final song = await _songs.getSongById(lastId);
      if (song != null) {
        final savedPos = await _prefs.getLastPlayedPositionMs();
        _currentSongId = song.id;
        state = state.copyWith(currentSong: song, currentPosition: savedPos);
      }
    }
    final savedMode = await _prefs.getPlayMode().first;
    _handler.setPlayMode(savedMode);
    state = state.copyWith(playMode: savedMode);
  }

  /// Called on app resume — re-points listeners + re-syncs queue/state.
  void syncFromPlayer() {
    _bindPlaybackListener();
    _rebuildQueueFromPlayer();
    _startPositionPolling();
  }

  Future<void> _rebuildQueueFromPlayer() async {
    if (_queue.isEmpty) {
      final ids = _handler.getQueueIds();
      if (ids.isNotEmpty) {
        final loaded = await Future.wait(ids.map((id) => _songs.getSongById(id)));
        _setQueue(loaded.whereType<Song>().toList());
      } else if (await _prefs.getLastPlayedSongId() != null) {
        await _restoreQueueIntoPlayer(autoplay: false);
        return;
      }
    }
    // Adopt the player's actual current media id once (real source of truth on (re)entry),
    // then let _resolveCurrentSong() keep it stable across sort / scroll.
    final handlerId = _handler.getCurrentMediaId();
    if (handlerId != null && _songById.containsKey(handlerId)) {
      _currentSongId = handlerId;
    }
    state = state.copyWith(
      currentSong: _resolveCurrentSong(),
      isPlaying: _handler.isPlayIntent(),
      currentPosition: _handler.getCurrentPosition(),
      duration: _handler.getDuration(),
    );
    _publishNowPlaying();
  }

  Future<bool> _restoreQueueIntoPlayer({required bool autoplay}) async {
    final lastId = await _prefs.getLastPlayedSongId();
    if (lastId == null) return false;
    final all = await _songs.getAllSongs().first;
    if (all.isEmpty) return false;
    final startIndex = all.indexWhere((s) => s.id == lastId);
    if (startIndex < 0) return false;
    final savedPos = await _prefs.getLastPlayedPositionMs();

    _setQueue(all);
    _currentSongId = all[startIndex].id;
    // Same cold-start guard as playFromQueue: prepareQueue's setAudioSource(initialIndex: N)
    // transiently emits index 0 while loading — never let that clobber the restored track.
    _expectedSongId = all[startIndex].id;
    // Load paused at the saved position (no autoplay) unless explicitly asked to play.
    await _handler.prepareQueue(
      all.map(songToQueueItem).toList(),
      startIndex,
      autoplay,
      initialPositionMs: savedPos,
    );
    state = state.copyWith(
      currentSong: all[startIndex],
      isPlaying: autoplay,
      currentPosition: savedPos,
      duration: _handler.getDuration(),
    );
    _publishNowPlaying();
    Timer(const Duration(milliseconds: 1200), () {
      if (_expectedSongId == all[startIndex].id) _expectedSongId = null;
    });
    if (autoplay) _recordPlayback(all[startIndex]);
    return true;
  }

  void _bindPlaybackListener() {
    _playIntentSub?.cancel();
    _indexSub?.cancel();
    _playIntentSub = _handler.playIntentStream.listen((isPlaying) {
      state = state.copyWith(isPlaying: isPlaying);
      _bridge.setPlaying(isPlaying);
      // Persist the resume point the moment the user pauses.
      if (!isPlaying) persistNow();
    });
    // Only react to a GENUINE track advance (media id actually changed). A reorder / sort
    // moves items and can fire currentIndexStream with the SAME playing id -> must be ignored
    // so the footer never changes on scroll/sort.
    _indexSub = _handler.currentIndexStream.listen((index) {
      // Ignore transient index changes caused by a sort reorder; only react to real advances.
      if (_suppressIndexUpdate) return;
      final id = _handler.getCurrentMediaId();
      if (id == null || id == _currentSongId) return;
      // Cold-start guard: swallow the transient index-0 emission that just_audio fires while
      // setAudioSource(initialIndex: N) is still loading. Only the expected track may pass.
      final expected = _expectedSongId;
      if (expected != null) {
        if (id != expected) return;
        _expectedSongId = null; // reached the target track
      }
      final song = _songById[id];
      if (song != null) {
        _currentSongId = id;
        state = state.copyWith(currentSong: song);
        _publishNowPlaying();
        _recordPlayback(song);
      }
    });
  }

  void _startPositionPolling() {
    _positionTimer?.cancel();
    _positionTimer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      // Poll ONLY position / duration / play state. currentSong is deliberately NOT recomputed
      // here, so a scroll or sort can never change the footer while paused.
      state = state.copyWith(
        isPlaying: _handler.isPlayIntent(),
        currentPosition: _handler.getCurrentPosition(),
        duration: _handler.getDuration(),
      );
      _publishNowPlaying();
    });
    _startPersistTimer();
  }

  /// Save the resume point every 4s while playing, so a force-close / sudden reboot loses
  /// at most ~4 seconds of position.
  void _startPersistTimer() {
    _persistTimer?.cancel();
    _persistTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (_handler.isPlayIntent()) persistNow();
    });
  }

  void _publishNowPlaying() {
    final song = state.currentSong;
    _bridge.update(
      title: song?.title ?? '',
      artist: song?.artist ?? '',
      isPlaying: state.isPlaying,
      hasSong: song != null,
      trackId: song?.id,
      albumArtUri: song?.albumArtUri,
    );
  }

  // ── transport ──────────────────────────────────────────────────────────────
  Future<void> playFromQueue(List<Song> songs, int startIndex) async {
    _setQueue(songs);
    final target = songs[startIndex];
    _currentSongId = target.id;
    // Lock the expected track BEFORE touching the player so the index listener can ignore
    // just_audio's transient index-0 emission during the first setAudioSource (cold start).
    _expectedSongId = target.id;
    // Optimistic: update the UI synchronously on this same frame — before any await / audio
    // load — so the tapped song's title / artist / art appear instantly.
    state = state.copyWith(currentSong: target, isPlaying: true, currentPosition: 0);
    _publishNowPlaying();
    await _handler.setQueue(songs.map(songToQueueItem).toList(), startIndex);
    _handler.setPlayMode(state.playMode);
    _recordPlayback(target);
    // Re-assert the tapped track once the load settles (belt-and-braces against any race),
    // then release the guard on a short timer so a late transient 0 can never clobber it.
    if (state.currentSong?.id != target.id) {
      _currentSongId = target.id;
      state = state.copyWith(currentSong: target, currentPosition: 0);
      _publishNowPlaying();
    }
    Timer(const Duration(milliseconds: 1200), () {
      if (_expectedSongId == target.id) _expectedSongId = null;
    });
  }

  Future<void> resyncQueue(List<Song> songs) async {
    // Reorder the live queue to match the new sort WITHOUT touching the active track.
    final currentId = _currentSongId ?? state.currentSong?.id;
    if (currentId == null) return;
    final newIndex = songs.indexWhere((s) => s.id == currentId);
    if (newIndex < 0) return;
    _suppressIndexUpdate = true;
    try {
      await _handler.reorderQueue(songs.map(songToQueueItem).toList(), newIndex);
      _setQueue(songs);
    } finally {
      _suppressIndexUpdate = false;
    }
    // Ensure the footer still shows the same (by id) track after the reorder settles.
    final song = _songById[currentId];
    if (song != null && state.currentSong?.id != currentId) {
      state = state.copyWith(currentSong: song);
    }
  }

  Future<void> togglePlayPause() async {
    if (!_handler.hasMediaLoaded()) {
      state = state.copyWith(isPlaying: true);
      await _restoreQueueIntoPlayer(autoplay: true);
      return;
    }
    // Optimistic: flip the button on this frame, then drive the player.
    final next = !_handler.isPlayIntent();
    state = state.copyWith(isPlaying: next);
    if (next) {
      await _handler.play();
    } else {
      await _handler.pause();
    }
  }

  Future<void> stop() async {
    await _handler.stop();
    state = state.copyWith(isPlaying: false, currentPosition: 0);
  }

  Future<void> seekTo(int positionMs) async {
    await _handler.seekToMs(positionMs);
    state = state.copyWith(currentPosition: positionMs);
    // A manual scrub is an explicit resume point.
    persistNow();
  }

  void toggleFavorite(int songId) => _prefs.toggleFavorite(songId);

  Future<void> skipNext() async {
    await _handler.skipNext();
    final id = _handler.getCurrentMediaId();
    final song = (id != null ? _songById[id] : null) ?? _resolveCurrentSong();
    if (song != null) {
      _currentSongId = song.id;
      state = state.copyWith(currentSong: song);
      _recordPlayback(song);
    }
  }

  Future<void> skipPrevious() async {
    await _handler.skipPrevious();
    final id = _handler.getCurrentMediaId();
    final song = (id != null ? _songById[id] : null) ?? _resolveCurrentSong();
    if (song != null) {
      _currentSongId = song.id;
      state = state.copyWith(currentSong: song);
      _recordPlayback(song);
    }
  }

  Future<void> cyclePlayMode() async {
    final next = state.playMode.next;
    _handler.setPlayMode(next);
    state = state.copyWith(playMode: next);
    await _prefs.savePlayMode(next);
  }

  Future<void> updateSongMetadata(Song song) async {
    await _songs.upsertSong(song);
    _setQueue(_queue.map((s) => s.id == song.id ? song : s).toList());
    if (state.currentSong?.id == song.id) {
      state = state.copyWith(currentSong: song);
    }
    _publishNowPlaying();
  }

  // ── sleep timer ────────────────────────────────────────────────────────────
  void _observeSleepTimer() {
    _prefs.getSleepTimerMinutes().listen((minutes) {
      _sleepTimer?.cancel();
      _sleepTimer = null;
      _ref.read(sleepRemainingProvider.notifier).state = null;
      if (minutes > 0) _startSleepCountdown(minutes * 60000);
    });
  }

  void _startSleepCountdown(int durationMs) {
    var remaining = durationMs;
    _ref.read(sleepRemainingProvider.notifier).state = remaining;
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      remaining -= 1000;
      _ref.read(sleepRemainingProvider.notifier).state = remaining;
      if (remaining <= 0) {
        timer.cancel();
        _ref.read(sleepRemainingProvider.notifier).state = null;
        _handler.pause();
        state = state.copyWith(isPlaying: false);
        _prefs.saveSleepTimerMinutes(0);
      }
    });
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    _ref.read(sleepRemainingProvider.notifier).state = null;
    _prefs.saveSleepTimerMinutes(0);
  }

  @override
  void dispose() {
    _positionTimer?.cancel();
    _persistTimer?.cancel();
    _sleepTimer?.cancel();
    _playIntentSub?.cancel();
    _indexSub?.cancel();
    super.dispose();
  }
}

/// The remaining sleep-timer milliseconds (null when off). Mirrors
/// `PlayerViewModel.sleepTimerRemaining`.
final sleepRemainingProvider = StateProvider<int?>((_) => null);

final playerControllerProvider =
    StateNotifierProvider<PlayerController, PlaybackState>((ref) => PlayerController(ref));

/// Live favorite ids — keeps the heart icon + "Favorit" sort in sync.
final favoritesProvider = StreamProvider<Set<int>>(
    (ref) => ref.watch(preferencesRepositoryProvider).getFavorites());
