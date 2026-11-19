import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/home/domain/usecases/watch_home_overview.dart';
import 'package:mizania/features/home/presentation/bloc/home_bloc.dart';
import 'package:mizania/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:mizania/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:mizania/features/transactions/data/datasources/transaction_local_data_source.dart';
import 'package:mizania/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:mizania/features/transactions/domain/usecases/delete_transaction.dart';

/// A real HomeBloc on top of [db], with a fixed "now".
HomeBloc buildHomeBloc(AppDatabase db, DateTime now) {
  final transactions = TransactionRepositoryImpl(
    TransactionLocalDataSourceImpl(db),
  );
  return HomeBloc(
    watchHomeOverview: WatchHomeOverview(
      profiles: ProfileRepositoryImpl(ProfileLocalDataSourceImpl(db)),
      transactions: transactions,
    ),
    deleteTransaction: DeleteTransaction(transactions),
    restoreTransaction: RestoreTransaction(transactions),
    clock: () => now,
  );
}
