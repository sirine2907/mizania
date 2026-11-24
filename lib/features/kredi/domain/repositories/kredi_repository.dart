import '../entities/debt.dart';

abstract class KrediRepository {
  /// Unpaid debts of one direction, oldest first.
  Stream<List<Debt>> watchUnpaid(DebtDirection direction);

  /// Saves a new debt and returns its id.
  Future<int> add(Debt debt);

  Future<void> update(Debt debt);

  /// [paidAt] null puts it back as unpaid (undo).
  Future<void> setPaidAt(int id, DateTime? paidAt);

  Future<void> delete(int id);
}
