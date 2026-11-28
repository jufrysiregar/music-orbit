import 'package:flutter/material.dart';

import '../../core/util/time_formatter.dart';

/// Port of `SeekBarSection.kt` — a custom-painted seek bar (gradient progress track,
/// a glowing thumb) supporting tap-to-seek and smooth horizontal drag scrubbing, with
/// current / total time labels underneath.
class SeekBarSection extends StatefulWidget {
  const SeekBarSection({
    super.key,
    required this.position,
    required this.duration,
    required this.onSeek,
  });

  final int position; // ms
  final int duration; // ms
  final ValueChanged<int> onSeek;

  @override
  State<SeekBarSection> createState() => _SeekBarSectionState();
}

class _SeekBarSectionState extends State<SeekBarSection> {
  bool _isDragging = false;
  double _dragValue = 0;

  double get _progress => widget.duration > 0 ? (widget.position / widget.duration).clamp(0.0, 1.0) : 0;

  @override
  void didUpdateWidget(covariant SeekBarSection old) {
    super.didUpdateWidget(old);
    if (!_isDragging) _dragValue = _progress;
  }

  void _handleDragStart(DragStartDetails d, BoxConstraints c) {
    setState(() {
      _isDragging = true;
      _dragValue = (d.localPosition.dx / c.maxWidth).clamp(0.0, 1.0);
    });
  }

  void _handleDragUpdate(DragUpdateDetails d, BoxConstraints c) {
    setState(() => _dragValue = (d.localPosition.dx / c.maxWidth).clamp(0.0, 1.0));
  }

  void _handleDragEnd(BoxConstraints c) {
    if (widget.duration > 0) widget.onSeek((_dragValue * widget.duration).round());
    setState(() => _isDragging = false);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final displayProgress = _isDragging ? _dragValue : _progress;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(builder: (context, constraints) {
          final width = constraints.maxWidth;
          return GestureDetector(
            onTapDown: (d) {
              if (widget.duration > 0) {
                final p = (d.localPosition.dx / width).clamp(0.0, 1.0);
                widget.onSeek((p * widget.duration).round());
              }
            },
            onHorizontalDragStart: (d) => _handleDragStart(d, constraints),
            onHorizontalDragUpdate: (d) => _handleDragUpdate(d, constraints),
            onHorizontalDragEnd: (_) => _handleDragEnd(constraints),
            onHorizontalDragCancel: () => setState(() => _isDragging = false),
            child: SizedBox(
              height: 28,
              width: width,
              child: CustomPaint(
                painter: _SeekPainter(
                  progress: displayProgress,
                  trackColor: scheme.surfaceVariant,
                  progressStart: scheme.primary,
                  progressEnd: scheme.tertiary,
                  thumbColor: scheme.primary,
                ),
              ),
            ),
          );
        }),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                formatDuration(_isDragging ? (_dragValue * widget.duration).round() : widget.position),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              Text(
                formatDuration(widget.duration),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SeekPainter extends CustomPainter {
  _SeekPainter({
    required this.progress,
    required this.trackColor,
    required this.progressStart,
    required this.progressEnd,
    required this.thumbColor,
  });

  final double progress;
  final Color trackColor;
  final Color progressStart;
  final Color progressEnd;
  final Color thumbColor;

  @override
  void paint(Canvas canvas, Size size) {
    const trackHeight = 7.0;
    const thumbRadius = 9.0;
    final centerY = size.height / 2;
    final trackStart = thumbRadius;
    final trackWidth = size.width - (thumbRadius * 2);

    // Background track
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(trackStart, centerY - trackHeight / 2, trackWidth, trackHeight),
        const Radius.circular(trackHeight / 2),
      ),
      Paint()..color = trackColor,
    );

    // Progress track (gradient)
    final progressWidth = (progress * trackWidth).clamp(0.0, trackWidth);
    if (progressWidth > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(trackStart, centerY - trackHeight / 2, progressWidth, trackHeight),
          const Radius.circular(trackHeight / 2),
        ),
        Paint()
          ..shader = LinearGradient(
            colors: [progressStart, progressEnd],
          ).createShader(Rect.fromLTWH(trackStart, 0, trackWidth, size.height)),
      );
    }

    // Thumb glow halo + thumb + inner highlight
    final thumbX = trackStart + progressWidth;
    final thumbCenter = Offset(thumbX, centerY);
    canvas.drawCircle(
      thumbCenter,
      thumbRadius * 2.6,
      Paint()
        ..shader = RadialGradient(
          colors: [thumbColor.withValues(alpha: 0.35), Colors.transparent],
        ).createShader(Rect.fromCircle(center: thumbCenter, radius: thumbRadius * 2.6)),
    );
    canvas.drawCircle(thumbCenter, thumbRadius, Paint()..color = thumbColor);
    canvas.drawCircle(thumbCenter, thumbRadius * 0.4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _SeekPainter old) => old.progress != progress;
}
