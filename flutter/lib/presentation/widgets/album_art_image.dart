import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/util/media_image_resolver.dart';

/// Port of `AlbumArtImage.kt`.
///
/// Blank/missing URI -> app-logo placeholder on a surfaceVariant fill; otherwise decodes
/// the artwork (content:// or file) through [MediaImageResolver] and crops to fill.
/// No crossfade (matches `crossfade(false)`) so corners never flicker sharp->rounded.
class AlbumArtImage extends StatelessWidget {
  const AlbumArtImage({super.key, required this.uri, this.placeholderSize = 48});

  final String? uri;
  final double placeholderSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (uri == null || uri!.trim().isEmpty) {
      return DecoratedBox(
        decoration: BoxDecoration(color: scheme.surfaceVariant),
        child: Center(
          child: Image.asset(
            'assets/app_logo.png',
            width: placeholderSize,
            height: placeholderSize,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Icon(Icons.music_note, size: placeholderSize, color: scheme.onSurfaceVariant),
          ),
        ),
      );
    }
    return FutureBuilder<Uint8List?>(
      future: MediaImageResolver.resolve(uri),
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes == null) {
          return DecoratedBox(
            decoration: BoxDecoration(color: scheme.surfaceVariant),
            child: Center(
              child: Image.asset(
                'assets/app_logo.png',
                width: placeholderSize,
                height: placeholderSize,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          );
        }
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) => DecoratedBox(
            decoration: BoxDecoration(color: scheme.surfaceVariant),
            child: Icon(Icons.music_note, color: scheme.onSurfaceVariant),
          ),
        );
      },
    );
  }
}
