import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/route_observer.dart';
import '../../core/theme/app_colors.dart';
import '../controllers/settings_controller.dart';

/// Cosmic animated backdrop — an upgraded port of `OrbitBackground.kt`.
///
/// For the two SIGNATURE Music Orbit themes it renders the aurora glows + a 4-point
/// twinkling starfield. For every other theme (standard light/dark and the character
/// themes) it renders only a clean, plain base gradient (no aurora, no stars), matching
/// the "bersih polos" requirement.
class OrbitBackground extends ConsumerStatefulWidget {
  const OrbitBackground({super.key});

  @override
  ConsumerState<OrbitBackground> createState() => _OrbitBackgroundState();
}

class _OrbitBackgroundState extends ConsumerState<OrbitBackground>
    with SingleTickerProviderStateMixin, RouteAware {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );

  Route? _route;
  bool _lastShowStars = false;

  static final List<_Star> _stars = _makeStars(72);

  static List<_Star> _makeStars(int count) {
    final rnd = math.Random(42);
    final palette = <Color>[
      Colors.white,
      Colors.white,
      Colors.white,
      AppColors.orbitCyan,
      AppColors.orbitMagenta,
      AppColors.orbitBlue,
      AppColors.orbitViolet,
    ];
    return List.generate(count, (i) {
      final isSparkle = rnd.nextBool();
      return _Star(
        x: rnd.nextDouble(),
        y: rnd.nextDouble(),
        radius: isSparkle ? (2.0 + rnd.nextDouble() * 4.5) : (0.6 + rnd.nextDouble() * 1.8),
        baseAlpha: 0.35 + rnd.nextDouble() * 0.6,
        phase: rnd.nextDouble() * math.pi * 2,
        speed: 0.6 + rnd.nextDouble() * 1.4,
        color: palette[rnd.nextInt(palette.length)],
        isSparkle: isSparkle,
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != _route) {
      if (_route != null) orbitRouteObserver.unsubscribe(this);
      _route = route;
      if (route != null) orbitRouteObserver.subscribe(this, route);
    }
  }

  @override
  void didPushNext() => _controller.stop();

  @override
  void didPopNext() {
    if (mounted && _lastShowStars) _controller.repeat();
  }

  @override
  void dispose() {
    orbitRouteObserver.unsubscribe(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final showStars = ref.watch(starsEnabledProvider);

    // Only run the twinkle animation for signature themes; stop it otherwise (saves GPU).
    if (showStars != _lastShowStars) {
      _lastShowStars = showStars;
      if (showStars) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }

    return Positioned.fill(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => CustomPaint(
              painter: _OrbitPainter(
                baseColor: scheme.background,
                isDark: isDark,
                showAuroraAndStars: showStars,
                t: _controller.value * math.pi * 2,
                stars: _stars,
              ),
              size: Size.infinite,
            ),
          ),
        ),
      ),
    );
  }
}

class _Star {
  const _Star({
    required this.x,
    required this.y,
    required this.radius,
    required this.baseAlpha,
    required this.phase,
    required this.speed,
    required this.color,
    required this.isSparkle,
  });
  final double x, y, radius, baseAlpha, phase, speed;
  final Color color;
  final bool isSparkle;
}

class _OrbitPainter extends CustomPainter {
  _OrbitPainter({
    required this.baseColor,
    required this.isDark,
    required this.showAuroraAndStars,
    required this.t,
    required this.stars,
  });

  final Color baseColor;
  final bool isDark;
  final bool showAuroraAndStars;
  final double t;
  final List<_Star> stars;

  static const _bottomTintDark = Color(0xFF0A0C14);
  static const _bottomTintLight = Color(0xFFE9F1FC);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bgRect = Rect.fromLTWH(0, 0, w, h);

    // Plain base gradient (always — this is the "clean" background for standard/character themes).
    final bottomTint = isDark ? _bottomTintDark : _bottomTintLight;
    canvas.drawRect(
      bgRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [baseColor, bottomTint],
        ).createShader(bgRect),
    );

    // Aurora + starfield ONLY for the signature Music Orbit themes.
    if (!showAuroraAndStars) return;

    double aDark(double d, double l) => isDark ? d : l;
    _glow(canvas, Offset(w * 0.08, h * 0.06), w * 0.90, AppColors.orbitViolet.withValues(alpha: aDark(0.34, 0.20)));
    _glow(canvas, Offset(w * 0.98, h * 0.02), w * 0.70, AppColors.orbitCyan.withValues(alpha: aDark(0.26, 0.16)));
    _glow(canvas, Offset(w * 0.86, h * 0.34), w * 0.72, AppColors.orbitBlue.withValues(alpha: aDark(0.26, 0.15)));
    _glow(canvas, Offset(w * 0.10, h * 0.50), w * 0.82, AppColors.orbitIndigo.withValues(alpha: aDark(0.24, 0.14)));
    _glow(canvas, Offset(w * 0.92, h * 0.70), w * 0.78, AppColors.orbitMagenta.withValues(alpha: aDark(0.22, 0.15)));
    _glow(canvas, Offset(w * 0.06, h * 0.98), w * 0.88, AppColors.orbitCyan.withValues(alpha: aDark(0.24, 0.15)));
    _glow(canvas, Offset(w * 0.62, h * 0.96), w * 0.72, AppColors.orbitViolet.withValues(alpha: aDark(0.22, 0.13)));

    final globalAlphaScale = isDark ? 1.0 : 0.5;
    for (final s in stars) {
      final twinkle = 0.5 + 0.5 * math.sin(t * s.speed + s.phase);
      final alpha = (s.baseAlpha * (0.35 + 0.65 * twinkle) * globalAlphaScale).clamp(0.0, 1.0);
      final center = Offset(s.x * w, s.y * h);
      if (s.isSparkle) {
        _drawSparkle(canvas, center, s.radius * (0.8 + 0.4 * twinkle), s.color, alpha);
      } else {
        canvas.drawCircle(center, s.radius, Paint()..color = s.color.withValues(alpha: alpha));
      }
    }
  }

  void _glow(Canvas canvas, Offset center, double radius, Color color) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)]).createShader(rect),
    );
  }

  void _drawSparkle(Canvas canvas, Offset c, double r, Color color, double alpha) {
    if (r <= 0 || alpha <= 0) return;
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: alpha * 0.5), color.withValues(alpha: 0)],
        ).createShader(rect),
    );
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r);
    canvas.drawPath(
      path,
      Paint()
        ..shader = RadialGradient(
          colors: [color.withValues(alpha: alpha), color.withValues(alpha: alpha * 0.15)],
        ).createShader(rect),
    );
    canvas.drawCircle(c, r * 0.18, Paint()..color = Colors.white.withValues(alpha: alpha.clamp(0.0, 1.0)));
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter old) =>
      old.t != t || old.isDark != isDark || old.baseColor != baseColor || old.showAuroraAndStars != showAuroraAndStars;
}
