import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import 'battery_opt.dart';
import 'now_playing_widget_bridge.dart';
import 'orbit_audio_handler.dart';

/// Heavy platform-service initialization that must NOT run before audio permission is
/// granted (starting the foreground media service / notification early can crash or hang on
/// some OEM ROMs, e.g. Xiaomi Android 13-15). Called exactly once from the permission gate
/// after `Permission.audio` / `Permission.storage` is confirmed granted.
bool _done = false;

Future<void> initPlatformServices(OrbitAudioHandler handler) async {
  if (_done) return;
  _done = true;

  try {
    await HomeWidget.setAppGroupId('com.musicorbit.musicorbit');
    await NowPlayingWidgetBridge.instance.init();
  } catch (e, s) {
    debugPrint('[bootstrap] home_widget init failed: $e\n$s');
  }

  try {
    await AudioService.init(
      builder: () => handler,
      config: AudioServiceConfig(
        androidNotificationChannelId: 'music_orbit_playback',
        androidNotificationChannelName: 'Playback',
        androidNotificationOngoing: true,
        // audio_service asserts ongoing==true requires stopForegroundOnPause==true.
        // Semantics: the foreground service + ongoing notification stay ACTIVE the whole
        // time the playback state reports playing==true; it only demotes once PAUSED.
        androidStopForegroundOnPause: true,
        androidNotificationIcon: 'drawable/ic_stat_music',
      ),
    );
    await handler.init();
  } catch (e, s) {
    debugPrint('[bootstrap] audio_service init failed (continuing without media notification): $e\n$s');
  }

  // OEM power managers (Xiaomi/MIUI etc.) freeze the app on screen-off unless it is
  // exempted from battery optimization — ask exactly once, non-blocking.
  maybePromptBatteryExemption();
}
