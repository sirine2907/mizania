import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/savings_pot.dart';
import '../../domain/usecases/savings_usecases.dart';

sealed class PotsState extends Equatable {
  const PotsState();

  @override
  List<Object?> get props => [];
}

class PotsLoading extends PotsState {
  const PotsLoading();
}

class PotsLoaded extends PotsState {
  final List<SavingsPot> pots;

  const PotsLoaded(this.pots);

  /// The goal reached most recently, for the 🎉 banner.
  SavingsPot? get lastReached {
    SavingsPot? last;
    for (final pot in pots) {
      final reached = pot.reachedAt;
      if (reached == null) continue;
      if (last == null || reached.isAfter(last.reachedAt!)) last = pot;
    }
    return last;
  }

  @override
  List<Object?> get props => [pots];
}

/// Goals or seasonal budgets, depending on [kind]. Same screen logic for
/// both, only the cards look different.
class PotsCubit extends Cubit<PotsState> {
  final PotKind kind;
  final WatchPots watchPots;
  final SavePot savePot;
  final MoveMoney moveMoney;
  final DeletePot deletePot;
  final DateTime Function() clock;

  StreamSubscription<List<SavingsPot>>? _subscription;

  PotsCubit({
    required this.kind,
    required this.watchPots,
    required this.savePot,
    required this.moveMoney,
    required this.deletePot,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now,
       super(const PotsLoading());

  void start() {
    _subscription?.cancel();
    _subscription = watchPots(kind).listen((pots) => emit(PotsLoaded(pots)));
  }

  Future<void> save(SavingsPot pot) => savePot(pot);

  /// Negative [millimes] takes money out. Returns true when this made the
  /// pot reach its target.
  Future<bool> moveMoneyIn(SavingsPot pot, int millimes) async {
    final updated = await moveMoney(pot, millimes);
    return !pot.isReached && updated.isReached;
  }

  Future<void> delete(SavingsPot pot) => deletePot(pot.id);

  /// Undo of a delete: saved again as a new pot.
  Future<void> restore(SavingsPot pot) => savePot(pot.copyWith(id: 0));

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
