import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/platform/now_playing_widget_bridge.dart';
import 'data/platform/orbit_audio_handler.dart';
import 'presentation/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Only the fast, UI-critical work happens before runApp so the first frame paints instantly
  // (no ~3s black screen). SharedPreferences is quick and the provider graph needs it.
  final prefs = await SharedPreferences.getInstance();
  final handler = OrbitAudioHandler();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        audioHandlerProvider.overrideWithValue(handler),
      ],
      child: const MusicOrbitApp(),
    ),
  );

  // Heavy platform init runs AFTER the first frame, non-blocking and guarded so a failure
  // never affects the already-rendered UI.
  WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrapPlatform(handler));
}

Future<void> _bootstrapPlatform(OrbitAudioHandler handler) async {
  try {
    await HomeWidget.setAppGroupId('com.musicorbit.musicorbit');
    await NowPlayingWidgetBridge.instance.init();
  } catch (e, s) {
    debugPrint('[main] home_widget init failed: $e\n$s');
  }

  try {
    // audio_service binds the platform media session / notification. The handler wraps a
    // just_audio player, so foreground playback already works even if this fails.
    await AudioService.init(
      builder: () => handler,
      config: AudioServiceConfig(
        androidNotificationChannelId: 'music_orbit_playback',
        androidNotificationChannelName: 'Playback',
        androidNotificationOngoing: true,
        // audio_service asserts ongoing==true requires stopForegroundOnPause==true.
        androidStopForegroundOnPause: true,
        androidNotificationIcon: 'drawable/ic_stat_music',
      ),
    );
    await handler.init();
  } catch (e, s) {
    debugPrint('[main] audio_service init failed (continuing without media notification): $e\n$s');
  }
}
