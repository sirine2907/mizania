import 'package:equatable/equatable.dart';

import '../../../transactions/domain/entities/category.dart';

/// How long one bar of the chart is.
enum StatsRange { week, month, year }

/// Money spent in one category during a period.
class CategoryShare extends Equatable {
  final Category category;

  /// Millimes, positive.
  final int amount;

  const CategoryShare({required this.category, required this.amount});

  @override
  List<Object?> get props => [category, amount];
}

/// What was spent during one bar of the chart: a week, a pay month or a
/// year, from [start] (included) to [end] (excluded).
class SpendingPeriod extends Equatable {
  final DateTime start;
  final DateTime end;

  /// Millimes, positive. Expenses only, income doesn't count.
  final int total;

  /// Biggest first.
  final List<CategoryShare> byCategory;

  const SpendingPeriod({
    required this.start,
    required this.end,
    required this.total,
    required this.byCategory,
  });

  @override
  List<Object?> get props => [start, end, total, byCategory];
}

/// The chart: [periods] oldest first, the last one is the current period.
class StatsOverview extends Equatable {
  final StatsRange range;
  final List<SpendingPeriod> periods;

  const StatsOverview({required this.range, required this.periods});

  /// Bars shown on the chart, like May to Oct in Figma.
  static const int barCount = 6;

  /// Change from [previous] to [current] in %, null when there's nothing
  /// to compare with. -8 means 8% less.
  static int? changePercent(SpendingPeriod current, SpendingPeriod? previous) {
    if (previous == null || previous.total == 0) return null;
    return ((current.total - previous.total) * 100 / previous.total).round();
  }

  @override
  List<Object?> get props => [range, periods];
}
