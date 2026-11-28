# ── Music Orbit release (R8/ProGuard) keep rules ─────────────────────────────
# These plugins are reached reflectively from Flutter method channels / the Android
# framework (services, receivers, MediaBrowser), so R8 must not strip or rename them,
# otherwise the release APK can crash on install/launch on some devices.

# audio_service (foreground media service + MediaBrowser service + button receiver)
-keep class com.ryanheise.audioservice.** { *; }
-keep interface com.ryanheise.audioservice.** { *; }

# on_audio_query (MediaStore scanner)
-keep class com.lucasjosino.on_audio_query.** { *; }

# home_widget (home-screen widget bridge + provider)
-keep class es.antonborri.home_widget.** { *; }

# Our own widget providers / receivers (referenced by manifest + Class.forName)
-keep class com.musicorbit.musicorbit.widget.** { *; }

# Flutter embedding
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# AppWidget / MediaBrowser entry points must survive even if only referenced by the manifest
-keep class * extends android.appwidget.AppWidgetProvider
-keep class * extends android.service.media.MediaBrowserService
-keep class * extends android.content.BroadcastReceiver

# Don't fail the build on missing optional Flutter/AndroidX transitive deps
-dontwarn io.flutter.**
-dontwarn com.ryanheise.**
-dontwarn androidx.**
