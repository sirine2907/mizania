import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/transactions/data/datasources/transaction_local_data_source.dart';
import 'package:mizania/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:mizania/features/transactions/domain/entities/transaction.dart';
import 'package:mizania/features/transactions/domain/usecases/add_transaction.dart';
import 'package:mizania/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:mizania/features/transactions/domain/usecases/get_categories.dart';
import 'package:mizania/features/transactions/domain/usecases/update_transaction.dart';
import 'package:mizania/features/transactions/presentation/quick_add/cubit/quick_add_cubit.dart';

/// A real QuickAddCubit on top of [db], with a fixed "now".
QuickAddCubit buildQuickAddCubit(
  AppDatabase db,
  DateTime now, {
  String? categoryId,
  Transaction? editing,
}) {
  final transactions = TransactionRepositoryImpl(
    TransactionLocalDataSourceImpl(db),
  );
  return QuickAddCubit(
    getCategories: GetCategories(transactions),
    addTransaction: AddTransaction(transactions),
    updateTransaction: UpdateTransaction(transactions),
    deleteTransaction: DeleteTransaction(transactions),
    initialCategoryId: categoryId,
    editing: editing,
    clock: () => now,
  );
}
