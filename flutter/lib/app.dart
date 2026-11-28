import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/route_observer.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/theme_choice.dart';
import '../data/platform/now_playing_widget_bridge.dart';
import '../presentation/controllers/settings_controller.dart';
import '../presentation/navigation/app_router.dart';

/// Root widget — resolves the selected [ThemeChoice] (9 themes) into a concrete
/// [ThemeSpec]. Uses a SINGLE Navigator (MaterialApp's own) so the Android system back
/// gesture / hardware Back button pops the real route stack instead of closing the app.
/// The permission gate is the initial route (`/gate`); on grant it replaces itself with Home.
///
/// Also syncs the active theme's colors to the home-screen widget whenever the theme changes.
class MusicOrbitApp extends ConsumerStatefulWidget {
  const MusicOrbitApp({super.key});

  @override
  ConsumerState<MusicOrbitApp> createState() => _MusicOrbitAppState();
}

class _MusicOrbitAppState extends ConsumerState<MusicOrbitApp> {
  ThemeChoice? _lastPushed;

  void _pushThemeToWidget(ThemeSpec spec) {
    final s = spec.data.colorScheme;
    NowPlayingWidgetBridge.instance.pushThemeColors(
      background: _argb(s.surface),
      titleColor: _argb(s.onSurface),
      artistColor: _argb(s.onSurfaceVariant),
      iconColor: _argb(s.primary),
      buttonBackground: _argb(s.surfaceVariant),
    );
  }

  static int _argb(Color c) => (c.a * 255).round() << 24 |
      (c.r * 255).round() << 16 |
      (c.g * 255).round() << 8 |
      (c.b * 255).round();

  @override
  Widget build(BuildContext context) {
    final choice = ref.watch(themeChoiceProvider);

    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    final spec = AppTheme.specFor(choice, platformBrightness: platformBrightness);

    // Push theme colors to the home-screen widget when the theme changes (and once on start).
    if (_lastPushed != choice) {
      _lastPushed = choice;
      _pushThemeToWidget(spec);
    }

    if (choice == ThemeChoice.system) {
      return MaterialApp(
        title: 'Music Orbit',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        initialRoute: Routes.landing,
        onGenerateRoute: onGenerateRoute,
        navigatorObservers: [orbitRouteObserver],
      );
    }

    return MaterialApp(
      title: 'Music Orbit',
      debugShowCheckedModeBanner: false,
      theme: spec.data,
      darkTheme: spec.data,
      themeMode: ThemeMode.light,
      initialRoute: Routes.landing,
      onGenerateRoute: onGenerateRoute,
      navigatorObservers: [orbitRouteObserver],
    );
  }
}
