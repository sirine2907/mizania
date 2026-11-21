import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/category.dart';
import '../../../domain/entities/transaction.dart';
import '../../../domain/usecases/add_transaction.dart';
import '../../../domain/usecases/delete_transaction.dart';
import '../../../domain/usecases/get_categories.dart';
import '../../../domain/usecases/update_transaction.dart';
import '../amount_input.dart';

part 'quick_add_state.dart';

class QuickAddCubit extends Cubit<QuickAddState> {
  final GetCategories getCategories;
  final AddTransaction addTransaction;
  final UpdateTransaction updateTransaction;
  final DeleteTransaction deleteTransaction;
  final DateTime Function() clock;

  /// Category picked from a Home chip, selected when the screen opens.
  final String? initialCategoryId;

  /// Set when an existing transaction was tapped: the screen opens filled
  /// with it and saving updates it instead of adding a new one.
  final Transaction? editing;

  QuickAddCubit({
    required this.getCategories,
    required this.addTransaction,
    required this.updateTransaction,
    required this.deleteTransaction,
    this.initialCategoryId,
    this.editing,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now,
       super(_initialState(editing, (clock ?? DateTime.now)()));

  static QuickAddState _initialState(Transaction? editing, DateTime now) {
    if (editing == null) return QuickAddState(date: now);

    // The note is empty when the title is just the category name
    final hasOwnTitle = editing.title != editing.category.name;
    return QuickAddState(
      date: editing.date,
      amount: AmountInput.fromMillimes(editing.amount),
      note: hasOwnTitle ? editing.title : '',
    );
  }

  bool get isEditing => editing != null;

  Future<void> load() {
    final original = editing;
    if (original != null) {
      return _loadCategories(original.category.kind, original.category.id);
    }
    return _loadCategories(CategoryKind.expense, initialCategoryId);
  }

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
    final now = editing?.date ?? clock();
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
      final original = editing;
      final saved = original == null
          ? await addTransaction(
              category: category,
              amount: state.amount.value,
              date: state.date,
              title: state.note,
            )
          : await updateTransaction(
              original: original,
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

  /// Only when editing.
  Future<void> delete() async {
    final original = editing;
    if (original == null) return;

    emit(state.copyWith(status: QuickAddStatus.saving));
    try {
      await deleteTransaction(original.id);
      emit(state.copyWith(status: QuickAddStatus.deleted));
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
