import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/i18n/app_strings.dart';
import '../../data/platform/media_delete.dart';
import '../../domain/model/song.dart';
import '../controllers/settings_controller.dart';
import '../providers.dart';
import '../widgets/album_art_image.dart';
import '../widgets/orbit_background.dart';
import '../widgets/pressable.dart';

/// "Lagu yang Dihapus" — lists soft-deleted (Trash) songs and lets the user restore them
/// or permanently delete the physical file + DB row.
class DeletedSongsScreen extends ConsumerWidget {
  const DeletedSongsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final strings = ref.watch(appStringsProvider);
    final deletedAsync = ref.watch(deletedSongsProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(strings.deletedSongs),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: strings.back,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: Stack(
        children: [
          const OrbitBackground(),
          deletedAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e', style: TextStyle(color: scheme.onSurface))),
            data: (songs) {
              if (songs.isEmpty) {
                return Center(
                  child: Text(strings.noDeletedSongs,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant)),
                );
              }
              return SafeArea(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  itemCount: songs.length,
                  itemBuilder: (context, i) {
                    final song = songs[i];
                    return _DeletedRow(
                      song: song,
                      strings: strings,
                      onTap: () => _showActions(context, ref, strings, song),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showActions(BuildContext context, WidgetRef ref, AppStrings strings, Song song) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(song.title),
              subtitle: Text(song.artist),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.restore),
              title: Text(strings.restore),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _restore(context, ref, strings, song);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_forever, color: Theme.of(sheetContext).colorScheme.error),
              title: Text(strings.permanentDelete, style: TextStyle(color: Theme.of(sheetContext).colorScheme.error)),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _confirmPermanentDelete(context, ref, strings, song);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _restore(BuildContext context, WidgetRef ref, AppStrings strings, Song song) {
    ref.read(songRepositoryProvider).restoreSongs([song.id]);
    _toast(context, strings.restoredToast);
  }

  void _confirmPermanentDelete(BuildContext context, WidgetRef ref, AppStrings strings, Song song) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.permanentDeleteTitle),
        content: Text(strings.permanentDeleteBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(strings.no)),
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              final ok = await MediaDelete.deleteFiles([song.filePath]);
              if (ok) {
                ref.read(songRepositoryProvider).hardDeleteSongs([song.id]);
                _toast(context, strings.deletedToast);
              } else {
                _toast(context, strings.deleteFailedToast);
              }
            },
            child: Text(strings.yes),
          ),
        ],
      ),
    );
  }

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg), duration: const Duration(seconds: 2)));
  }
}

class _DeletedRow extends StatelessWidget {
  const _DeletedRow({required this.song, required this.strings, required this.onTap});
  final Song song;
  final AppStrings strings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Pressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: scheme.surface.withValues(alpha: 0.7),
            border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(width: 48, height: 48, child: AlbumArtImage(key: ValueKey('art-${song.id}'), uri: song.albumArtUri, placeholderSize: 24)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(song.title, style: Theme.of(context).textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(song.artist, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              Icon(Icons.more_horiz, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}
