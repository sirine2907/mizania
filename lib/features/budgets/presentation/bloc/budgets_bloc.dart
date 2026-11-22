import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/budget.dart';
import '../../domain/usecases/set_budget.dart';
import '../../domain/usecases/watch_budgets.dart';

sealed class BudgetsState extends Equatable {
  const BudgetsState();

  @override
  List<Object?> get props => [];
}

class BudgetsLoading extends BudgetsState {
  const BudgetsLoading();
}

class BudgetsLoaded extends BudgetsState {
  final BudgetsOverview overview;

  const BudgetsLoaded(this.overview);

  @override
  List<Object?> get props => [overview];
}

class BudgetsError extends BudgetsState {
  const BudgetsError();
}

sealed class BudgetsEvent {
  const BudgetsEvent();
}

/// Sent when the tab opens and when the app comes back to the front (a
/// new pay month may have started).
class BudgetsStarted extends BudgetsEvent {
  const BudgetsStarted();
}

class BudgetSaved extends BudgetsEvent {
  final String categoryId;

  /// Millimes.
  final int limit;

  const BudgetSaved(this.categoryId, this.limit);
}

class BudgetRemoved extends BudgetsEvent {
  final String categoryId;

  const BudgetRemoved(this.categoryId);
}

class BudgetsBloc extends Bloc<BudgetsEvent, BudgetsState> {
  final WatchBudgets watchBudgets;
  final SetBudget setBudget;
  final RemoveBudget removeBudget;
  final DateTime Function() clock;

  BudgetsBloc({
    required this.watchBudgets,
    required this.setBudget,
    required this.removeBudget,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now,
       super(const BudgetsLoading()) {
    on<BudgetsStarted>(_onStarted, transformer: restartable());
    on<BudgetSaved>((event, _) => setBudget(event.categoryId, event.limit));
    on<BudgetRemoved>((event, _) => removeBudget(event.categoryId));
  }

  Future<void> _onStarted(
    BudgetsStarted event,
    Emitter<BudgetsState> emit,
  ) async {
    await emit.forEach<BudgetsOverview>(
      watchBudgets(clock()),
      onData: BudgetsLoaded.new,
      onError: (_, _) => const BudgetsError(),
    );
  }
}
