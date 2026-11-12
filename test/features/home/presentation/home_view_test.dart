import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/theme/app_theme.dart';
import 'package:mizania/features/home/data/datasources/home_local_data_source.dart';
import 'package:mizania/features/home/data/repositories/home_repository_impl.dart';
import 'package:mizania/features/home/domain/usecases/get_home_overview.dart';
import 'package:mizania/features/home/presentation/bloc/home_bloc.dart';
import 'package:mizania/features/home/presentation/pages/home_page.dart';

void main() {
  HomeBloc buildBloc() {
    final repository = HomeRepositoryImpl(HomeLocalDataSourceImpl());
    return HomeBloc(
      getHomeOverview: GetHomeOverview(repository),
      clock: () => DateTime(2025, 10, 30, 18),
    );
  }

  Future<void> pumpHome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final bloc = buildBloc()..add(const HomeStarted());
    addTearDown(bloc.close);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: BlocProvider.value(value: bloc, child: const HomeView()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the month balance from the sample data', (tester) async {
    await pumpHome(tester);

    expect(find.text('Asslema, Yasmine 👋'), findsOneWidget);
    expect(find.text('Thursday, 30 October'), findsOneWidget);
    expect(find.text('1 245'), findsOneWidget);
    expect(find.text(',500 DT'), findsOneWidget);
    expect(find.text('of 1 800,000 DT · 31% spent'), findsOneWidget);
    expect(find.text('12 days'), findsOneWidget);
    expect(find.text('103,790 DT'), findsOneWidget);
  });

  testWidgets('lists today transactions with their total', (tester) async {
    await pumpHome(tester);

    expect(find.text('-33,250 DT'), findsOneWidget);
    expect(find.text('Café Mestiri'), findsOneWidget);
    expect(find.text('Transport · 12:10'), findsOneWidget);
    expect(find.text('-18,750 DT'), findsOneWidget);
  });

  testWidgets('tapping another tab says it is coming soon', (tester) async {
    await pumpHome(tester);

    await tester.tap(find.text('Stats'));
    await tester.pump();

    expect(find.text('This tab is coming soon'), findsOneWidget);
  });
}
