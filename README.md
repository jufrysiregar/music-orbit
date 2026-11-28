# 🎵 Music Orbit (Flutter)

> An **offline-first** local music player — migrated from **Kotlin Multiplatform (KMP) / Jetpack Compose** to **Flutter (Dart)**.
>
> **Version: 1.1.1** · **Status: Android-first** · iOS **not tested / not updated** (see the iOS section).

The original KMP sources (`shared/`, `androidApp/`, `iosApp/`) at the repo root are **left untouched**. The Flutter implementation lives separately in this `flutter/` folder.

---

## 📱 About

**Music Orbit** plays local audio files directly from device storage. All data is stored locally — no server, no internet needed to play. The UI is **bilingual**: **English** and **Bahasa Indonesia**.

**Navigation (matching the current app code, not the old README):** the app opens to **Home (the song list)** after the permission gate; the **Main Player** is reached by tapping a song / the Mini Player, or via the **Back** button. There is no Bottom Navigation Bar — navigation is purely icon-based + Back.

---

## 🤖 Platform Status (IMPORTANT)

| Feature | Android | iOS |
|---------|:-------:|:---:|
| Playback + background + notification | ✅ implemented & device-tested | ⚠️ **not tested** |
| Music scanner (MediaStore) + ID3 | ✅ | ❌ (Android-only) |
| Equalizer (`android.media.audiofx`) | ✅ | ❌ (Android-only) |
| Home-screen widget | ✅ | ❌ (Android-only) |
| Draggable notification seek bar | ✅ (Android 11+) | ❌ |
| Persistent playback resume | ✅ | ⚠️ not tested |

> **All development and testing so far is Android-only**, run on a **physical phone**. The only Android emulator image on the dev machine is an unstable API 37 preview that fails to boot, so it is not used. **The iOS side has not been touched for testing or updates** — `on_audio_query`, the native equalizer, and the widget are unavailable on iOS (the original KMP iOS target was also a stub).

---

## ✨ Features (Android)

### 🎧 Music Playback
- `.mp3`, `.flac`, `.aac`, `.ogg`, `.m4a` via `just_audio`.
- **Background playback** — keeps running when minimized / swiped away from recent tasks (`audio_service`).
- **System notification & lock screen**: Album Art, Title, Artist + **Previous / Play-Pause / Next / Stop (X)**. The Stop (X) control appears only while paused.
- **Draggable seek bar in the notification** (Android 11+): drag the notification row to seek forward/back.

### 🎚️ Playback Resume (Persistent)
- Stores **`last_played_song_id` + `last_played_position_ms`** in `SharedPreferences`.
- Saved on: **pause**, **manual seek**, **every 4 seconds while playing**, and on **background / app close**.
- On reopening (cold start / after a phone reboot): the last track loads **paused at the saved position** (no autoplay); the footer, Main Player, elapsed time, and seek bar immediately show that position. Press Play → continues right from there.
- Changing tracks (Next/Prev/tap/auto-complete) → resets the position to `00:00`.

### 🗂️ Playback Modes (single tap, cycles)
`Sequential → Shuffle → Repeat One → Sequential`. The mode button stays a static circle (no radius morphing / harsh color flip).

### 🔍 Precise Metadata
The scanner reads MediaStore tags + an ID3 fallback (`audio_metadata_reader`) + filename formatting (underscores/hyphens → spaces). Persisted to SQLite.

### 📋 Song List (Home)
- Real-time title/artist search (inline header).
- Sort: **Newest / Most played / A-Z / Artist / Favorites** (auto-saved; every mode uses a **deterministic tiebreaker** so same-artist tracks don't shuffle randomly).
- **Loading indicator** during the initial scan (never a blank screen).
- **Pull-to-refresh** to rescan + **auto-prune** of songs whose files were deleted from the File Manager.
- **Floating Mini Player** at the bottom (opaque background, no bleed-through); tap → Main Player (album-art **Hero morph**).

### 🎵 Lyrics
- Stored lyrics + **inline edit** (pencil), Save/Cancel offline, real-time.
- **Search Lyrics** button → Google `"Lirik [Title] [Artist]"`.
- **`.lrc`** support (timestamps stripped) + `.txt`; **`[LIRIK]`** badge in the list (from a LEFT JOIN on the Lyrics table).

### 🎚️ Equalizer
- **10 presets**: Normal, Pop, Rock, Jazz, Classical, Dance, Hip-Hop, Vocal, Acoustic, Electronic.
- Real-time frequency-band sliders + enable toggle.
- Native `android.media.audiofx.Equalizer` bound to the `just_audio` session via a **MethodChannel**.

### ⚙️ Settings & More
- Theme **Light / Dark / System** ("Obsidian Void" / "Titanium Slate" palette, **Sora + Outfit** fonts).
- **Sleep Timer**: Off / 5 / 15 / 30 / 60 min + **Custom**.
- **Language**: en / id. **About** (LinkedIn / Email / portfolio).
- **Favorites** (heart + heart-burst), **edit metadata + change album art** (real-time to Player/Mini/list/notification).
- **Home-screen widget**: artwork (downsampled) + title/artist + Next/Prev/Play-Pause transport, synced via `home_widget`.

---

## 🏗️ Architecture (MVVM + Clean, Riverpod)

```
lib/
├── main.dart                         # runApp first (instant UI), init audio_service/home_widget after the first frame
├── app.dart                          # MaterialApp (single navigator) + theme/language + navigatorObservers
├── core/
│   ├── theme/  app_colors · app_theme · app_typography   # Obsidian/Titanium, Sora+Outfit
│   ├── i18n/   app_strings                                 # en/id, port of AppStrings.kt
│   ├── util/   time_formatter · equalizer_codec · media_image_resolver
│   ├── constants.dart · route_observer.dart
├── domain/
│   ├── model/      song · song_data · lyrics · playback_state · play_mode · sort_order · queue_item
│   ├── repository/ song_repository · lyrics_repository · preferences_repository (interfaces)
│   └── usecase/    get_songs · get_sorted_songs · scan_music · get_lyrics · save_lyrics
├── data/
│   ├── db/         database_helper (sqflite, memoized open + busy_timeout) · db_change_bus
│   ├── repository/ song · lyrics · preferences (impl)
│   └── platform/   music_scanner (on_audio_query, async I/O) · orbit_audio_handler (just_audio+audio_service, tag-based id)
│                   equalizer_engine (MethodChannel) · now_playing_widget_bridge (home_widget)
└── presentation/
    ├── providers.dart                # equivalent of Koin SharedModule + AndroidModule
    ├── controllers/                  # PlayerController · HomeController · EqualizerController · LyricsController · SettingsController
    ├── navigation/app_router.dart    # routes + opaque slide transition (320ms)
    ├── screen/                       # permission · home · main_player · equalizer · lyrics · settings · about
    └── widgets/                      # orbit_background (RepaintBoundary+pause) · glass_card · album_art_image · mini_player · seek_bar_section · lyrics_badge · heart_burst · pressable
```

```
UI (Consumer) → Controller (StateNotifier) → UseCase → Repository → sqflite / shared_preferences
                                          ↕
                     Platform (just_audio / audio_service / MethodChannel EQ / on_audio_query / home_widget)
```

---

## 🛠️ Tech Stack

| Category | Package |
|----------|---------|
| Language | Dart (Flutter 3.47 stable) |
| State management | `flutter_riverpod` |
| Audio + notification | `just_audio` + `audio_service` |
| Scanner & ID3 | `on_audio_query` + `audio_metadata_reader` |
| Database | `sqflite` (schema identical to the original SQLDelight) |
| Preferences | `shared_preferences` |
| Equalizer | MethodChannel → `android.media.audiofx.Equalizer` |
| Fonts | `google_fonts` (Sora + Outfit) |
| Permissions | `permission_handler` |
| Home-screen widget | `home_widget` + native AppWidgetProvider (RemoteViews) |
| Launcher icon | `flutter_launcher_icons` (source `assets/icon_apps.jpg`) |
| Other | `url_launcher`, `image_picker` |

Min SDK **26**, target SDK follows Flutter (Android 15 / compileSdk 36). Android package: `com.musicorbit.musicorbit`.

---

## 🗃️ Database Schema (identical to the original SQLDelight)

```sql
CREATE TABLE Song (
    id INTEGER PRIMARY KEY, title TEXT NOT NULL, artist TEXT NOT NULL, album TEXT NOT NULL,
    duration INTEGER NOT NULL, filePath TEXT NOT NULL, albumArtUri TEXT,
    playCount INTEGER NOT NULL DEFAULT 0, dateAdded INTEGER NOT NULL
);
CREATE TABLE Lyrics (
    songId INTEGER PRIMARY KEY REFERENCES Song(id) ON DELETE CASCADE,
    lyricsText TEXT NOT NULL, hasLrc INTEGER NOT NULL DEFAULT 0
);
```
Favorites are stored in preferences as a comma-separated id list (not a DB column).

## 🔑 Stored preferences
`last_played_song_id`, `last_played_position_ms`, `sort_order`, `play_mode`, `theme`, `language`, `sleep_timer`, `eq_preset`, `eq_bands`, `eq_enabled`, `favorites`.

---

## 🚀 Getting Started (Android)

```bash
cd flutter
flutter pub get
flutter run            # physical Android device / emulator (API 26+)
flutter build apk --debug
flutter build apk --release
```
- Grant media access when prompted (the permission gate requests it automatically).
- **A physical phone over USB is recommended** — the API 37 emulator on the dev machine fails to boot.

### iOS — NOT tested / NOT updated
`just_audio` + `audio_service` + `sqflite` + `shared_preferences` are theoretically available on iOS, **but**:
- The scanner (`on_audio_query`) and Equalizer (`audiofx`) are **Android-only**.
- `home_widget` (widget) is **Android-only**.
- iOS background audio requires *Background Modes → Audio* in Xcode.
- **No iOS runtime testing has been done.** iOS support should be considered **incomplete / unverified**.

---

## 🧪 Verification (Android)

- `flutter analyze` → **0 errors** (only info-level `surfaceVariant`/`background` deprecations remain, kept intentionally so the color tokens match KMP exactly).
- `flutter test` → passing.
- `flutter build apk --debug` → **SUCCESS**, `versionName 1.1.1` (~185 MB).
- Most behaviors have been device-tested on a **physical Android phone** (stable footer during sort, resume, widget, notification seek bar, transitions).

### Android technical notes (AGP 8 + audio_service)
- **Gradle shim** for the unmaintained `on_audio_query_android` 1.1.0 plugin (needs `namespace`, JVM target 17, `compileSdk` 36) — applied via a `subprojects { afterEvaluate { ... } }` reflection block in `android/build.gradle.kts`. **No Dart code was changed** for this.
- **audio_service**: `MainActivity` extends `AudioServiceActivity`; the manifest declares `<service com.ryanheise.audioservice.AudioService>` + `MediaButtonReceiver`; `androidNotificationOngoing: true` requires `androidStopForegroundOnPause: true`.
- **home_widget**: the provider class lives in the `.widget` subpackage, so refresh uses `qualifiedAndroidName` (fully-qualified name), not `androidName`.

---

## 📄 License

```
Copyright (c) 2024 MJS — Universitas Potensi Utama
MIT-style permission (see the original KMP README).
```

---

<div align="center">
  <sub>M. Juffri Siregar (Jufry Siregar) - Universitas Potensi Utama '19 - Informatika</sub><br>
  <sub>v1.1.1 — Flutter port (Android)</sub>
</div>
