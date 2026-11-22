import '../entities/savings_pot.dart';

abstract class SavingsRepository {
  /// Pots of one kind, oldest first. Emits again on every change.
  Stream<List<SavingsPot>> watchPots(PotKind kind);

  /// Saves a new pot and returns its id.
  Future<int> add(SavingsPot pot);

  Future<void> update(SavingsPot pot);

  Future<void> delete(int id);
}
