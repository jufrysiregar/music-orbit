import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/util/media_image_resolver.dart';

/// Port of `AlbumArtImage.kt`.
///
/// Blank/missing URI -> app-logo placeholder on a surfaceVariant fill; otherwise decodes
/// the artwork (content:// or file) through [MediaImageResolver] and crops to fill.
///
/// Stateful + caches the decoded bytes per URI so a rebuild (player poll / sort / scroll)
/// never flashes the placeholder again — this was the "footer photo flicker" cause.
class AlbumArtImage extends StatefulWidget {
  const AlbumArtImage({super.key, required this.uri, this.placeholderSize = 48});

  final String? uri;
  final double placeholderSize;

  @override
  State<AlbumArtImage> createState() => _AlbumArtImageState();
}

class _AlbumArtImageState extends State<AlbumArtImage> {
  /// Global per-URI decoded-bytes cache. Call sites key this widget by `song.id`, so a track
  /// change creates a fresh state — the cache lets that new instance paint the artwork
  /// INSTANTLY (no placeholder flash) while still guaranteeing a clean re-render per song.
  static final Map<String, Uint8List> _cache = <String, Uint8List>{};
  static const int _cacheCap = 64;

  Uint8List? _bytes;
  bool _loading = false;
  String? _loadedUri;

  @override
  void initState() {
    super.initState();
    _load(widget.uri);
  }

  @override
  void didUpdateWidget(covariant AlbumArtImage old) {
    super.didUpdateWidget(old);
    if (old.uri != widget.uri) _load(widget.uri);
  }

  void _load(String? uri) {
    if (uri == null || uri.trim().isEmpty) {
      _bytes = null;
      _loading = false;
      _loadedUri = null;
      return;
    }
    // Cached from any previous instance (e.g. this exact song played before) -> instant.
    final cached = _cache[uri];
    if (cached != null) {
      _bytes = cached;
      _loading = false;
      _loadedUri = uri;
      return;
    }
    // Already resolving this URI -> reuse, no re-fetch, no flash.
    if (_loadedUri == uri && (_bytes != null || !_loading)) return;
    _loadedUri = uri;
    _loading = true;
    _bytes = null;
    MediaImageResolver.resolve(uri).then((b) {
      if (b != null) {
        _cache[uri] = b;
        if (_cache.length > _cacheCap) _cache.remove(_cache.keys.first);
      }
      if (!mounted || _loadedUri != uri) return;
      setState(() {
        _bytes = b;
        _loading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final blank = widget.uri == null || widget.uri!.trim().isEmpty;
    if (blank || (_bytes == null && !_loading)) {
      return _placeholder(scheme);
    }
    if (_bytes == null) {
      // Loading this URI for the first time: show the placeholder fill (no spinner) so the
      // box has a stable size.
      return _placeholder(scheme);
    }
    return Image.memory(
      _bytes!,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      errorBuilder: (_, __, ___) => _placeholder(scheme),
    );
  }

  Widget _placeholder(ColorScheme scheme) {
    return DecoratedBox(
      decoration: BoxDecoration(color: scheme.surfaceVariant),
      child: Center(
        child: Image.asset(
          'assets/app_logo.png',
          width: widget.placeholderSize,
          height: widget.placeholderSize,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) =>
              Icon(Icons.music_note, size: widget.placeholderSize, color: scheme.onSurfaceVariant),
        ),
      ),
    );
  }
}
