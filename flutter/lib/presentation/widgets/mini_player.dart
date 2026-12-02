import 'package:flutter/material.dart';

import '../../core/constants.dart';
import '../../domain/model/song.dart';
import 'album_art_image.dart';
import 'pressable.dart';

/// Port of `MiniPlayer.kt`. Only artwork + text open the full player; the transport
/// buttons have independent tap targets. Play/Pause looks identical in both states —
/// same size, same tint, no filled circle — only the glyph swaps instantly.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({
    super.key,
    required this.song,
    required this.isPlaying,
    required this.onTogglePlayPause,
    required this.onPrevious,
    required this.onNext,
    required this.onClick,
    required this.previousLabel,
    required this.nextLabel,
    required this.playLabel,
    required this.pauseLabel,
  });

  final Song song;
  final bool isPlaying;
  final VoidCallback onTogglePlayPause;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onClick;
  final String previousLabel;
  final String nextLabel;
  final String playLabel;
  final String pauseLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      child: Row(
        children: [
          // Tapping this region opens the full player.
          Expanded(
            child: Pressable(
              onTap: onClick,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: SizedBox(
                        width: 46,
                        height: 46,
                        child: Hero(
                          tag: albumHeroTag,
                          child: AlbumArtImage(key: ValueKey('art-${song.id}'), uri: song.albumArtUri, placeholderSize: 26),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(song.title, key: ValueKey('t-${song.id}'), style: Theme.of(context).textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                          Text(
                            song.artist,
                            key: ValueKey('a-${song.id}'),
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _TransportButton(icon: Icons.skip_previous, onTap: onPrevious, tooltip: previousLabel, size: 44),
          const SizedBox(width: 2),
          // Play / Pause: borderless, identical look both states — only the glyph swaps.
          Pressable(
            onTap: onTogglePlayPause,
            child: SizedBox(
              width: 46,
              height: 46,
              child: Center(
                child: Icon(
                  isPlaying ? Icons.pause : Icons.play_arrow,
                  color: scheme.primary,
                  size: 30,
                ),
              ),
            ),
          ),
          const SizedBox(width: 2),
          _TransportButton(icon: Icons.skip_next, onTap: onNext, tooltip: nextLabel, size: 44),
        ],
      ),
    );
  }
}

class _TransportButton extends StatelessWidget {
  const _TransportButton({required this.icon, required this.onTap, required this.tooltip, required this.size});
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Center(child: Icon(icon, color: Theme.of(context).colorScheme.onSurface)),
      ),
    );
  }
}
