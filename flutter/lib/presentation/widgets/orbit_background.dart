import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/route_observer.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/theme_choice.dart';
import '../controllers/settings_controller.dart';

/// Animated backdrop that adapts to the active theme group:
///  - standard (Sistem/Terang/Gelap): clean plain gradient, no effects.
///  - orbit signature (Tema 1/2): brand aurora glows + a 4-point twinkling starfield.
///  - character (Feminim/Gentle): a soft themed gradient built from the theme's own
///    primary/secondary/tertiary colors, with NO stars.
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
  bool _animating = false;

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
    if (mounted && _animating) _controller.repeat();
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
    final group = ref.watch(themeChoiceProvider).group;

    final animate = group != ThemeGroup.standard;
    if (animate != _animating) {
      _animating = animate;
      if (animate) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    }

    // Glow colors: brand palette for orbit, theme accents for character, none for standard.
    final glowColors = switch (group) {
      ThemeGroup.orbit => const [
          AppColors.orbitViolet,
          AppColors.orbitCyan,
          AppColors.orbitBlue,
          AppColors.orbitIndigo,
          AppColors.orbitMagenta,
        ],
      ThemeGroup.character => [scheme.primary, scheme.secondary, scheme.tertiary],
      ThemeGroup.standard => const <Color>[],
    };

    return Positioned.fill(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => CustomPaint(
              painter: _OrbitPainter(
                baseColor: scheme.background,
                isDark: isDark,
                group: group,
                glowColors: glowColors,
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
    required this.group,
    required this.glowColors,
    required this.t,
    required this.stars,
  });

  final Color baseColor;
  final bool isDark;
  final ThemeGroup group;
  final List<Color> glowColors;
  final double t;
  final List<_Star> stars;

  static const _bottomTintDark = Color(0xFF0A0C14);
  static const _bottomTintLight = Color(0xFFE9F1FC);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bgRect = Rect.fromLTWH(0, 0, w, h);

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

    if (group == ThemeGroup.standard || glowColors.isEmpty) return;

    final double alpha = isDark ? 0.28 : 0.16;
    _glow(canvas, Offset(w * 0.10, h * 0.06), w * 0.85, glowColors[0].withValues(alpha: alpha));
    _glow(canvas, Offset(w * 0.92, h * 0.14), w * 0.72, glowColors[1 % glowColors.length].withValues(alpha: alpha * 0.85));
    _glow(canvas, Offset(w * 0.82, h * 0.66), w * 0.80, glowColors[2 % glowColors.length].withValues(alpha: alpha * 0.9));
    _glow(canvas, Offset(w * 0.16, h * 0.92), w * 0.84, glowColors[0].withValues(alpha: alpha * 0.8));
    if (group == ThemeGroup.orbit) {
      _glow(canvas, Offset(w * 0.98, h * 0.02), w * 0.70, AppColors.orbitCyan.withValues(alpha: isDark ? 0.26 : 0.16));
      _glow(canvas, Offset(w * 0.92, h * 0.70), w * 0.78, AppColors.orbitMagenta.withValues(alpha: isDark ? 0.22 : 0.15));
      _glow(canvas, Offset(w * 0.62, h * 0.96), w * 0.72, AppColors.orbitViolet.withValues(alpha: isDark ? 0.22 : 0.13));
    }

    // Starfield: orbit only.
    if (group == ThemeGroup.orbit) {
      final globalAlphaScale = isDark ? 1.0 : 0.5;
      for (final s in stars) {
        final twinkle = 0.5 + 0.5 * math.sin(t * s.speed + s.phase);
        final a = (s.baseAlpha * (0.35 + 0.65 * twinkle) * globalAlphaScale).clamp(0.0, 1.0);
        final center = Offset(s.x * w, s.y * h);
        if (s.isSparkle) {
          _drawSparkle(canvas, center, s.radius * (0.8 + 0.4 * twinkle), s.color, a);
        } else {
          canvas.drawCircle(center, s.radius, Paint()..color = s.color.withValues(alpha: a));
        }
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
      old.t != t || old.isDark != isDark || old.baseColor != baseColor || old.group != group;
}
