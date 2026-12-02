import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants.dart';
import '../../core/i18n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/model/play_mode.dart';
import '../../domain/model/song.dart';
import '../controllers/player_controller.dart';
import '../controllers/settings_controller.dart';
import '../navigation/app_router.dart';
import '../widgets/album_art_image.dart';
import '../widgets/heart_burst.dart';
import '../widgets/orbit_background.dart';
import '../widgets/pressable.dart';
import '../widgets/seek_bar_section.dart';

/// Port of `MainPlayerScreen.kt`.
class MainPlayerScreen extends ConsumerStatefulWidget {
  const MainPlayerScreen({super.key});

  @override
  ConsumerState<MainPlayerScreen> createState() => _MainPlayerScreenState();
}

class _MainPlayerScreenState extends ConsumerState<MainPlayerScreen> {
  int _favBurst = 0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final strings = ref.watch(appStringsProvider);
    final state = ref.watch(playerControllerProvider);
    final player = ref.read(playerControllerProvider.notifier);
    final sleepRemaining = ref.watch(sleepRemainingProvider);
    final favorites = ref.watch(favoritesProvider).value ?? const <int>{};

    final currentId = state.currentSong?.id;
    final isFavorite = currentId != null && favorites.contains(currentId);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        // Back stays on the left; the Sleep Timer countdown badge sits at the top-right,
        // horizontally aligned with it (via the AppBar actions slot).
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: strings.back,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        actions: [
          if (sleepRemaining != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: _SleepChip(
                  label: strings.sleepLabel,
                  remainingMs: sleepRemaining,
                  onCancel: player.cancelSleepTimer,
                ),
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          const OrbitBackground(),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // ── Album art (shared element, glowing frame) ──────────────
                  AspectRatio(
                    aspectRatio: 1,
                    child: Hero(
                      tag: albumHeroTag,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [BoxShadow(color: scheme.primary.withValues(alpha: 0.45), blurRadius: 28, spreadRadius: 0)],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: AlbumArtImage(key: ValueKey('art-${state.currentSong?.id}'), uri: state.currentSong?.albumArtUri, placeholderSize: 72),
                      ),
                    ),
                  ),

                  // ── Song info (FIXED height -> zero vertical shift on track change) ──
                  SizedBox(
                    height: 112,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Stack(
                              alignment: Alignment.center,
                              clipBehavior: Clip.none,
                              children: [
                                HeartBurst(trigger: _favBurst),
                                IconButton(
                                  iconSize: 26,
                                  onPressed: () {
                                    final id = currentId;
                                    if (id != null) {
                                      if (!isFavorite) setState(() => _favBurst++);
                                      player.toggleFavorite(id);
                                    }
                                  },
                                  icon: Icon(
                                    isFavorite ? Icons.favorite : Icons.favorite_border,
                                    color: isFavorite ? AppColors.favorite : scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            IconButton(
                              iconSize: 22,
                              onPressed: () => _showEditSheet(context, strings, player, state.currentSong),
                              icon: const Icon(Icons.edit),
                            ),
                          ],
                        ),
                        // Always a single line (ellipsis), so a long title never wraps to a
                        // second line and pushes the seek bar / controls down.
                        Text(
                          state.currentSong?.title ?? strings.noSong,
                          key: ValueKey('title-${state.currentSong?.id}'),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          state.currentSong?.artist ?? '–',
                          key: ValueKey('artist-${state.currentSong?.id}'),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),
                  SeekBarSection(position: state.currentPosition, duration: state.duration, onSeek: player.seekTo),

                  // ── Main playback controls ─────────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _ControlIcon(icon: Icons.skip_previous, size: 32, tooltip: strings.previous, onTap: player.skipPrevious),
                      // Play/Pause: STATIC aurora circle (never removed/scaled) — matches the
                      // current KMP code (the "remove bg when paused" behaviour was intentionally
                      // changed to a static surface to kill the flicker).
                      SizedBox(
                        width: 80,
                        height: 80,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppTheme.accentGradient(scheme),
                            boxShadow: [BoxShadow(color: scheme.primary.withValues(alpha: 0.4), blurRadius: 20)],
                          ),
                          child: Pressable(
                            pressedScale: 0.9,
                            onTap: player.togglePlayPause,
                            child: Center(
                              child: Icon(
                                state.isPlaying ? Icons.pause : Icons.play_arrow,
                                color: Colors.white,
                                size: 42,
                              ),
                            ),
                          ),
                        ),
                      ),
                      _ControlIcon(icon: Icons.skip_next, size: 32, tooltip: strings.next, onTap: player.skipNext),
                    ],
                  ),

                  const SizedBox(height: 12),
                  // ── Secondary controls ─────────────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _ControlIcon(icon: Icons.tune, tooltip: strings.equalizer, onTap: () => Navigator.of(context).pushNamed(Routes.equalizer)),
                      FilledButton.tonalIcon(
                        onPressed: () {
                          final id = state.currentSong?.id;
                          if (id != null) Navigator.of(context).pushNamed(Routes.lyrics(id));
                        },
                        icon: const Icon(Icons.lyrics, size: 18),
                        label: Text(strings.lyrics),
                        style: FilledButton.styleFrom(shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16)))),
                      ),
                      _PlayModeButton(
                        mode: state.playMode,
                        strings: strings,
                        onTap: player.cyclePlayMode,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditSheet(BuildContext context, AppStrings strings, PlayerController player, Song? song) {
    if (song == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (context) => _EditSongSheet(
        song: song,
        strings: strings,
        onSave: (updated) {
          player.updateSongMetadata(updated);
          Navigator.of(context).pop();
        },
      ),
    );
  }
}

class _SleepChip extends StatelessWidget {
  const _SleepChip({required this.label, required this.remainingMs, required this.onCancel});
  final String label;
  final int remainingMs;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final mins = remainingMs ~/ 60000;
    final secs = (remainingMs % 60000) ~/ 1000;
    return ActionChip(
      onPressed: onCancel,
      avatar: const Icon(Icons.timer, size: 16),
      label: Text('$label: $mins:${secs.toString().padLeft(2, '0')}'),
      labelStyle: Theme.of(context).textTheme.labelSmall,
    );
  }
}

class _ControlIcon extends StatelessWidget {
  const _ControlIcon({required this.icon, required this.tooltip, required this.onTap, this.size = 26});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: 56,
        height: 56,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: scheme.surfaceVariant,
            border: Border.all(color: scheme.outlineVariant),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 3, offset: const Offset(0, 1))],
          ),
          child: Pressable(
            onTap: onTap,
            child: Center(child: Icon(icon, size: size, color: scheme.onSurface)),
          ),
        ),
      ),
    );
  }
}

class _PlayModeButton extends StatelessWidget {
  const _PlayModeButton({required this.mode, required this.strings, required this.onTap});
  final PlayMode mode;
  final AppStrings strings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, text) = switch (mode) {
      PlayMode.repeatOne => (Icons.repeat_one, strings.modeRepeatOne),
      PlayMode.shuffle => (Icons.shuffle, strings.modeShuffle),
      PlayMode.sequential => (Icons.repeat, strings.modeSequential),
    };
    return Tooltip(
      message: '${strings.modePrefix}: $text',
      child: SizedBox(
        width: 56,
        height: 56,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: scheme.surfaceVariant,
            border: Border.all(color: scheme.outlineVariant),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 3, offset: const Offset(0, 1))],
          ),
          child: Pressable(
            onTap: onTap,
            child: Center(child: Icon(icon, size: 26, color: scheme.onSurface)),
          ),
        ),
      ),
    );
  }
}

class _EditSongSheet extends ConsumerStatefulWidget {
  const _EditSongSheet({required this.song, required this.strings, required this.onSave});
  final Song song;
  final AppStrings strings;
  final ValueChanged<Song> onSave;

  @override
  ConsumerState<_EditSongSheet> createState() => _EditSongSheetState();
}

class _EditSongSheetState extends ConsumerState<_EditSongSheet> {
  late final TextEditingController _title;
  late final TextEditingController _artist;
  late String? _albumArt;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.song.title);
    _artist = TextEditingController(text: widget.song.artist);
    _albumArt = widget.song.albumArtUri;
  }

  @override
  void dispose() {
    _title.dispose();
    _artist.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _albumArt = picked.path);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 48, height: 4, decoration: BoxDecoration(color: scheme.onSurfaceVariant.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(2))),
              const SizedBox(height: 20),
              Align(alignment: Alignment.centerLeft, child: Text(widget.strings.editInfoTitle, style: Theme.of(context).textTheme.headlineSmall)),
              const SizedBox(height: 24),
              // Album art + change-photo badge
              GestureDetector(
                onTap: _pickImage,
                child: SizedBox(
                  width: 120,
                  height: 120,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: _albumArt != null && _albumArt!.startsWith('/')
                              ? Image.file(File(_albumArt!), fit: BoxFit.cover, errorBuilder: (_, __, ___) => AlbumArtImage(uri: _albumArt))
                              : AlbumArtImage(uri: _albumArt),
                        ),
                      ),
                      Positioned(
                        bottom: 6,
                        right: 6,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: scheme.primary),
                          child: Icon(Icons.add_photo_alternate, size: 16, color: scheme.onPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _title,
                maxLines: 1,
                decoration: InputDecoration(
                  labelText: widget.strings.songTitleLabel,
                  prefixIcon: const Icon(Icons.audiotrack),
                  border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _artist,
                maxLines: 1,
                decoration: InputDecoration(
                  labelText: widget.strings.artistLabel,
                  prefixIcon: const Icon(Icons.person),
                  border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52), shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14)))),
                      child: Text(widget.strings.cancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _title.text.trim().isEmpty
                          ? null
                          : () => widget.onSave(widget.song.copyWith(
                                title: _title.text.trim(),
                                artist: _artist.text.trim().isEmpty ? widget.song.artist : _artist.text.trim(),
                                albumArtUri: _albumArt,
                              )),
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52), shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14)))),
                      child: Text(widget.strings.save),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
