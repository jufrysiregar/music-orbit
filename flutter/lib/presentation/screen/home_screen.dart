import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_choice.dart';
import '../../domain/model/song.dart';
import '../../domain/model/sort_order.dart';
import '../controllers/home_controller.dart';
import '../controllers/player_controller.dart';
import '../controllers/settings_controller.dart';
import '../navigation/app_router.dart';
import '../providers.dart';
import '../widgets/album_art_image.dart';
import '../widgets/lyrics_badge.dart';
import '../widgets/mini_player.dart';
import '../widgets/orbit_background.dart';
import '../widgets/pressable.dart';

/// Port of `HomeScreen.kt`.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with WidgetsBindingObserver {
  bool _searchActive = false;
  bool _selectMode = false;
  final Set<int> _selected = <int>{};
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Kick off the initial media scan AFTER the first frame, showing a loading indicator
    // while it runs (avoids an empty-looking list right after the permission prompts).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(homeControllerProvider.notifier).ensureInitialScan();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Re-sync playback + silently re-scan on resume (fixes frozen controls + new songs).
      ref.read(playerControllerProvider.notifier).syncFromPlayer();
      ref.read(homeControllerProvider.notifier).triggerScan();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.inactive) {
      // Save the exact resume point before the app is backgrounded / killed / device sleeps.
      ref.read(playerControllerProvider.notifier).persistNow();
    }
  }

  void _openSearch() {
    setState(() => _searchActive = true);
    // Focus + show keyboard like the Compose LaunchedEffect(searchActive).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocus.requestFocus();
    });
  }

  void _closeSearch() {
    ref.read(homeControllerProvider.notifier).onSearchQueryChange('');
    _searchCtrl.clear();
    _searchFocus.unfocus();
    setState(() => _searchActive = false);
  }

  void _toggleSelect(int id) {
    setState(() {
      if (!_selected.add(id)) _selected.remove(id);
      if (_selected.isEmpty) _selectMode = false;
    });
  }

  void _exitSelectMode() => setState(() {
        _selectMode = false;
        _selected.clear();
      });

  void _deleteSelected() {
    if (_selected.isEmpty) return;
    final strings = ref.read(appStringsProvider);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.deleteConfirmTitle),
        content: Text(strings.deleteConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(strings.no)),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              final ids = _selected.toList();
              // If the currently playing track is among them, stop playback first.
              final playingId = ref.read(playerControllerProvider).currentSong?.id;
              if (playingId != null && ids.contains(playingId)) {
                ref.read(playerControllerProvider.notifier).stop();
              }
              ref.read(songRepositoryProvider).softDeleteSongs(ids);
              _exitSelectMode();
            },
            child: Text(strings.yes),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final strings = ref.watch(appStringsProvider);
    final state = ref.watch(homeControllerProvider);
    final playback = ref.watch(playerControllerProvider);
    final themeChoice = ref.watch(themeChoiceProvider);
    final isSpecialTheme = themeChoice != ThemeChoice.system &&
        themeChoice != ThemeChoice.light &&
        themeChoice != ThemeChoice.dark;
    final controller = ref.read(homeControllerProvider.notifier);
    final player = ref.read(playerControllerProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        toolbarHeight: 64,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [scheme.background, scheme.background.withValues(alpha: 0.82)],
            ),
          ),
        ),
        title: Row(
          children: [
            ClipOval(
              child: Image.asset('assets/app_logo.png', width: 40, height: 40, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox(width: 40, height: 40)),
            ),
            const SizedBox(width: 10),
            _GradientWordmark(text: 'Music Orbit', fontSize: 20),
            // Selection (Trash) mode: trash action + count + cancel.
            if (_selectMode) ...[
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text('${_selected.length} ${strings.selectedSuffix}',
                    style: Theme.of(context).textTheme.titleSmall),
              ),
              _IconToggle(icon: Icons.delete_outline, tooltip: strings.deleteAction, onTap: _deleteSelected),
              _IconToggle(icon: Icons.close, tooltip: strings.cancel, onTap: _exitSelectMode),
            ] else if (!_searchActive) ...[
              // Default state: 3 action icons on the right.
              const Spacer(),
              _IconToggle(icon: Icons.search, tooltip: strings.search, onTap: _openSearch),
              _SortButton(
                label: strings.sort,
                current: state.sortOrder,
                strings: strings,
                onSelected: controller.onSortOrderChange,
              ),
              _IconToggle(icon: Icons.settings, tooltip: strings.settings, onTap: () => Navigator.of(context).pushNamed(Routes.settings)),
            ] else
              // Active state: inline search field.
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: _HeaderSearchField(
                    controller: _searchCtrl,
                    focusNode: _searchFocus,
                    hint: strings.searchHint,
                    onChanged: controller.onSearchQueryChange,
                    onClose: _closeSearch,
                  ),
                ),
              ),
          ],
        ),
      ),
      body: Stack(
        children: [
          const OrbitBackground(),
          Positioned.fill(
            child: SafeArea(
              child: RefreshIndicator(
                color: scheme.primary,
                backgroundColor: scheme.surface,
                onRefresh: () async {
                  // Re-scan the library: picks up newly added songs AND prunes files that
                  // were deleted from the device's File Manager.
                  controller.triggerScan();
                  await Future<void>.delayed(const Duration(milliseconds: 700));
                },
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(top: 4, bottom: 148, left: 12, right: 12),
                  itemCount: state.songs.length,
                  itemBuilder: (context, index) {
                    final song = state.songs[index];
                    return _SongRow(
                      song: song,
                      selectable: _selectMode,
                      selected: _selected.contains(song.id),
                      onTap: () {
                        if (_selectMode) {
                          _toggleSelect(song.id);
                        } else {
                          player.playFromQueue(state.songs, index);
                          Navigator.of(context).pushNamed(Routes.mainPlayer);
                        }
                      },
                      onLongPress: () {
                        if (!_selectMode) {
                          setState(() {
                            _selectMode = true;
                            _selected.add(song.id);
                          });
                        } else {
                          _toggleSelect(song.id);
                        }
                      },
                    );
                  },
                ),
              ),
            ),
          ),
          // Loading indicator while the initial media scan is running and the list is still
          // empty — so the app doesn't look broken after the permission prompts.
          if (state.songs.isEmpty && state.scanning)
            Positioned.fill(
              child: Center(
                child: SizedBox(
                  width: 42,
                  height: 42,
                  child: CircularProgressIndicator(strokeWidth: 3.5, color: scheme.primary),
                ),
              ),
            ),
          // Tidy empty state: "Sering Diputar" filters to playCount > 1, so a fresh install
          // (or nothing replayed yet) must show a localized message, NOT the whole library.
          if (state.songs.isEmpty && !state.scanning)
            Positioned.fill(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      state.sortOrder == SortOrder.playCount
                          ? Icons.local_fire_department_outlined
                          : Icons.library_music_outlined,
                      size: 44,
                      color: scheme.onSurfaceVariant.withValues(alpha: 0.45),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.sortOrder == SortOrder.playCount ? strings.mostPlayedEmpty : strings.noSongs,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          // Floating MiniPlayer overlay with a separator on top.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(anim), child: child),
              ),
              child: playback.currentSong == null
                  ? const SizedBox.shrink()
                  : Column(
                      key: const ValueKey('mini'),
                      children: [
                        Divider(height: 1, color: scheme.outlineVariant.withValues(alpha: 0.4)),
                        ClipRect(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              // Standard themes (Sistem/Terang/Gelap): clean solid surface.
                              // Special themes (Orbit 1/2, Feminim, Gentle): a subtle gradient
                              // built from the theme's own primary + secondary, kept light so
                              // the title/artist text stays readable.
                              color: isSpecialTheme ? null : scheme.surface.withValues(alpha: 0.97),
                              gradient: isSpecialTheme
                                  ? LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        scheme.surface,
                                        scheme.primary.withValues(alpha: 0.16),
                                        scheme.secondary.withValues(alpha: 0.20),
                                      ],
                                    )
                                  : null,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            child: MiniPlayer(
                            song: playback.currentSong!,
                            isPlaying: playback.isPlaying,
                            onTogglePlayPause: player.togglePlayPause,
                            onPrevious: player.skipPrevious,
                            onNext: player.skipNext,
                            onClick: () => Navigator.of(context).pushNamed(Routes.mainPlayer),
                            previousLabel: strings.previous,
                            nextLabel: strings.next,
                            playLabel: strings.play,
                             pauseLabel: strings.pause,
                           ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

String _sortLabel(SortOrder order, AppStrings strings) => switch (order) {
      SortOrder.dateAdded => strings.sortNewest,
      SortOrder.playCount => strings.sortMostPlayed,
      SortOrder.title => strings.sortTitleAz,
      SortOrder.favorites => strings.sortFavorites,
      SortOrder.artist => strings.sortArtist,
    };

class _IconToggle extends StatelessWidget {
  const _IconToggle({required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Pressable(
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(child: Icon(icon, color: Theme.of(context).colorScheme.onSurface)),
        ),
      ),
    );
  }
}

class _SortButton extends StatelessWidget {
  const _SortButton({required this.label, required this.current, required this.strings, required this.onSelected});
  final String label;
  final SortOrder current;
  final AppStrings strings;
  final ValueChanged<SortOrder> onSelected;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: PopupMenuButton<SortOrder>(
        tooltip: label,
        color: Theme.of(context).colorScheme.surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
        itemBuilder: (context) => [
          for (final order in SortOrder.values)
            PopupMenuItem<SortOrder>(
              value: order,
              child: Row(
                children: [
                  Expanded(child: Text(_sortLabel(order, strings))),
                  if (order == current) Icon(Icons.check, size: 18, color: Theme.of(context).colorScheme.primary),
                ],
              ),
            ),
        ],
        onSelected: onSelected,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(child: Icon(Icons.sort, color: Theme.of(context).colorScheme.onSurface)),
        ),
      ),
    );
  }
}

class _HeaderSearchField extends StatelessWidget {
  const _HeaderSearchField({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.onChanged,
    required this.onClose,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: scheme.surfaceVariant.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          Icon(Icons.search, size: 20, color: scheme.onSurface),
          _VDivider(),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              maxLines: 1,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurface),
              cursorColor: scheme.primary,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          ),
          _VDivider(),
          IconButton(onPressed: onClose, iconSize: 18, icon: const Icon(Icons.close), color: scheme.onSurface),
        ],
      ),
    );
  }
}

class _VDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 20,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
    );
  }
}

/// Premium frosted-glass song row (surface gradient + hairline border).
class _SongRow extends StatelessWidget {
  const _SongRow({
    required this.song,
    required this.onTap,
    this.onLongPress,
    this.selectable = false,
    this.selected = false,
  });
  final Song song;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool selectable;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Pressable(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [
                  selected ? scheme.primary.withValues(alpha: 0.22) : scheme.surface.withValues(alpha: 0.70),
                  selected ? scheme.tertiary.withValues(alpha: 0.24) : scheme.surfaceVariant.withValues(alpha: 0.55),
                ],
              ),
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant.withValues(alpha: 0.35),
                width: selected ? 1.6 : 1,
              ),
            ),
            child: Row(
              children: [
                if (selectable) ...[
                  Icon(selected ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: selected ? scheme.primary : scheme.onSurfaceVariant),
                  const SizedBox(width: 8),
                ],
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(width: 50, height: 50, child: AlbumArtImage(key: ValueKey('art-${song.id}'), uri: song.albumArtUri, placeholderSize: 26)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(song.title, style: Theme.of(context).textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (song.hasLyrics) ...[
                            const LyricsBadge(),
                            const SizedBox(width: 6),
                          ],
                          Expanded(
                            child: Text(song.artist, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant), maxLines: 1, overflow: TextOverflow.ellipsis),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GradientWordmark extends StatelessWidget {
  const _GradientWordmark({required this.text, required this.fontSize});
  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ShaderMask(
      shaderCallback: (bounds) => LinearGradient(colors: AppTheme.wordmarkColors(scheme)).createShader(bounds),
      blendMode: BlendMode.srcIn,
      child: Text(text, style: AppTypography.brandWordmark(fontSize: fontSize)),
    );
  }
}
