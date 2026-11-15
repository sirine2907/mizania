part of 'home_bloc.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

/// Sent when Home opens, when the app comes back to the front (the day
/// may have changed) and from the retry button.
class HomeStarted extends HomeEvent {
  const HomeStarted();
}

/// A row of today was swiped away.
class HomeTransactionDeleted extends HomeEvent {
  final Transaction transaction;

  const HomeTransactionDeleted(this.transaction);

  @override
  List<Object?> get props => [transaction];
}

/// Undo of a delete.
class HomeTransactionRestored extends HomeEvent {
  final Transaction transaction;

  const HomeTransactionRestored(this.transaction);

  @override
  List<Object?> get props => [transaction];
}
