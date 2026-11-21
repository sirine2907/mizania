import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../profile/domain/pay_calendar.dart';
import '../../../profile/domain/usecases/watch_profile.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/usecases/delete_transaction.dart';
import '../../domain/usecases/watch_transactions.dart';

sealed class HistoryState extends Equatable {
  const HistoryState();

  @override
  List<Object?> get props => [];
}

class HistoryLoading extends HistoryState {
  const HistoryLoading();
}

class HistoryLoaded extends HistoryState {
  final PayPeriod period;

  /// Newest first.
  final List<Transaction> transactions;

  /// 0 for the current pay month, 1 for the one before...
  final int monthsBack;

  const HistoryLoaded({
    required this.period,
    required this.transactions,
    required this.monthsBack,
  });

  bool get isCurrentMonth => monthsBack == 0;

  @override
  List<Object?> get props => [period, transactions, monthsBack];
}

/// Every transaction of one pay month, with arrows to go back in time.
class HistoryCubit extends Cubit<HistoryState> {
  final WatchProfile watchProfile;
  final WatchTransactions watchTransactions;
  final DeleteTransaction deleteTransaction;
  final RestoreTransaction restoreTransaction;
  final DateTime Function() clock;

  StreamSubscription<List<Transaction>>? _subscription;
  int _monthsBack = 0;

  HistoryCubit({
    required this.watchProfile,
    required this.watchTransactions,
    required this.deleteTransaction,
    required this.restoreTransaction,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now,
       super(const HistoryLoading());

  Future<void> start() => _load();

  Future<void> previousMonth() {
    _monthsBack++;
    return _load();
  }

  Future<void> nextMonth() async {
    if (_monthsBack == 0) return;
    _monthsBack--;
    return _load();
  }

  Future<void> delete(Transaction transaction) {
    return deleteTransaction(transaction.id);
  }

  Future<void> restore(Transaction transaction) {
    return restoreTransaction(transaction);
  }

  Future<void> _load() async {
    final profile = await watchProfile().first;
    final payday = profile?.paydayDay ?? 1;

    var period = PayCalendar.periodFor(clock(), payday);
    for (var i = 0; i < _monthsBack; i++) {
      period = PayCalendar.previous(period, payday);
    }

    final monthsBack = _monthsBack;
    await _subscription?.cancel();
    _subscription = watchTransactions(period.start, period.nextPayday).listen((
      list,
    ) {
      emit(
        HistoryLoaded(
          period: period,
          transactions: list.reversed.toList(),
          monthsBack: monthsBack,
        ),
      );
    });
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
