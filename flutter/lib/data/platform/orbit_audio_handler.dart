import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';

import '../../domain/model/play_mode.dart';
import '../../domain/model/queue_item.dart';
import 'now_playing_widget_bridge.dart';

/// Platform audio engine — a Flutter port of `AudioPlayer.android.kt` (Media3 ExoPlayer).
///
/// Wraps a single [just_audio.AudioPlayer] and is exposed as an [AudioHandler] so
/// `audio_service` renders the system media notification / lock-screen controls
/// (Previous, Play/Pause, Next, and a Stop "X" shown only while paused — mirroring the
/// KMP `buildCommandLayout`). Background playback survives minimize / swipe-from-recents.
class OrbitAudioHandler extends BaseAudioHandler with QueueHandler {
  OrbitAudioHandler() : _player = AudioPlayer();

  final AudioPlayer _player;

  /// The live queue (order == the player's playlist order).
  final List<QueueItem> _queue = <QueueItem>[];

  /// songId -> QueueItem, so the active track is resolved by its stable TAG (set on every
  /// AudioSource), never by a list index. This makes the footer / notification immune to the
  /// transient index changes that occur while reordering the queue on a sort.
  final Map<int, QueueItem> _byId = <int, QueueItem>{};

  void _setQueueItems(List<QueueItem> items) {
    _queue
      ..clear()
      ..addAll(items);
    _byId
      ..clear()
      ..addEntries(items.map((e) => MapEntry(e.songId, e)));
  }

  ConcatenatingAudioSource _buildSource(List<QueueItem> items) => ConcatenatingAudioSource(
        useLazyPreparation: true,
        children: items
            .map((i) => AudioSource.uri(Uri.parse(i.filePath), tag: i.songId))
            .toList(),
      );

  bool _playIntent = false; // mirrors ExoPlayer playWhenReady

  // ── Streams consumed by the UI ─────────────────────────────────────────────
  Stream<int> get positionStream => _player.positionStream.map((d) => d.inMilliseconds);
  Stream<int> get durationStream =>
      _player.durationStream.map((d) => d?.inMilliseconds ?? 0);

  /// Emits whenever the current media item index changes (Next/Prev/auto-advance/remote).
  Stream<int> get currentIndexStream => _player.currentIndexStream.where((i) => i != null).map((i) => i!);

  /// Emits the user's play intent (stable across buffering) for button visuals.
  final StreamController<bool> _playIntentController = StreamController<bool>.broadcast();
  Stream<bool> get playIntentStream => _playIntentController.stream;

  int get audioSessionId => _player.androidAudioSessionId ?? 0;

  // ── Notification media item ────────────────────────────────────────────────
  MediaItem _toMediaItem(QueueItem item) => MediaItem(
        id: item.songId.toString(),
        title: item.title,
        artist: item.artist,
        album: item.album,
        artUri: item.artworkUri != null ? Uri.tryParse(item.artworkUri!) : null,
        // Android 11+ only shows the draggable notification seek bar when the session
        // advertises ACTION_SEEK_TO (see systemActions) AND the MediaItem has a real duration.
        duration: _player.duration,
      );

  void _publishCurrentMediaItem() {
    // Resolve by the actual playing tag (songId), not by index -> immune to reorder churn.
    final id = getCurrentMediaId();
    final item = id != null ? _byId[id] : null;
    if (item != null) {
      mediaItem.add(_toMediaItem(item));
      // Drive the home-screen widget directly from the handler so its title/artist/artwork
      // always match the audio actually playing — including transport that originates from
      // the widget itself or while the app UI is backgrounded (the PlayerController poll may
      // not be running then).
      NowPlayingWidgetBridge.instance.update(
        title: item.title,
        artist: item.artist,
        isPlaying: _playIntent,
        hasSong: true,
        trackId: item.songId,
        albumArtUri: item.artworkUri,
      );
    }
  }

  void _updatePlaybackState() {
    final buffered = _player.bufferedPosition ?? Duration.zero;
    playbackState.add(PlaybackState(
      // Report play INTENT so the button never flickers during brief buffering.
      playing: _playIntent,
      systemActions: const {MediaAction.seek, MediaAction.seekForward, MediaAction.seekBackward},
      androidCompactActionIndices: const [0, 1, 2],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      updatePosition: _player.position,
      bufferedPosition: buffered,
      speed: _player.speed,
      repeatMode: _repeatModeForUi(),
      // Transport always present; Stop "X" only while paused (matches buildCommandLayout).
      controls: [
        MediaControl.skipToPrevious,
        if (_playIntent) MediaControl.pause else MediaControl.play,
        MediaControl.skipToNext,
        if (!_playIntent) MediaControl.stop,
      ],
    ));
  }

  AudioServiceRepeatMode _repeatModeForUi() {
    final loop = _player.loopMode;
    return switch (loop) {
      LoopMode.one => AudioServiceRepeatMode.one,
      LoopMode.all => AudioServiceRepeatMode.all,
      _ => AudioServiceRepeatMode.none,
    };
  }

  // ── Platform AudioPlayer API (port of AudioPlayer.kt) ──────────────────────

  void _setPlayModeOnPlayer(PlayMode mode) {
    switch (mode) {
      case PlayMode.repeatOne:
        _player.setLoopMode(LoopMode.one);
        _player.setShuffleModeEnabled(false);
      case PlayMode.sequential:
        _player.setLoopMode(LoopMode.off);
        _player.setShuffleModeEnabled(false);
      case PlayMode.shuffle:
        _player.setLoopMode(LoopMode.all);
        _player.setShuffleModeEnabled(true);
    }
  }

  Future<void> setQueue(List<QueueItem> items, int startIndex) async {
    _setQueueItems(items);
    // Publish the tapped track in the SAME cycle as the queue update, BEFORE the async
    // setAudioSource: on a cold start just_audio transiently reports index 0 while loading,
    // and the notification / widget must already show the correct song at that moment.
    final first = items[startIndex.clamp(0, items.length - 1)];
    mediaItem.add(_toMediaItem(first));
    NowPlayingWidgetBridge.instance.update(
      title: first.title,
      artist: first.artist,
      isPlaying: true,
      hasSong: true,
      trackId: first.songId,
      albumArtUri: first.artworkUri,
    );
    await _player.setAudioSource(
      _buildSource(items),
      initialIndex: startIndex.clamp(0, items.length - 1),
      initialPosition: Duration.zero,
    );
    _setPlayIntent(true);
    await _player.play();
    _publishCurrentMediaItem();
    _updatePlaybackState();
  }

  /// Re-arm a queue and optionally autoplay (used to recover after process reclaim).
  Future<void> prepareQueue(List<QueueItem> items, int startIndex, bool autoplay,
      {int initialPositionMs = 0}) async {
    if (items.isEmpty) return;
    _setQueueItems(items);
    await _player.setAudioSource(
      _buildSource(items),
      initialIndex: startIndex.clamp(0, items.length - 1),
      initialPosition: Duration(milliseconds: initialPositionMs < 0 ? 0 : initialPositionMs),
    );
    _setPlayIntent(autoplay);
    if (autoplay) {
      await _player.play();
    } else {
      await _player.pause();
    }
    _publishCurrentMediaItem();
    _updatePlaybackState();
  }

  /// Re-order the live queue in place (same window, new order) without re-preparing, so
  /// ongoing audio stays smooth when the sort order changes. Mirrors `reorderQueue`.
  Future<void> reorderQueue(List<QueueItem> items, int newIndex) async {
    if (items.isEmpty) return;
    final source = _player.audioSource;
    if (source is! ConcatenatingAudioSource) return;

    final currentIds = _queue.map((e) => e.songId).toList();
    final targetIds = items.map((e) => e.songId).toList();
    if (currentIds.join(',') == targetIds.join(',')) return;

    final sameSet = currentIds.length == targetIds.length &&
        currentIds.toSet().length == targetIds.toSet().length &&
        currentIds.toSet().containsAll(targetIds);

    // Same tracks, only order changed (the normal sort case): move in place.
    if (sameSet) {
      final working = List<int>.from(currentIds);
      for (var i = 0; i < targetIds.length; i++) {
        final want = targetIds[i];
        final pos = working.indexOf(want);
        if (pos >= 0 && pos != i) {
          await source.move(pos, i);
          final moved = working.removeAt(pos);
          working.insert(i, moved);
        }
      }
      _setQueueItems(items);
      _publishCurrentMediaItem();
      return;
    }

    // Different set: only rebuild when nothing is actively playing (avoid a stutter).
    if (_playIntent && _player.playing) return;
    _setQueueItems(items);
    await _player.setAudioSource(
      _buildSource(items),
      initialIndex: newIndex.clamp(0, items.length - 1),
      initialPosition: _player.position,
    );
    _publishCurrentMediaItem();
  }

  Future<void> playSong(QueueItem item) async {
    _setQueueItems([item]);
    await _player.setAudioSource(AudioSource.uri(Uri.parse(item.filePath), tag: item.songId));
    _setPlayIntent(true);
    await _player.play();
    mediaItem.add(_toMediaItem(item));
    _updatePlaybackState();
  }

  bool hasMediaLoaded() => _player.audioSource != null;
  int getCurrentQueueIndex() => _player.currentIndex ?? 0;
  List<int> getQueueIds() => _queue.map((e) => e.songId).toList();
  int? getCurrentMediaId() {
    // Primary: the actual playing source's TAG (== songId), read from just_audio's own live
    // sequence (which stays consistent with currentIndex across move()/reorder/shuffle).
    // This is why the footer / notification / widget no longer drift when a sort reorders the
    // queue — the id is tied to the media object, not to a positional index in our list.
    final seq = _player.sequence;
    final idx = _player.currentIndex;
    if (seq != null && idx != null && idx >= 0 && idx < seq.length) {
      final tag = seq[idx].tag;
      if (tag is int) return tag;
    }
    // Fallback (sequence not ready yet): positional lookup into our own queue.
    final i = idx ?? 0;
    return (i >= 0 && i < _queue.length) ? _queue[i].songId : null;
  }

  int getCurrentPosition() => _player.position.inMilliseconds;
  int getDuration() => _player.duration?.inMilliseconds ?? 0;
  bool isPlaying() => _player.playing;
  bool isPlayIntent() => _playIntent;

  void setPlayMode(PlayMode mode) => _setPlayModeOnPlayer(mode);

  Future<void> seekToMs(int positionMs) => _player.seek(Duration(milliseconds: positionMs));

  void _setPlayIntent(bool value) {
    _playIntent = value;
    if (!_playIntentController.isClosed) _playIntentController.add(value);
    // Keep the widget play/pause icon in sync with the real play intent (not transient buffering).
    NowPlayingWidgetBridge.instance.setPlaying(value);
    _updatePlaybackState();
  }

  // ── AudioHandler transport (also receives notification / headset / widget) ──
  @override
  Future<void> play() async {
    _setPlayIntent(true);
    await _player.play();
  }

  @override
  Future<void> pause() async {
    _setPlayIntent(false);
    await _player.pause();
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    _setPlayIntent(false);
    // Clearing the queue removes the ongoing notification (matches the "X" behaviour).
    _queue.clear();
    mediaItem.add(null);
    playbackState.add(playbackState.value.copyWith(
      controls: [MediaControl.play],
      processingState: AudioProcessingState.idle,
      playing: false,
    ));
  }

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> skipToNext() async {
    await _player.seekToNext();
    if (_player.currentIndex != null) {
      _setPlayIntent(true);
      await _player.play();
    }
    _publishCurrentMediaItem();
  }

  @override
  Future<void> skipToPrevious() async {
    await _player.seekToPrevious();
    if (_player.currentIndex != null) {
      _setPlayIntent(true);
      await _player.play();
    }
    _publishCurrentMediaItem();
  }

  /// Public transport used by the UI (mirrors skipNext/skipPrevious on AudioPlayer).
  Future<void> skipNext() => skipToNext();
  Future<void> skipPrevious() => skipToPrevious();

  void _wirePlayerListeners() {
    // Keep play-intent + notification in sync with the player's own transitions.
    _player.playingStream.listen((playing) {
      if (playing != _playIntent) _setPlayIntent(playing);
    });
    _player.currentIndexStream.listen((i) {
      if (i != null) {
        _publishCurrentMediaItem();
        _updatePlaybackState();
      }
    });
    // Re-publish the mediaItem once the duration is known so the Android 11+ notification
    // seek bar (draggable) appears.
    _player.durationStream.listen((d) {
      if (d != null && d > Duration.zero) {
        _publishCurrentMediaItem();
        _updatePlaybackState();
      }
    });
    _player.playerStateStream.listen((_) => _updatePlaybackState());
  }

  Future<void> init() async {
    _wirePlayerListeners();
    _updatePlaybackState();
  }

  Future<void> release() async {
    await _playIntentController.close();
    await _player.dispose();
  }
}
