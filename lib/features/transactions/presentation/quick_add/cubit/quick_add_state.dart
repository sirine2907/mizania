part of 'quick_add_cubit.dart';

enum QuickAddStatus { loading, editing, saving, saved, deleted, failure }

class QuickAddState extends Equatable {
  final QuickAddStatus status;
  final CategoryKind kind;

  /// Categories of the current [kind], in Quick add order.
  final List<Category> categories;
  final Category? category;
  final AmountInput amount;
  final String note;
  final DateTime date;

  /// Set once saved, so Home can offer an undo.
  final Transaction? saved;

  const QuickAddState({
    required this.date,
    this.status = QuickAddStatus.loading,
    this.kind = CategoryKind.expense,
    this.categories = const [],
    this.category,
    this.amount = const AmountInput(),
    this.note = '',
    this.saved,
  });

  bool get canSave {
    final ready =
        status == QuickAddStatus.editing || status == QuickAddStatus.failure;
    return ready && category != null && !amount.isEmpty;
  }

  QuickAddState copyWith({
    QuickAddStatus? status,
    CategoryKind? kind,
    List<Category>? categories,
    Category? category,
    AmountInput? amount,
    String? note,
    DateTime? date,
    Transaction? saved,
  }) {
    return QuickAddState(
      status: status ?? this.status,
      kind: kind ?? this.kind,
      categories: categories ?? this.categories,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      date: date ?? this.date,
      saved: saved ?? this.saved,
    );
  }

  @override
  List<Object?> get props => [
    status,
    kind,
    categories,
    category,
    amount,
    note,
    date,
    saved,
  ];
}
