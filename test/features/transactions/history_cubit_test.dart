import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:mizania/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:mizania/features/profile/domain/usecases/watch_profile.dart';
import 'package:mizania/features/transactions/data/datasources/transaction_local_data_source.dart';
import 'package:mizania/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:mizania/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:mizania/features/transactions/domain/usecases/watch_transactions.dart';
import 'package:mizania/features/transactions/presentation/history/history_cubit.dart';

import '../../helpers/figma_seed.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = createTestDatabase();
    await seedFigmaHome(db);
  });

  tearDown(() => db.close());

  HistoryCubit buildCubit() {
    final transactions = TransactionRepositoryImpl(
      TransactionLocalDataSourceImpl(db),
    );
    return HistoryCubit(
      watchProfile: WatchProfile(
        ProfileRepositoryImpl(ProfileLocalDataSourceImpl(db)),
      ),
      watchTransactions: WatchTransactions(transactions),
      deleteTransaction: DeleteTransaction(transactions),
      restoreTransaction: RestoreTransaction(transactions),
      clock: () => figmaToday,
    );
  }

  Future<HistoryLoaded> next(HistoryCubit cubit) async {
    return await cubit.stream.firstWhere((s) => s is HistoryLoaded)
        as HistoryLoaded;
  }

  test('lists the whole pay month, newest first', () async {
    final cubit = buildCubit();
    final loaded = next(cubit);
    await cubit.start();
    final state = await loaded;

    // Yasmine is paid on the 11th: Oct 11 → Nov 11
    expect(state.period.start, DateTime(2025, 10, 11));
    expect(state.transactions, hasLength(14));
    expect(state.transactions.first.title, 'Marché Central');
    expect(state.transactions.last.title, 'Monoprix');
    expect(state.isCurrentMonth, isTrue);
    await cubit.close();
  });

  test('goes back one pay month and not past today', () async {
    final cubit = buildCubit();
    var loaded = next(cubit);
    await cubit.start();
    await loaded;

    loaded = next(cubit);
    await cubit.previousMonth();
    final previous = await loaded;
    expect(previous.period.start, DateTime(2025, 9, 11));
    expect(previous.transactions, isEmpty);

    loaded = next(cubit);
    await cubit.nextMonth();
    expect((await loaded).isCurrentMonth, isTrue);

    await cubit.nextMonth();
    expect((cubit.state as HistoryLoaded).isCurrentMonth, isTrue);
    await cubit.close();
  });
}
