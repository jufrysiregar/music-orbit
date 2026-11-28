import 'package:flutter/material.dart';

/// Port of `GlassCard.kt` — a frosted-glass surface (translucent fill + subtle gradient
/// stroke) that works on every API level. `glow` adds a soft radial primary halo.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    this.shape = const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(24))),
    this.contentPadding = 16,
    this.borderColor,
    this.glow = false,
    required this.child,
  });

  final ShapeBorder shape;
  final double contentPadding;
  final Color? borderColor;
  final bool glow;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    final glassFill = isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white.withValues(alpha: 0.65);
    final primaryTint = borderColor ?? scheme.primary;
    final tertiaryTint = borderColor ?? scheme.tertiary;

    return ClipRRect(
      borderRadius: _radius(shape),
      child: CustomPaint(
        painter: _GlassPainter(
          isDark: isDark,
          glassFill: glassFill,
          primaryTint: primaryTint,
          tertiaryTint: tertiaryTint,
          glow: glow,
          glowColor: scheme.primary,
          radius: _radius(shape),
        ),
        child: Padding(
          padding: EdgeInsets.all(contentPadding),
          child: child,
        ),
      ),
    );
  }

  static BorderRadius _radius(ShapeBorder shape) {
    if (shape is RoundedRectangleBorder) return shape.borderRadius as BorderRadius;
    return BorderRadius.circular(24);
  }
}

class _GlassPainter extends CustomPainter {
  _GlassPainter({
    required this.isDark,
    required this.glassFill,
    required this.primaryTint,
    required this.tertiaryTint,
    required this.glow,
    required this.glowColor,
    required this.radius,
  });

  final bool isDark;
  final Color glassFill;
  final Color primaryTint;
  final Color tertiaryTint;
  final bool glow;
  final Color glowColor;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndCorners(
      rect,
      topLeft: radius.topLeft,
      topRight: radius.topRight,
      bottomLeft: radius.bottomLeft,
      bottomRight: radius.bottomRight,
    );

    // sheen fill
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [glassFill.withValues(alpha: (glassFill.a + 0.05).clamp(0, 1)), glassFill],
        ).createShader(rect),
    );
    // diagonal sheen highlight
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white.withValues(alpha: 0.10), Colors.transparent],
        ).createShader(rect),
    );
    // smooth depth tint across the WHOLE card (no hard band -> no broken horizontal line)
    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            primaryTint.withValues(alpha: isDark ? 0.10 : 0.14),
          ],
          stops: const [0.55, 1.0],
        ).createShader(rect),
    );
    if (glow) {
      final center = Offset(size.width / 2, size.height / 2);
      canvas.drawCircle(
        center,
        size.longestSide,
        Paint()
          ..shader = RadialGradient(
            colors: [glowColor.withValues(alpha: 0.18), Colors.transparent],
          ).createShader(Rect.fromCircle(center: center, radius: size.longestSide)),
      );
    }
    canvas.restore();

    // gradient border stroke
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          primaryTint.withValues(alpha: 0.55),
          Colors.white.withValues(alpha: isDark ? 0.12 : 0.40),
          tertiaryTint.withValues(alpha: 0.45),
        ],
      ).createShader(rect);
    canvas.drawRRect(rrect, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _GlassPainter old) =>
      old.isDark != isDark || old.glow != glow || old.primaryTint != primaryTint || old.tertiaryTint != tertiaryTint;
}
