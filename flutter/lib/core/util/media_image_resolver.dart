import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';

/// Loads album-art bytes for a MediaStore `content://` URI (or a plain file path).
///
/// On Android the KMP app rendered these with Coil, which understands `content://`.
/// Flutter's `Image.file` / `Image.network` do not, so we read the bytes through a
/// small platform channel implemented in `MainActivity.kt`. Results are memoised so
/// the 250 ms player poll never re-reads the same artwork.
class MediaImageResolver {
  MediaImageResolver._();

  static const MethodChannel _channel = MethodChannel('musicorbit/media');
  static final Map<String, Uint8List?> _cache = <String, Uint8List?>{};

  /// Returns the decoded image bytes, or null when unavailable.
  static Future<Uint8List?> resolve(String? uri) async {
    if (uri == null || uri.trim().isEmpty) return null;
    if (_cache.containsKey(uri)) return _cache[uri];

    Uint8List? bytes;
    try {
      if (uri.startsWith('content://')) {
        final b64 = await _channel.invokeMethod<String>('readUri', {'uri': uri});
        bytes = b64 == null ? null : base64Decode(b64);
      } else if (uri.startsWith('file://')) {
        final path = Uri.parse(uri).toFilePath();
        bytes = await _readFile(path);
      } else {
        bytes = await _readFile(uri);
      }
    } catch (_) {
      bytes = null;
    }
    _cache[uri] = bytes;
    return bytes;
  }

  static Future<Uint8List?> _readFile(String path) async {
    try {
      final f = File(path);
      if (await f.exists()) return await f.readAsBytes();
    } catch (_) {}
    return null;
  }

  static void invalidate(String? uri) {
    if (uri != null) _cache.remove(uri);
  }
}
