import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/theme/app_typography.dart';
import '../../data/platform/platform_bootstrap.dart';
import '../controllers/home_controller.dart';
import '../navigation/app_router.dart';
import '../providers.dart';

/// Single cosmic landing page — IDENTICAL for all 9 themes: deep space black,
/// slowly rotating orbiter tracks and shooting stars (never theme colors).
///
/// Two-gate flow:
///  • Permission NOT granted yet -> FAST intro (~1.3 s) as Pintu 1, then the
///    Permission Gate (Pintu 2). The scan only starts after the user allows access.
///  • Permission already granted -> the landing doubles as an ACTIVE DATA PRE-LOADER:
///    `initPlatformServices` (audio_service + home_widget) and the full media scan
///    (new songs, SQLite sync, ID3 metadata + lyrics) run behind the animation.
///    Home opens only when BOTH the choreography and the data are ready, so the
///    library list is already in memory with zero delay.
class LandingScreen extends ConsumerStatefulWidget {
  const LandingScreen({super.key});

  @override
  ConsumerState<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends ConsumerState<LandingScreen> with TickerProviderStateMixin {
  // Fixed brand copy — NEVER translated, in all 5 languages.
  static const String _slogan = 'Hear Music, Enjoy Your Day';
  static const Color _mint = Color(0xFF6FFFC4);
  static const Color _space = Color(0xFF04060B);

  static const double _logoSize = 88;
  static const double _gap = 16;
  static const double _wordGap = 10;

  /// Choreography controller. Fast mode = 1300 ms; pre-loader mode re-times it to 2400 ms.
  late final AnimationController _intro =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));

  /// Continuous background controller (orbit rotation + twinkle + shooting stars).
  late final AnimationController _cosmos =
      AnimationController(vsync: this, duration: const Duration(seconds: 12))..repeat();

  late final List<_Dot> _stars = _makeStars();
  late final List<_Shooter> _shooters = _makeShooters();

  @override
  void initState() {
    super.initState();
    _intro.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    bool granted = false;
    try {
      granted = await Permission.audio.isGranted || await Permission.storage.isGranted;
    } catch (_) {
      granted = false;
    }
    if (!mounted) return;

    if (!granted) {
      // Pintu 1 (fast, ~1.3 s) -> Pintu 2 (permission gate). No scan, no services yet.
      await _intro.forward();
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(Routes.gate, (_) => false);
      return;
    }

    // Pre-loader mode: finish the logo/text choreography AND preload all data behind it.
    _intro.duration = const Duration(milliseconds: 2400);
    _intro.reset();
    final Future<void> anim = _intro.forward().then<void>((_) {});
    final Future<void> data = Future.wait<void>([
      initPlatformServices(ref.read(audioHandlerProvider)),
      // Full scan: new songs from storage, SQLite upsert (playCount preserved),
      // ID3 metadata and .lrc/.txt lyrics import. Marks _scannedOnce so Home will
      // NOT re-scan on its first frame.
      ref
          .read(homeControllerProvider.notifier)
          .ensureInitialScan()
          .timeout(const Duration(seconds: 15), onTimeout: () {}),
    ]);
    await Future.wait<void>([anim, data]);
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(Routes.home, (_) => false);
  }

  @override
  void dispose() {
    _intro.dispose();
    _cosmos.dispose();
    super.dispose();
  }

  double _measure(String text, TextStyle style) {
    final tp = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr);
    tp.layout();
    return tp.width;
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = AppTypography.brandWordmark(fontSize: 32).copyWith(color: Colors.white);
    final sloganStyle = const TextStyle(
      fontFamily: 'Outfit',
      fontSize: 14.5,
      fontWeight: FontWeight.w500,
      fontStyle: FontStyle.italic,
      color: _mint,
    );
    final titleW = _measure('Music', titleStyle) + _wordGap + _measure('Orbit', titleStyle);
    final textW = math.max(titleW, _measure(_slogan, sloganStyle));
    // Horizontal distance between the row's natural logo slot and screen center:
    // shifting the row right by this amount parks the logo dead-center during stage 1.
    final slideShift = (_gap + textW) / 2;

    return Scaffold(
      backgroundColor: _space,
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _cosmos,
              builder: (context, _) => CustomPaint(
                painter: _CosmicPainter(t: _cosmos.value * 12, stars: _stars, shooters: _shooters),
              ),
            ),
          ),
          Center(
            child: AnimatedBuilder(
              animation: _intro,
              builder: (context, _) {
                // Stage 1: logo fades+scales in at center, then slides left.
                final logoT = const Interval(0.0, 0.30, curve: Curves.easeOut).transform(_intro.value);
                final slideT = const Interval(0.30, 0.52, curve: Curves.easeInOutCubic).transform(_intro.value);
                // Stage 2: words appear one after another, then the mint slogan.
                final musicT = const Interval(0.52, 0.72, curve: Curves.easeOut).transform(_intro.value);
                final orbitT = const Interval(0.66, 0.86, curve: Curves.easeOut).transform(_intro.value);
                final sloganT = const Interval(0.82, 1.00, curve: Curves.easeOut).transform(_intro.value);

                return Transform.translate(
                  offset: Offset(slideShift * (1 - slideT), 0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Opacity(
                        opacity: logoT,
                        child: Transform.scale(
                          scale: 0.72 + 0.28 * logoT,
                          child: Container(
                            width: _logoSize,
                            height: _logoSize,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
                              boxShadow: const [
                                BoxShadow(color: Color(0x4426E6A8), blurRadius: 30, spreadRadius: 2),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.asset('assets/app_logo.png', fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    Container(color: const Color(0xFF101623))),
                          ),
                        ),
                      ),
                      const SizedBox(width: _gap),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _rise(musicT, Text('Music', style: titleStyle)),
                              const SizedBox(width: _wordGap),
                              _rise(orbitT, Text('Orbit', style: titleStyle)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          _rise(sloganT, Text(_slogan, style: sloganStyle), dy: 8),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static Widget _rise(double t, Widget child, {double dy = 12}) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * dy), child: child),
      );
}

/// Deterministic twinkling star dot (normalized position).
class _Dot {
  const _Dot(this.x, this.y, this.r, this.base, this.phase, this.speed);
  final double x, y, r, base, phase, speed;
}

/// Periodic shooting star: streaks along [angle] every [period] seconds.
class _Shooter {
  const _Shooter({
    required this.sx,
    required this.sy,
    required this.angle,
    required this.lenFrac,
    required this.period,
    required this.offset,
  });
  final double sx, sy, angle, lenFrac, period, offset;
}

class _CosmicPainter extends CustomPainter {
  _CosmicPainter({required this.t, required this.stars, required this.shooters});

  final double t; // seconds since start (loops with the cosmos controller)
  final List<_Dot> stars;
  final List<_Shooter> shooters;

  // rx, ryRatio, tiltPhase, dotSpeed
  static const List<(double, double, double, double)> _rings = [
    (150.0, 0.36, 0.35, 1.4),
    (215.0, 0.33, 1.90, -1.0),
    (285.0, 0.38, 3.40, 0.7),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF04060B));

    // Starfield with per-star twinkle.
    final sp = Paint();
    for (final s in stars) {
      final tw = 0.55 + 0.45 * math.sin(t * s.speed + s.phase);
      sp.color = Colors.white.withValues(alpha: (s.base * tw).clamp(0.05, 1.0));
      canvas.drawCircle(Offset(s.x * size.width, s.y * size.height), s.r, sp);
    }

    // Orbiter tracks: slowly rotating tilted ellipses with a glowing dot on each.
    final center = Offset(size.width / 2, size.height / 2);
    final scale = math.min(1.0, size.width / 420);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = Colors.white.withValues(alpha: 0.10);
    for (final r in _rings) {
      final rx = r.$1 * scale;
      final ry = rx * r.$2;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(r.$3 + t * 0.05);
      canvas.drawOval(Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2), ringPaint);
      final th = t * r.$4 + r.$3 * 2;
      final dot = Offset(rx * math.cos(th), ry * math.sin(th));
      canvas.drawCircle(dot, 7, Paint()..color = const Color(0x336FFFC4));
      canvas.drawCircle(dot, 2.4, Paint()..color = Colors.white.withValues(alpha: 0.9));
      canvas.restore();
    }

    // Shooting stars: a brief diagonal streak with a fading gradient tail.
    const window = 1.1;
    for (final sh in shooters) {
      final cyc = (t + sh.offset) % sh.period;
      if (cyc > window) continue;
      final prog = cyc / window;
      final ease = Curves.easeInQuad.transform(prog);
      final dir = Offset(math.cos(sh.angle), math.sin(sh.angle));
      final len = sh.lenFrac * size.width;
      final head = Offset(sh.sx * size.width, sh.sy * size.height) + dir * len * ease;
      final tail = head - dir * (len * 0.22);
      final fade = math.sin(math.pi * prog);
      final streak = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.linear(tail, head, [
          Colors.white.withValues(alpha: 0.0),
          Colors.white.withValues(alpha: 0.9 * fade),
        ]);
      canvas.drawLine(tail, head, streak);
      canvas.drawCircle(head, 1.8, Paint()..color = Colors.white.withValues(alpha: fade));
    }
  }

  @override
  bool shouldRepaint(_CosmicPainter oldDelegate) => true;
}

List<_Dot> _makeStars() {
  final rnd = math.Random(42);
  return List.generate(
    110,
    (_) => _Dot(
      rnd.nextDouble(),
      rnd.nextDouble(),
      0.5 + rnd.nextDouble() * 1.4,
      0.25 + rnd.nextDouble() * 0.65,
      rnd.nextDouble() * math.pi * 2,
      0.6 + rnd.nextDouble() * 1.8,
    ),
  );
}

List<_Shooter> _makeShooters() {
  final rnd = math.Random(7);
  return List.generate(
    3,
    (i) => _Shooter(
      sx: 0.25 + rnd.nextDouble() * 0.70,
      sy: 0.04 + rnd.nextDouble() * 0.25,
      angle: math.pi * (0.66 + rnd.nextDouble() * 0.16),
      lenFrac: 0.30 + rnd.nextDouble() * 0.22,
      period: 4.6 + i * 2.3 + rnd.nextDouble(),
      offset: rnd.nextDouble() * 5.0,
    ),
  );
}
