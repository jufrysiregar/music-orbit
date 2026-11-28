import 'package:flutter/services.dart';

/// Deletes the physical audio files behind the given MediaStore content URIs / paths.
///
/// Native side (MainActivity) uses `MediaStore.createDeleteRequest` on Android 11+
/// (API 30+, shows the system consent dialog) and falls back to `contentResolver.delete`
/// / `File.delete` on older devices or when the request path is unavailable.
class MediaDelete {
  static const MethodChannel _channel = MethodChannel('musicorbit/media');

  /// Returns true if the deletion flow completed (files gone / consent granted).
  static Future<bool> deleteFiles(List<String> uris) async {
    if (uris.isEmpty) return true;
    try {
      final ok = await _channel.invokeMethod<bool>('deleteFiles', {'uris': uris});
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }
}
