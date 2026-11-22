import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/budgets/data/datasources/budget_local_data_source.dart';
import 'package:mizania/features/budgets/data/repositories/budget_repository_impl.dart';
import 'package:mizania/features/budgets/domain/usecases/set_budget.dart';
import 'package:mizania/features/budgets/domain/usecases/watch_budgets.dart';
import 'package:mizania/features/budgets/presentation/bloc/budgets_bloc.dart';
import 'package:mizania/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:mizania/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:mizania/features/transactions/data/datasources/transaction_local_data_source.dart';
import 'package:mizania/features/transactions/data/repositories/transaction_repository_impl.dart';

WatchBudgets buildWatchBudgets(AppDatabase db) {
  return WatchBudgets(
    profiles: ProfileRepositoryImpl(ProfileLocalDataSourceImpl(db)),
    transactions: TransactionRepositoryImpl(TransactionLocalDataSourceImpl(db)),
    budgets: BudgetRepositoryImpl(BudgetLocalDataSourceImpl(db)),
  );
}

/// A real BudgetsBloc on top of [db], with a fixed "now".
BudgetsBloc buildBudgetsBloc(AppDatabase db, DateTime now) {
  final budgets = BudgetRepositoryImpl(BudgetLocalDataSourceImpl(db));
  return BudgetsBloc(
    watchBudgets: buildWatchBudgets(db),
    setBudget: SetBudget(budgets),
    removeBudget: RemoveBudget(budgets),
    clock: () => now,
  );
}
