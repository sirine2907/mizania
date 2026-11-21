// Renders "All of this month" with the Figma Home data.
//
// Update the image with:
//   flutter test test/screenshots --update-goldens
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:mizania/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:mizania/features/profile/domain/usecases/watch_profile.dart';
import 'package:mizania/features/transactions/data/datasources/transaction_local_data_source.dart';
import 'package:mizania/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:mizania/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:mizania/features/transactions/domain/usecases/watch_transactions.dart';
import 'package:mizania/features/transactions/presentation/history/history_cubit.dart';
import 'package:mizania/features/transactions/presentation/history/history_page.dart';

import '../helpers/figma_seed.dart';
import '../helpers/test_database.dart';
import 'screenshot_helpers.dart';

void main() {
  setUpAll(loadScreenshotFonts);

  testWidgets('history screen', (tester) async {
    useFigmaPhoneSize(tester);

    final db = createTestDatabase();
    await tester.runAsync(() => seedFigmaHome(db));
    final transactions = TransactionRepositoryImpl(
      TransactionLocalDataSourceImpl(db),
    );
    final cubit = HistoryCubit(
      watchProfile: WatchProfile(
        ProfileRepositoryImpl(ProfileLocalDataSourceImpl(db)),
      ),
      watchTransactions: WatchTransactions(transactions),
      deleteTransaction: DeleteTransaction(transactions),
      restoreTransaction: RestoreTransaction(transactions),
      clock: () => figmaToday,
    );
    await tester.runAsync(cubit.start);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: screenshotTheme(),
        home: BlocProvider(create: (_) => cubit, child: const HistoryView()),
      ),
    );
    await pumpUntilFound(tester, find.text('Marché Central'));

    await expectLater(
      find.byType(HistoryView),
      matchesGoldenFile('goldens/history.png'),
    );

    await closeAfterTest(tester, db);
  });
}
