import 'dart:math' as math;

import 'package:flutter/material.dart';

/// "Ring" from the Savings goals frame: a round track with the progress
/// drawn on top, starting at 12 o'clock, and anything in the middle.
class ProgressRing extends StatelessWidget {
  /// Between 0 and 1.
  final double value;
  final Color trackColor;
  final Color fillColor;
  final double size;
  final double strokeWidth;
  final Widget? child;

  const ProgressRing({
    super.key,
    required this.value,
    required this.trackColor,
    required this.fillColor,
    this.size = 84,
    this.strokeWidth = 8,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(
          value: value.clamp(0.0, 1.0),
          trackColor: trackColor,
          fillColor: fillColor,
          strokeWidth: strokeWidth,
        ),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double value;
  final Color trackColor;
  final Color fillColor;
  final double strokeWidth;

  _RingPainter({
    required this.value,
    required this.trackColor,
    required this.fillColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (size.shortestSide - strokeWidth) / 2,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    paint.color = trackColor;
    canvas.drawArc(rect, 0, 2 * math.pi, false, paint);

    if (value > 0) {
      paint.color = fillColor;
      canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * value, false, paint);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) {
    return old.value != value ||
        old.fillColor != fillColor ||
        old.trackColor != trackColor;
  }
}
