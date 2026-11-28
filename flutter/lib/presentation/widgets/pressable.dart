import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

/// Port of `Pressable.kt` (`pressableSpring`): scales down while pressed and springs
/// back on release, giving the whole app one tactile signature.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    required this.onTap,
    this.pressedScale = 0.96,
    this.behavior = HitTestBehavior.deferToChild,
  });

  final Widget child;
  final VoidCallback onTap;
  final double pressedScale;
  final HitTestBehavior behavior;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    lowerBound: 0.8,
    upperBound: 1.0,
    value: 1.0,
    duration: const Duration(milliseconds: 160),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _press() {
    _controller.animateWith(SpringSimulation(
      SpringDescription.withDampingRatio(mass: 1, stiffness: 380, ratio: 0.55),
      _controller.value,
      widget.pressedScale,
      0,
    ));
  }

  void _release() {
    _controller.animateWith(SpringSimulation(
      SpringDescription.withDampingRatio(mass: 1, stiffness: 380, ratio: 0.55),
      _controller.value,
      1.0,
      0,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: widget.behavior,
      onTapDown: (_) => _press(),
      onTapCancel: _release,
      onTapUp: (_) {
        _release();
        widget.onTap();
      },
      child: ScaleTransition(scale: _controller, child: widget.child),
    );
  }
}
