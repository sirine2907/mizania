import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/debt.dart';
import '../../domain/usecases/kredi_usecases.dart';

class KrediState extends Equatable {
  final DebtDirection direction;

  /// Null while loading.
  final KrediSummary? summary;

  const KrediState({required this.direction, this.summary});

  @override
  List<Object?> get props => [direction, summary];
}

class KrediCubit extends Cubit<KrediState> {
  final WatchKredi watchKredi;
  final SaveDebt saveDebt;
  final MarkDebtPaid markDebtPaid;
  final DeleteDebt deleteDebt;
  final DateTime Function() clock;

  StreamSubscription<KrediSummary>? _subscription;

  KrediCubit({
    required this.watchKredi,
    required this.saveDebt,
    required this.markDebtPaid,
    required this.deleteDebt,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now,
       super(const KrediState(direction: DebtDirection.theyOwe));

  void start() => _watch(state.direction);

  void directionChanged(DebtDirection direction) {
    if (direction == state.direction) return;
    emit(KrediState(direction: direction));
    _watch(direction);
  }

  Future<void> save(Debt debt) => saveDebt(debt);

  Future<void> markPaid(Debt debt) => markDebtPaid(debt);

  Future<void> undoPaid(Debt debt) => markDebtPaid.undo(debt);

  Future<void> delete(Debt debt) => deleteDebt(debt.id);

  /// Undo of a delete: saved again as a new debt.
  Future<void> restore(Debt debt) => saveDebt(debt.copyWith(id: 0));

  void _watch(DebtDirection direction) {
    _subscription?.cancel();
    _subscription = watchKredi(direction).listen((summary) {
      emit(KrediState(direction: direction, summary: summary));
    });
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
