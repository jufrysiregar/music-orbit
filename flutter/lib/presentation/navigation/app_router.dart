import 'package:flutter/material.dart';

import '../screen/about_screen.dart';
import '../screen/deleted_songs_screen.dart';
import '../screen/equalizer_screen.dart';
import '../screen/home_screen.dart';
import '../screen/landing_screen.dart';
import '../screen/lyrics_screen.dart';
import '../screen/main_player_screen.dart';
import '../screen/permission_screen.dart';
import '../screen/settings_screen.dart';

/// Route names — a port of `Screen.kt`.
class Routes {
  static const landing = '/';
  static const gate = '/gate';
  static const home = '/home';
  static const mainPlayer = '/main_player';
  static const equalizer = '/equalizer';
  static const settings = '/settings';
  static const about = '/about';
  static const deletedSongs = '/deleted_songs';

  static String lyrics(int songId) => '/lyrics/$songId';
  static const lyricsPrefix = '/lyrics/';
}

const _kNavDuration = Duration(milliseconds: 320);

/// Slide-in-from-right (¼ width) + fade, matching the Compose
/// `slideInHorizontally { it / 4 } + fadeIn` enter/exit transitions (320 ms).
class OrbitPageRoute extends PageRouteBuilder {
  OrbitPageRoute({required Widget page, RouteSettings? settings})
      : super(
          settings: settings,
          transitionDuration: _kNavDuration,
          reverseTransitionDuration: _kNavDuration,
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            final slide = Tween<Offset>(begin: const Offset(0.25, 0), end: Offset.zero).animate(curved);
            return SlideTransition(
              position: slide,
              child: FadeTransition(opacity: curved, child: child),
            );
          },
        );
}

Route<dynamic>? onGenerateRoute(RouteSettings settings) {
  final name = settings.name ?? Routes.home;

  if (name.startsWith(Routes.lyricsPrefix)) {
    final songId = int.tryParse(name.substring(Routes.lyricsPrefix.length)) ?? 0;
    return OrbitPageRoute(page: LyricsScreen(songId: songId), settings: settings);
  }

  switch (name) {
    case Routes.landing:
      return OrbitPageRoute(page: const LandingScreen(), settings: settings);
    case Routes.gate:
      return OrbitPageRoute(page: const PermissionGate(), settings: settings);
    case Routes.home:
      return OrbitPageRoute(page: const HomeScreen(), settings: settings);
    case Routes.mainPlayer:
      return OrbitPageRoute(page: const MainPlayerScreen(), settings: settings);
    case Routes.equalizer:
      return OrbitPageRoute(page: const EqualizerScreen(), settings: settings);
    case Routes.settings:
      return OrbitPageRoute(page: const SettingsScreen(), settings: settings);
    case Routes.deletedSongs:
      return OrbitPageRoute(page: const DeletedSongsScreen(), settings: settings);
    case Routes.about:
      return OrbitPageRoute(page: const AboutScreen(), settings: settings);
    default:
      return OrbitPageRoute(page: const LandingScreen(), settings: settings);
  }
}
