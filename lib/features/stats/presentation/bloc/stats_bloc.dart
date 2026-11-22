import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/spending_period.dart';
import '../../domain/usecases/watch_stats.dart';

sealed class StatsEvent {
  const StatsEvent();
}

/// When the tab opens, when the app comes back to the front, and when the
/// range changes.
class StatsStarted extends StatsEvent {
  final StatsRange range;

  const StatsStarted([this.range = StatsRange.month]);
}

/// A bar of the chart was tapped.
class StatsPeriodSelected extends StatsEvent {
  /// Index in [StatsOverview.periods].
  final int index;

  const StatsPeriodSelected(this.index);
}

sealed class StatsState extends Equatable {
  const StatsState();

  @override
  List<Object?> get props => [];
}

class StatsLoading extends StatsState {
  final StatsRange range;

  const StatsLoading(this.range);

  @override
  List<Object?> get props => [range];
}

class StatsLoaded extends StatsState {
  final StatsOverview overview;

  /// Index in [StatsOverview.periods] of the bar being looked at. The
  /// current period (the last one) until a bar is tapped.
  final int selected;

  const StatsLoaded(this.overview, this.selected);

  StatsRange get range => overview.range;

  SpendingPeriod get selectedPeriod => overview.periods[selected];

  /// The period just before the selected one, to compare with.
  SpendingPeriod? get previousPeriod {
    return selected > 0 ? overview.periods[selected - 1] : null;
  }

  @override
  List<Object?> get props => [overview, selected];
}

class StatsError extends StatsState {
  final StatsRange range;

  const StatsError(this.range);

  @override
  List<Object?> get props => [range];
}

class StatsBloc extends Bloc<StatsEvent, StatsState> {
  final WatchStats watchStats;
  final DateTime Function() clock;

  StatsBloc({required this.watchStats, DateTime Function()? clock})
    : clock = clock ?? DateTime.now,
      super(const StatsLoading(StatsRange.month)) {
    on<StatsStarted>(_onStarted, transformer: restartable());
    on<StatsPeriodSelected>(_onSelected);
  }

  StatsRange get range {
    final current = state;
    return switch (current) {
      StatsLoading() => current.range,
      StatsLoaded() => current.range,
      StatsError() => current.range,
    };
  }

  Future<void> _onStarted(StatsStarted event, Emitter<StatsState> emit) async {
    final sameRange = state is StatsLoaded && range == event.range;
    if (!sameRange) emit(StatsLoading(event.range));

    await emit.forEach<StatsOverview>(
      watchStats(event.range, clock()),
      onData: (overview) {
        // Keep the tapped bar when the data changes, not when the range does
        final current = state;
        final keep = current is StatsLoaded && current.range == event.range;
        final selected = keep ? current.selected : overview.periods.length - 1;
        return StatsLoaded(overview, selected);
      },
      onError: (_, _) => StatsError(event.range),
    );
  }

  void _onSelected(StatsPeriodSelected event, Emitter<StatsState> emit) {
    final current = state;
    if (current is! StatsLoaded) return;
    if (event.index < 0 || event.index >= current.overview.periods.length) {
      return;
    }
    emit(StatsLoaded(current.overview, event.index));
  }
}
