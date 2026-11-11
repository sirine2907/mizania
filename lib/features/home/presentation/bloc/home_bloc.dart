import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/home_overview.dart';
import '../../domain/usecases/get_home_overview.dart';

part 'home_event.dart';
part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetHomeOverview getHomeOverview;

  /// Gives the current time. Tests pass a fixed date here.
  final DateTime Function() clock;

  HomeBloc({required this.getHomeOverview, DateTime Function()? clock})
      : clock = clock ?? DateTime.now,
        super(const HomeInitial()) {
    on<HomeStarted>(_onStarted);
  }

  Future<void> _onStarted(HomeStarted event, Emitter<HomeState> emit) async {
    emit(const HomeLoading());
    try {
      final overview = await getHomeOverview(clock());
      emit(HomeLoaded(overview));
    } catch (_) {
      emit(const HomeError("Couldn't load your month. Try again."));
    }
  }
}
