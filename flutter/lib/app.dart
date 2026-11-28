import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/route_observer.dart';
import '../core/theme/app_theme.dart';
import '../presentation/controllers/settings_controller.dart';
import '../presentation/navigation/app_router.dart';

/// Root widget — mirrors `MainActivity` + `MusicOrbitTheme`: resolves the theme + language
/// from preferences. Uses a SINGLE Navigator (MaterialApp's own) so the Android system back
/// gesture / hardware Back button pops the real route stack instead of closing the app.
/// The permission gate is the initial route (`/gate`); on grant it replaces itself with Home.
class MusicOrbitApp extends ConsumerWidget {
  const MusicOrbitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeValueProvider).value ?? 'SYSTEM';
    final themeMode = switch (theme) {
      'LIGHT' => ThemeMode.light,
      'DARK' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    return MaterialApp(
      title: 'Music Orbit',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      initialRoute: Routes.gate,
      onGenerateRoute: onGenerateRoute,
      navigatorObservers: [orbitRouteObserver],
    );
  }
}
