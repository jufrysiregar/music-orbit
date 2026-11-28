import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/model/song.dart';
import '../../domain/model/sort_order.dart';
import '../../domain/repository/preferences_repository.dart';
import '../../domain/usecase/scan_music_usecase.dart';
import '../controllers/player_controller.dart';
import '../providers.dart';

class HomeState {
  const HomeState({
    this.songs = const [],
    this.query = '',
    this.sortOrder = SortOrder.dateAdded,
    this.scanning = false,
  });
  final List<Song> songs;
  final String query;
  final SortOrder sortOrder;
  final bool scanning;

  HomeState copyWith({List<Song>? songs, String? query, SortOrder? sortOrder, bool? scanning}) => HomeState(
        songs: songs ?? this.songs,
        query: query ?? this.query,
        sortOrder: sortOrder ?? this.sortOrder,
        scanning: scanning ?? this.scanning,
      );
}

/// Port of `HomeViewModel.kt`.
class HomeController extends StateNotifier<HomeState> {
  HomeController(this._ref) : super(const HomeState()) {
    _scan = _ref.read(scanMusicUseCaseProvider);
    _prefs = _ref.read(preferencesRepositoryProvider);
    // NOTE: the initial scan is intentionally NOT run here. It is deferred to
    // ensureInitialScan() (called after the first frame) so it never delays the first paint.

    // Restore the persisted sort order.
    _sortSub = _prefs.getSortOrder().listen((order) {
      _sortOrder = order;
      state = state.copyWith(sortOrder: order);
      _recompute();
    });

    // Observe the live library.
    _songsSub = _ref.read(getSortedSongsUseCaseProvider)().listen((list) {
      _rawSongs = list;
      _recompute();
    });

    // Observe favorites so the "Favorit" sort reacts instantly.
    _favSub = _prefs.getFavorites().listen((favs) {
      _favorites = favs;
      _recompute();
    });
  }

  bool _scannedOnce = false;
  bool _isScanning = false;

  /// Runs one scan at a time. Concurrent calls (e.g. the first `resumed` lifecycle event racing
  /// the initial scan) are ignored, so the list doesn't flicker / "bounce" from double scans.
  Future<void> _runScan() async {
    if (_isScanning) return;
    _isScanning = true;
    state = state.copyWith(scanning: true);
    try {
      await _scan();
    } finally {
      _isScanning = false;
      state = state.copyWith(scanning: false);
    }
  }

  /// Runs the initial media scan once, after the first UI frame. Shows a "scanning" state so
  /// the Home list can display a loading indicator instead of looking empty/broken.
  Future<void> ensureInitialScan() async {
    if (_scannedOnce) return;
    _scannedOnce = true;
    await _runScan();
  }

  late final ScanMusicUseCase _scan;
  late final PreferencesRepository _prefs;
  final Ref _ref;

  List<Song> _rawSongs = const [];
  Set<int> _favorites = const {};
  SortOrder _sortOrder = SortOrder.dateAdded;

  StreamSubscription<List<Song>>? _songsSub;
  StreamSubscription<Set<int>>? _favSub;
  StreamSubscription<SortOrder>? _sortSub;

  List<Song> _sortAndFilter(List<Song> all, String query, SortOrder sort, Set<int> favs) {
    final filtered = query.trim().isEmpty
        ? all
        : all
            .where((s) =>
                s.title.toLowerCase().contains(query.toLowerCase()) ||
                s.artist.toLowerCase().contains(query.toLowerCase()))
            .toList();
    final sorted = [...filtered];
    // Dart's List.sort is NOT stable, so songs that tie on the primary key (e.g. many tracks
    // by the same artist) would land in arbitrary order -> looks "random". Every comparator
    // therefore falls back to title, then id, to guarantee a deterministic, repeatable order.
    int cmpTitle(String a, String b) => a.toLowerCase().compareTo(b.toLowerCase());
    int tiebreak(Song a, Song b) {
      final t = cmpTitle(a.title, b.title);
      return t != 0 ? t : a.id.compareTo(b.id);
    }

    switch (sort) {
      case SortOrder.dateAdded:
        sorted.sort((a, b) {
          final c = b.dateAdded.compareTo(a.dateAdded);
          return c != 0 ? c : tiebreak(a, b);
        });
      case SortOrder.playCount:
        // "Sering Diputar" is a FILTER, not just an ordering: only tracks played
        // MORE THAN ONCE (playCount > 1) qualify. On a fresh install nothing shows
        // (empty state in Home) instead of the whole library.
        final frequent = sorted.where((s) => s.playCount > 1).toList();
        // Highest playCount first (descending); ties broken deterministically.
        frequent.sort((a, b) {
          final c = b.playCount.compareTo(a.playCount);
          if (c != 0) return c;
          final d = b.dateAdded.compareTo(a.dateAdded);
          return d != 0 ? d : tiebreak(a, b);
        });
        return frequent;
      case SortOrder.title:
        sorted.sort((a, b) {
          final c = cmpTitle(a.title, b.title);
          return c != 0 ? c : a.id.compareTo(b.id);
        });
      case SortOrder.favorites:
        // "Favorit" filters to loved tracks (also matching the query), shown A-Z deterministically.
        final favsOnly = sorted.where((s) => favs.contains(s.id)).toList();
        favsOnly.sort((a, b) {
          final c = cmpTitle(a.title, b.title);
          return c != 0 ? c : a.id.compareTo(b.id);
        });
        return favsOnly;
      case SortOrder.artist:
        sorted.sort((a, b) {
          final c = cmpTitle(a.artist, b.artist);
          return c != 0 ? c : tiebreak(a, b);
        });
    }
    return sorted;
  }

  void _recompute() {
    state = state.copyWith(
      songs: _sortAndFilter(_rawSongs, state.query, _sortOrder, _favorites),
    );
  }

  void onSearchQueryChange(String query) {
    state = state.copyWith(query: query);
    _recompute();
  }

  void onSortOrderChange(SortOrder order) {
    _sortOrder = order;
    state = state.copyWith(sortOrder: order);
    _prefs.saveSortOrder(order);
    final sorted = _sortAndFilter(_rawSongs, state.query, order, _favorites);
    state = state.copyWith(songs: sorted);
    // Defer only the queue re-sync (matches the original's 220ms delay) so the dropdown
    // collapse stays smooth while the visible list re-sorts instantly.
    Timer(const Duration(milliseconds: 220), () {
      _ref.read(playerControllerProvider.notifier).resyncQueue(sorted);
    });
  }

  /// Silent re-scan on resume — picks up newly added songs, no loading UI.
  void triggerScan() => _runScan();

  @override
  void dispose() {
    _songsSub?.cancel();
    _favSub?.cancel();
    _sortSub?.cancel();
    super.dispose();
  }
}

final homeControllerProvider =
    StateNotifierProvider<HomeController, HomeState>((ref) => HomeController(ref));
