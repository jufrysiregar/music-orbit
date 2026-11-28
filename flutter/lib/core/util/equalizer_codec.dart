/// Port of `EqualizerCodec.kt` — serialize/deserialize EQ band levels as "[a,b,c]".
/// Shared by the player (startup restore) and the equalizer screen (live edits).
class EqualizerCodec {
  static String toJson(List<int> levels) => '[${levels.join(',')}]';

  static List<int> fromJson(String? raw) {
    if (raw == null) return const [];
    final body = raw.trim();
    final inner = body.startsWith('[') && body.endsWith(']')
        ? body.substring(1, body.length - 1)
        : body;
    if (inner.trim().isEmpty) return const [];
    return inner
        .split(',')
        .map((e) => int.tryParse(e.trim()))
        .whereType<int>()
        .toList();
  }
}
