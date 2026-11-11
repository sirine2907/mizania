import 'package:flutter/material.dart';

/// "Progress Bar" component from Figma: a 10px rounded track with a fill.
class ProgressBar extends StatelessWidget {
  /// Between 0 and 1.
  final double value;
  final Color trackColor;
  final Color fillColor;
  final double height;

  const ProgressBar({
    super.key,
    required this.value,
    required this.trackColor,
    required this.fillColor,
    this.height = 10,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height / 2);

    return ClipRRect(
      borderRadius: radius,
      child: Container(
        height: height,
        color: trackColor,
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: value.clamp(0.0, 1.0),
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(color: fillColor, borderRadius: radius),
          ),
        ),
      ),
    );
  }
}
