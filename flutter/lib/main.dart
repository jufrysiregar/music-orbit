import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/platform/orbit_audio_handler.dart';
import 'presentation/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Only the fast, UI-critical work happens before runApp so the first frame paints instantly.
  // IMPORTANT: we do NOT start audio_service, the foreground notification, home_widget, or any
  // MediaStore scan here — those are deferred until the permission gate confirms audio access
  // is granted (see lib/data/platform/platform_bootstrap.dart + PermissionGate). Starting them
  // before permission is granted can crash on some OEM ROMs (e.g. Xiaomi Android 13-15).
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
}
