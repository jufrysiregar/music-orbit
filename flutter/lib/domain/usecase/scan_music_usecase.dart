import '../repository/lyrics_repository.dart';
import '../repository/song_repository.dart';
import '../../data/platform/music_scanner.dart';

/// Port of `ScanMusicUseCase.kt`.
///
/// Triggers a device scan, bulk-upserts results into SQLite, then scans for sibling
/// `.lrc` / `.txt` lyrics files and saves any found.
class ScanMusicUseCase {
  const ScanMusicUseCase(this._songRepository, this._scanner, this._lyricsRepository);

  final SongRepository _songRepository;
  final MusicScanner _scanner;
  final LyricsRepository _lyricsRepository;

  Future<void> call() async {
    final scanned = await _scanner.scanAudioFiles();
    // A null result means the scan FAILED (permission lost / transient MediaStore error) —
    // do nothing, so we never wipe the library on a temporary hiccup.
    if (scanned == null) return;

    await _songRepository.upsertSongs(scanned);

    // Prune songs whose file no longer exists on the device (deleted via File Manager).
    // MediaStore no longer returns them, so anything not in this scan is gone.
    await _songRepository.deleteSongsNotIn(scanned.map((s) => s.id).toSet());

    // Auto-import lyrics from .lrc / .txt files on disk.
    final lyricsFound = await _scanner.scanLyricsForSongs(scanned);
    for (final lyrics in lyricsFound) {
      await _lyricsRepository.saveLyrics(lyrics);
    }
  }
}
