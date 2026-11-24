import '../entities/debt.dart';
import '../repositories/kredi_repository.dart';

class WatchKredi {
  final KrediRepository repository;

  WatchKredi(this.repository);

  Stream<KrediSummary> call(DebtDirection direction) {
    return repository
        .watchUnpaid(direction)
        .map((debts) => KrediSummary(direction: direction, debts: debts));
  }
}

/// Adds a new debt (id 0) or saves changes to an existing one.
class SaveDebt {
  final KrediRepository repository;

  SaveDebt(this.repository);

  Future<void> call(Debt debt) {
    final person = debt.person.trim();
    if (person.isEmpty) {
      throw ArgumentError.value(debt.person, 'person', 'must not be empty');
    }
    if (debt.amount <= 0) {
      throw ArgumentError.value(debt.amount, 'amount', 'must be more than 0');
    }

    final clean = debt.copyWith(person: person, note: debt.note.trim());
    if (clean.id == 0) return repository.add(clean);
    return repository.update(clean);
  }
}

class MarkDebtPaid {
  final KrediRepository repository;
  final DateTime Function() clock;

  MarkDebtPaid(this.repository, {DateTime Function()? clock})
    : clock = clock ?? DateTime.now;

  Future<void> call(Debt debt) => repository.setPaidAt(debt.id, clock());

  /// Undo: back in the list.
  Future<void> undo(Debt debt) => repository.setPaidAt(debt.id, null);
}

class DeleteDebt {
  final KrediRepository repository;

  DeleteDebt(this.repository);

  Future<void> call(int id) => repository.delete(id);
}
