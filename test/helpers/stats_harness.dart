import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:mizania/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:mizania/features/stats/domain/usecases/watch_stats.dart';
import 'package:mizania/features/stats/presentation/bloc/stats_bloc.dart';
import 'package:mizania/features/transactions/data/datasources/transaction_local_data_source.dart';
import 'package:mizania/features/transactions/data/repositories/transaction_repository_impl.dart';

import 'figma_seed.dart';

/// A real StatsBloc on top of [db], on the Figma "now".
StatsBloc buildStatsBloc(AppDatabase db) {
  return StatsBloc(
    watchStats: WatchStats(
      profiles: ProfileRepositoryImpl(ProfileLocalDataSourceImpl(db)),
      transactions: TransactionRepositoryImpl(
        TransactionLocalDataSourceImpl(db),
      ),
    ),
    clock: () => figmaToday,
  );
}
