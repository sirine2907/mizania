import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../transactions/domain/entities/transaction.dart';
import '../../../transactions/domain/usecases/delete_transaction.dart';
import '../../domain/entities/home_overview.dart';
import '../../domain/usecases/watch_home_overview.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final WatchHomeOverview watchHomeOverview;
  final DeleteTransaction deleteTransaction;
  final RestoreTransaction restoreTransaction;

  /// Gives the current time. Tests pass a fixed date here.
  final DateTime Function() clock;

  HomeBloc({
    required this.watchHomeOverview,
    required this.deleteTransaction,
    required this.restoreTransaction,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now,
       super(const HomeInitial()) {
    // restartable: starting again drops the old subscription (old "today")
    on<HomeStarted>(_onStarted, transformer: restartable());
    on<HomeTransactionDeleted>(_onDeleted);
    on<HomeTransactionRestored>(_onRestored);
  }

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    if (state is! HomeLoaded) emit(const HomeLoading());

    await emit.forEach<HomeOverview>(
      watchHomeOverview(clock()),
      onData: (overview) => HomeLoaded(overview),
      onError: (_, _) =>
          const HomeError("Couldn't load your month. Try again."),
    );
  }

  Future<void> _onDeleted(
    HomeTransactionDeleted event,
    Emitter<HomeState> emit,
  ) async {
    // Hide the row right away, the database stream confirms it after.
    final current = state;
    if (current is HomeLoaded) {
      emit(HomeLoaded(current.overview.withoutTransaction(event.transaction)));
    }
    await deleteTransaction(event.transaction.id);
  }

  Future<void> _onRestored(
    HomeTransactionRestored event,
    Emitter<HomeState> emit,
  ) {
    return restoreTransaction(event.transaction);
  }
}
