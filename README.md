# Music Orbit (Flutter)

> An **offline-first** local music player, migrated from **Kotlin Multiplatform (KMP) / Jetpack Compose** to **Flutter (Dart)**.
>
> **Version: 1.1.1** | **Status: Android-first** | iOS **not tested / not updated** (see the iOS section).

The original KMP sources (`shared/`, `androidApp/`, `iosApp/`) are kept untouched in the repo. The Flutter implementation lives in the `flutter/` subfolder — run all `flutter` commands from inside `flutter/`.

---

## About

**Music Orbit** plays local audio files directly from device storage. All data is stored locally — no server, no internet needed to play. The UI is fully **multilingual**: **Bahasa Indonesia** (default), **English**, **简体中文**, **日本語**, **한국어**.

**Navigation:** the app opens to **Home (the song list)** after the permission gate; the **Main Player** is reached by tapping a song / the Mini Player, or via the **Back** button. No Bottom Navigation Bar — icon + Back only.

---

## Platform Status

| Feature | Android | iOS |
|---------|:-------:|:---:|
| Playback + background + notification | implemented & device-tested | not tested |
| Music scanner (MediaStore) + ID3 | yes | no (Android-only) |
| Equalizer (`android.media.audiofx`) | yes | no (Android-only) |
| Home-screen widget | yes | no (Android-only) |
| Draggable notification seek bar | yes (Android 11+) | no |
| Persistent playback resume | yes | not tested |
| Trash / Deleted Songs | yes | not tested |

> All development and testing is **Android-only**, on a **physical phone**. The only emulator image on the dev machine (API 37 preview) hangs at boot and is not used. iOS has not been touched for testing or updates.

---

## Features

### Playback
- `.mp3`, `.flac`, `.aac`, `.ogg`, `.m4a` via `just_audio`.
- Background playback (survives minimize / swipe-from-recents) via `audio_service`.
- System notification & lock screen: album art, title, artist + Previous / Play-Pause / Next / Stop (X). Stop (X) appears only while paused.
- Draggable seek bar directly in the notification (Android 11+).

### Persistent resume
- Stores `last_played_song_id` + `last_played_position_ms`.
- Saved on pause, manual seek, every 4s while playing, and on background/close.
- On reopen (cold start / reboot): the last track loads **paused at the saved position** (no autoplay); footer, player, time and seek bar show that position. Play continues from there.
- Changing tracks resets the position to 00:00.

### Playback modes
Sequential / Shuffle / Repeat One, one-tap cycle. The mode button stays a static circle.

### Metadata
MediaStore tags + ID3 fallback (`audio_metadata_reader`) + filename formatting. Persisted to SQLite.

### Song list (Home)
- Real-time title/artist search.
- Sort: Newest / Most played / A-Z / Artist / Favorites (auto-saved; every sort uses a deterministic tiebreaker so equal keys never shuffle randomly). Play counts persist across rescans.
- Loading indicator during the initial scan; pull-to-refresh rescans and prunes files deleted from the device.
- Floating Mini Player footer (opaque; gradient on special themes); tap opens the Main Player (album-art Hero morph).

### Trash / Deleted Songs
- Long-press a song to enter multi-select; a trash icon + count + cancel appear in the header.
- Confirm dialog (Yes/No) moves selected songs to the Trash (`isDeleted = 1`); the currently playing track is stopped if deleted.
- **Settings > Deleted Songs**: restore, or **Delete Permanently** (system consent via `MediaStore.createDeleteRequest` on Android 11+, `File.delete` fallback) removing the file + DB row + lyrics.

### Lyrics
Stored lyrics + inline edit (pencil), offline save; Search Lyrics on Google; `.lrc` (timestamps stripped) & `.txt`; `[LIRIK]` badge from the Lyrics table.

### Equalizer
10 presets (Normal, Pop, Rock, Jazz, Classical, Dance, Hip-Hop, Vocal, Acoustic, Electronic) + band sliders, via native `audiofx.Equalizer` bound to the player session over a MethodChannel.

### Themes (9)
- **Standard (clean, no starfield):** Sistem (follows device), Terang, Gelap.
- **Signature Music Orbit (cosmic starfield):** Tema 1 (light), Tema 2 (dark).
- **Character (clean UI, no starfield):** Feminim 1 (light, rose), Gentle 1 (light, steel), Feminim 2 (dark, rose/lilac), Gentle 2 (dark, navy).
- Active theme syncs to the Mini Player footer, the home-screen widget colors, and (Android 12+) the notification accent.

### Settings
Sleep Timer (Off/5/15/30/60/Custom), Theme (9, fixed order), Language (5, fixed order, native labels), Deleted Songs, About. Main items are sorted A-Z by the active language. Sleep countdown badge sits at the top-right of the player.

---

## Architecture (MVVM + Clean, Riverpod)

```
flutter/lib/
├── main.dart            # runApp first; heavy init deferred until audio permission granted
├── app.dart             # MaterialApp (single navigator) + theme resolution + widget theme sync
├── core/                # theme (9 ThemeChoice + palettes), i18n (5 langs), utils, route_observer
├── domain/              # models (incl. Song.isDeleted), repository interfaces, use cases
├── data/                # sqflite (isDeleted column, preserved playCount), prefs, scanner,
│                        # audio_service handler (tag-based current id), EQ channel, widget bridge,
│                        # media_delete channel, platform bootstrap
└── presentation/        # providers, controllers, screens (permission/home/player/equalizer/
                         # lyrics/settings/deleted/about), widgets (starfield, glass card, ...)
```

Key invariants (found via device testing):
- **Single navigator** (`initialRoute` + `onGenerateRoute`) so the system back gesture pops instead of exiting.
- Current track resolved by **media tag/id**, never by list index (stable across sort/scroll).
- `home_widget` provider is in the `.widget` subpackage → refresh uses `qualifiedAndroidName`.
- `pendingResult.finish()` in the widget receiver guarded by an `AtomicBoolean`.

---

## Tech Stack

| Category | Package |
|----------|---------|
| Language | Dart (Flutter 3.47 stable) |
| State management | `flutter_riverpod` |
| Audio + notification | `just_audio` + `audio_service` |
| Scanner & ID3 | `on_audio_query` + `audio_metadata_reader` |
| Database | `sqflite` (schema identical to the original SQLDelight) |
| Preferences | `shared_preferences` |
| Equalizer | MethodChannel -> `android.media.audiofx.Equalizer` |
| Fonts | `google_fonts` (Sora + Outfit) |
| Permissions | `permission_handler` |
| Home-screen widget | `home_widget` + native AppWidgetProvider (RemoteViews) |
| Launcher icon | `flutter_launcher_icons` (source `assets/icon_apps.jpg`) |
| Other | `url_launcher`, `image_picker` |

Min SDK 26, target SDK follows Flutter. Android package: `com.musicorbit.musicorbit`.

---

## Database Schema

```sql
CREATE TABLE Song (
    id INTEGER PRIMARY KEY, title TEXT NOT NULL, artist TEXT NOT NULL, album TEXT NOT NULL,
    duration INTEGER NOT NULL, filePath TEXT NOT NULL, albumArtUri TEXT,
    playCount INTEGER NOT NULL DEFAULT 0, dateAdded INTEGER NOT NULL,
    isDeleted INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE Lyrics (
    songId INTEGER PRIMARY KEY REFERENCES Song(id) ON DELETE CASCADE,
    lyricsText TEXT NOT NULL, hasLrc INTEGER NOT NULL DEFAULT 0
);
```
Favorites are stored in preferences as a comma-separated id list.

## Stored preferences
`last_played_song_id`, `last_played_position_ms`, `sort_order`, `play_mode`, `theme`, `language`, `sleep_timer`, `eq_preset`, `eq_bands`, `eq_enabled`, `favorites`.

---

## Getting Started (Android)

```bash
cd flutter
flutter pub get
flutter run                 # physical Android device (API 26+)
flutter build apk --debug
flutter build apk --release
```

Grant media access when prompted. A physical phone over USB is recommended (the API 37 emulator fails to boot).

### iOS — not tested / not updated
`on_audio_query`, the native equalizer, and `home_widget` are Android-only. iOS background audio also needs *Background Modes -> Audio* in Xcode. **No iOS runtime testing has been done**; iOS support is incomplete/unverified.

---

## Verification (Android)

- `flutter analyze` -> 0 errors.
- `flutter test` -> passing.
- `flutter build apk --debug` and `flutter build apk --release` -> both succeed (versionName 1.1.1).
- Behavior is code/build-verified; runtime UI/feature testing is ongoing on a physical phone.

### Android technical notes
- **AGP 8 Gradle shim** for the unmaintained `on_audio_query_android` 1.1.0 plugin (namespace, JVM target 17, compileSdk 36) via a guarded `subprojects { afterEvaluate { ... } }` reflection block in `android/build.gradle.kts` — no Dart changed for it.
- **audio_service**: `MainActivity` extends `AudioServiceActivity`; manifest declares the `AudioService` + `MediaButtonReceiver`; `androidNotificationOngoing: true` requires `androidStopForegroundOnPause: true`.
- **Release build** enables R8 with `-keep` rules for the reflectively-loaded plugin/widget classes.

---

## License

```
Copyright (c) 2024 MJS — Universitas Potensi Utama
MIT-style permission (see the original KMP README).
```

---

<align:center> M. Juffri Siregar (Jufry Siregar) - Universitas Potensi Utama '19 - Informatika 
<p> v1.1.1 — Flutter port (Android) </p> </align:center>
