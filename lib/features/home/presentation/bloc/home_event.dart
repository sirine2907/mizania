part of 'home_bloc.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

/// Sent when the Home screen opens, and again from the retry button.
class HomeStarted extends HomeEvent {
  const HomeStarted();
}
