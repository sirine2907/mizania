import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/category.dart';
import '../../../domain/entities/transaction.dart';
import '../../../domain/usecases/add_transaction.dart';
import '../../../domain/usecases/get_categories.dart';
import '../amount_input.dart';

part 'quick_add_state.dart';

class QuickAddCubit extends Cubit<QuickAddState> {
  final GetCategories getCategories;
  final AddTransaction addTransaction;
  final DateTime Function() clock;

  /// Category picked from a Home chip, selected when the screen opens.
  final String? initialCategoryId;

  QuickAddCubit({
    required this.getCategories,
    required this.addTransaction,
    this.initialCategoryId,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now,
       super(QuickAddState(date: (clock ?? DateTime.now)()));

  Future<void> load() =>
      _loadCategories(CategoryKind.expense, initialCategoryId);

  Future<void> kindChanged(CategoryKind kind) async {
    if (kind == state.kind) return;
    await _loadCategories(kind, null);
  }

  void categorySelected(Category category) {
    emit(state.copyWith(category: category, status: QuickAddStatus.editing));
  }

  void digitPressed(int digit) => _setAmount(state.amount.digit(digit));

  void commaPressed() => _setAmount(state.amount.comma());

  void backspacePressed() => _setAmount(state.amount.backspace());

  void amountCleared() => _setAmount(const AmountInput());

  void noteChanged(String note) => emit(state.copyWith(note: note));

  /// Keeps the time of day so entries of the same day stay in order.
  void dateChanged(DateTime day) {
    final now = clock();
    emit(
      state.copyWith(
        date: DateTime(day.year, day.month, day.day, now.hour, now.minute),
      ),
    );
  }

  Future<void> save() async {
    final category = state.category;
    if (!state.canSave || category == null) return;

    emit(state.copyWith(status: QuickAddStatus.saving));
    try {
      final saved = await addTransaction(
        category: category,
        amount: state.amount.value,
        date: state.date,
        title: state.note,
      );
      emit(state.copyWith(status: QuickAddStatus.saved, saved: saved));
    } catch (_) {
      emit(state.copyWith(status: QuickAddStatus.failure));
    }
  }

  Future<void> _loadCategories(CategoryKind kind, String? selectId) async {
    final categories = await getCategories(kind);
    Category? selected;
    for (final category in categories) {
      if (category.id == selectId) selected = category;
    }
    selected ??= categories.isEmpty ? null : categories.first;

    emit(
      QuickAddState(
        status: QuickAddStatus.editing,
        kind: kind,
        categories: categories,
        category: selected,
        amount: state.amount,
        note: state.note,
        date: state.date,
      ),
    );
  }

  void _setAmount(AmountInput amount) {
    final status = state.status == QuickAddStatus.failure
        ? QuickAddStatus.editing
        : state.status;
    emit(state.copyWith(amount: amount, status: status));
  }
}
