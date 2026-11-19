import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/features/home/domain/entities/home_overview.dart';
import 'package:mizania/features/home/domain/usecases/watch_home_overview.dart';
import 'package:mizania/features/home/presentation/bloc/home_bloc.dart';
import 'package:mizania/features/transactions/domain/entities/category.dart';
import 'package:mizania/features/transactions/domain/entities/transaction.dart';
import 'package:mizania/features/transactions/domain/usecases/delete_transaction.dart';
import 'package:mocktail/mocktail.dart';

class MockWatchHomeOverview extends Mock implements WatchHomeOverview {}

class MockDeleteTransaction extends Mock implements DeleteTransaction {}

class MockRestoreTransaction extends Mock implements RestoreTransaction {}

void main() {
  final today = DateTime(2025, 10, 30, 18);
  const cafe = Category(
    id: 'cafe',
    name: 'Café',
    emoji: '☕',
    tone: CategoryTone.coral,
  );
  final coffee = Transaction(
    id: 7,
    title: 'Café Mestiri',
    category: cafe,
    amount: -2500,
    date: DateTime(2025, 10, 30, 9, 24),
  );
  final overview = HomeOverview(
    userName: 'Yasmine',
    today: today,
    monthlyIncome: 1800000,
    spentThisMonth: 554500,
    nextPayday: DateTime(2025, 11, 11),
    quickCategories: const [cafe],
    todayTransactions: [coffee],
  );

  late MockWatchHomeOverview watchHomeOverview;
  late MockDeleteTransaction deleteTransaction;
  late MockRestoreTransaction restoreTransaction;

  setUpAll(() {
    registerFallbackValue(DateTime(2000));
    registerFallbackValue(coffee);
  });

  setUp(() {
    watchHomeOverview = MockWatchHomeOverview();
    deleteTransaction = MockDeleteTransaction();
    restoreTransaction = MockRestoreTransaction();
    when(() => deleteTransaction(any())).thenAnswer((_) async {});
    when(() => restoreTransaction(any())).thenAnswer((_) async {});
  });

  HomeBloc buildBloc() {
    return HomeBloc(
      watchHomeOverview: watchHomeOverview,
      deleteTransaction: deleteTransaction,
      restoreTransaction: restoreTransaction,
      clock: () => today,
    );
  }

  test('starts in HomeInitial', () {
    final bloc = buildBloc();
    expect(bloc.state, const HomeInitial());
    bloc.close();
  });

  blocTest<HomeBloc, HomeState>(
    'loads the overview for the clock date',
    setUp: () {
      when(
        () => watchHomeOverview(any()),
      ).thenAnswer((_) => Stream.value(overview));
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const HomeStarted()),
    expect: () => [const HomeLoading(), HomeLoaded(overview)],
    verify: (_) => verify(() => watchHomeOverview(today)).called(1),
  );

  blocTest<HomeBloc, HomeState>(
    'shows an error when the stream fails',
    setUp: () {
      when(
        () => watchHomeOverview(any()),
      ).thenAnswer((_) => Stream.error(Exception('disk full')));
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const HomeStarted()),
    expect: () => [
      const HomeLoading(),
      const HomeError("Couldn't load your month. Try again."),
    ],
  );

  blocTest<HomeBloc, HomeState>(
    'hides a deleted row right away, then deletes it',
    build: buildBloc,
    seed: () => HomeLoaded(overview),
    act: (bloc) => bloc.add(HomeTransactionDeleted(coffee)),
    expect: () => [HomeLoaded(overview.withoutTransaction(coffee))],
    verify: (_) => verify(() => deleteTransaction(7)).called(1),
  );

  blocTest<HomeBloc, HomeState>(
    'undo puts the transaction back',
    build: buildBloc,
    act: (bloc) => bloc.add(HomeTransactionRestored(coffee)),
    verify: (_) => verify(() => restoreTransaction(coffee)).called(1),
  );
}
