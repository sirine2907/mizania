import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/spending_period.dart';

/// One bar per period, the tallest at 110px like Jul in Figma. The selected
/// bar is violet, the others lavender. Tap a bar to look at that period.
class SpendingBarChart extends StatelessWidget {
  final List<int> totals;
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  const SpendingBarChart({
    super.key,
    required this.totals,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  static const double maxBarHeight = 110;

  @override
  Widget build(BuildContext context) {
    final highest = totals.fold(0, math.max);

    return SizedBox(
      height: maxBarHeight + 6 + 16,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < totals.length; i++)
            Semantics(
              button: true,
              selected: i == selected,
              label: labels[i],
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelected(i),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                      width: 30,
                      height: _barHeight(totals[i], highest),
                      decoration: BoxDecoration(
                        color: i == selected
                            ? AppColors.violet
                            : AppColors.surface2,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      labels[i],
                      style: AppTextStyles.captionMedium.copyWith(
                        color: i == selected ? AppColors.ink : AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Empty periods still get a small stub so the bar can be tapped.
  double _barHeight(int total, int highest) {
    if (highest == 0 || total == 0) return 4;
    return math.max(8, maxBarHeight * total / highest);
  }
}

/// A slice of the donut and its legend line.
class DonutSlice {
  final String label;
  final int amount;
  final Color color;

  const DonutSlice({
    required this.label,
    required this.amount,
    required this.color,
  });
}

/// Colors given by rank, so two slices next to each other never match.
const List<Color> donutColors = [
  AppColors.violet,
  AppColors.coral,
  AppColors.mint,
  AppColors.sky,
  AppColors.yellow,
];

/// The 4 biggest categories, then everything else as "Other". When there
/// are exactly 5 categories the 5th keeps its own name.
List<DonutSlice> donutSlicesFor(List<CategoryShare> shares) {
  final slices = <DonutSlice>[];
  final showAll = shares.length <= donutColors.length;
  final named = showAll ? shares.length : donutColors.length - 1;

  for (var i = 0; i < named; i++) {
    slices.add(
      DonutSlice(
        label: shares[i].category.name,
        amount: shares[i].amount,
        color: donutColors[i],
      ),
    );
  }

  if (!showAll) {
    var rest = 0;
    for (final share in shares.skip(named)) {
      rest += share.amount;
    }
    slices.add(
      DonutSlice(label: 'Other', amount: rest, color: AppColors.muted),
    );
  }
  return slices;
}

/// "Where it went": the donut and its legend with percentages.
class CategoryDonut extends StatelessWidget {
  final List<DonutSlice> slices;

  const CategoryDonut({super.key, required this.slices});

  @override
  Widget build(BuildContext context) {
    final total = slices.fold(0, (sum, slice) => sum + slice.amount);

    if (total == 0) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          'Nothing spent in this period.',
          style: AppTextStyles.bodyRegular.copyWith(color: AppColors.muted),
        ),
      );
    }

    return Row(
      children: [
        SizedBox(
          width: 120,
          height: 120,
          child: CustomPaint(painter: _DonutPainter(slices, total)),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            children: [
              for (var i = 0; i < slices.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                _LegendRow(
                  slice: slices[i],
                  percent: (slices[i].amount * 100 / total).round(),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  final DonutSlice slice;
  final int percent;

  const _LegendRow({required this.slice, required this.percent});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: slice.color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            slice.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.ink),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$percent%',
          style: AppTextStyles.labelSemiBold.copyWith(color: AppColors.ink),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<DonutSlice> slices;
  final int total;

  _DonutPainter(this.slices, this.total);

  static const double strokeWidth = 22;

  /// Small white gap between slices, in radians.
  static const double gap = 0.04;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (size.shortestSide - strokeWidth) / 2,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    // Starts at 12 o'clock and goes clockwise
    var start = -math.pi / 2;
    for (final slice in slices) {
      final sweep = 2 * math.pi * slice.amount / total;
      if (sweep <= 0) continue;
      final drawn = slices.length > 1 ? math.max(0.0, sweep - gap) : sweep;
      paint.color = slice.color;
      canvas.drawArc(rect, start, drawn, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) {
    return old.total != total || old.slices != slices;
  }
}
