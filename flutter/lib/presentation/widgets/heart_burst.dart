import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Port of `HeartBurst` (MainPlayerScreen) — a one-shot floating-hearts particle burst
/// anchored above the favorite button. Replays whenever [trigger] increments. Drawn
/// OUTSIDE its 44dp box so it never reserves height / shifts the layout.
class HeartBurst extends StatefulWidget {
  const HeartBurst({super.key, required this.trigger});
  final int trigger;

  @override
  State<HeartBurst> createState() => _HeartBurstState();
}

class _HeartBurstState extends State<HeartBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..forward(from: 0);
  late List<_HeartSpec> _hearts;

  @override
  void initState() {
    super.initState();
    _hearts = _make(widget.trigger);
  }

  @override
  void didUpdateWidget(covariant HeartBurst old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger) {
      _hearts = _make(widget.trigger);
      _controller.forward(from: 0);
    }
  }

  List<_HeartSpec> _make(int seed) {
    final rnd = math.Random(seed * 31 + 7);
    return List.generate(12, (_) {
      return _HeartSpec(
        driftX: rnd.nextDouble() * 2 - 1,
        rise: 90 + rnd.nextDouble() * 80,
        size: 14 + rnd.nextDouble() * 12,
        delay: rnd.nextDouble() * 150,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.trigger <= 0) return const SizedBox(width: 44, height: 44);
    const totalMs = 1100.0;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final elapsed = _controller.value * totalMs;
        return SizedBox(
          width: 44,
          height: 44,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              for (final h in _hearts)
                Builder(builder: (context) {
                  final local = ((elapsed - h.delay) / (totalMs - h.delay)).clamp(0.0, 1.0);
                  if (local <= 0) return const SizedBox.shrink();
                  final yDp = -local * h.rise;
                  final xDp = h.driftX * 22 * local;
                  return Positioned(
                    bottom: 0,
                    child: Transform.translate(
                      offset: Offset(xDp, yDp),
                      child: Transform.scale(
                        scale: 0.7 + 0.3 * local,
                        child: Opacity(
                          opacity: (1 - local).clamp(0.0, 1.0),
                          child: Icon(Icons.favorite, size: h.size, color: AppColors.favorite),
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}

class _HeartSpec {
  const _HeartSpec({required this.driftX, required this.rise, required this.size, required this.delay});
  final double driftX, rise, size, delay;
}
