/// Port of `TimeFormatter.kt` — converts milliseconds to "m:ss" (e.g. 75000 -> "1:15").
String formatDuration(int ms) {
  if (ms <= 0) return '0:00';
  final totalSeconds = ms ~/ 1000;
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}
