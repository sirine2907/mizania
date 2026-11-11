import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/features/home/domain/entities/home_overview.dart';
import 'package:mizania/features/home/domain/usecases/get_home_overview.dart';
import 'package:mizania/features/home/presentation/bloc/home_bloc.dart';
import 'package:mocktail/mocktail.dart';

class MockGetHomeOverview extends Mock implements GetHomeOverview {}

void main() {
  final today = DateTime(2025, 10, 30, 18);
  final overview = HomeOverview(
    userName: 'Yasmine',
    today: today,
    monthlyIncome: 1800000,
    spentThisMonth: 554500,
    nextPayday: DateTime(2025, 11, 11),
    quickCategories: const [],
    todayTransactions: const [],
  );

  late MockGetHomeOverview getHomeOverview;

  setUpAll(() {
    registerFallbackValue(DateTime(2000));
  });

  setUp(() {
    getHomeOverview = MockGetHomeOverview();
  });

  test('starts in HomeInitial', () {
    final bloc = HomeBloc(getHomeOverview: getHomeOverview);
    expect(bloc.state, const HomeInitial());
    bloc.close();
  });

  blocTest<HomeBloc, HomeState>(
    'loads the overview for the clock date',
    setUp: () {
      when(() => getHomeOverview(any())).thenAnswer((_) async => overview);
    },
    build: () => HomeBloc(getHomeOverview: getHomeOverview, clock: () => today),
    act: (bloc) => bloc.add(const HomeStarted()),
    expect: () => [const HomeLoading(), HomeLoaded(overview)],
    verify: (_) => verify(() => getHomeOverview(today)).called(1),
  );

  blocTest<HomeBloc, HomeState>(
    'shows an error when loading fails',
    setUp: () {
      when(() => getHomeOverview(any())).thenThrow(Exception('disk full'));
    },
    build: () => HomeBloc(getHomeOverview: getHomeOverview, clock: () => today),
    act: (bloc) => bloc.add(const HomeStarted()),
    expect: () => [
      const HomeLoading(),
      const HomeError("Couldn't load your month. Try again."),
    ],
  );
}
