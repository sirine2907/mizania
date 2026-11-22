import '../entities/savings_pot.dart';
import '../repositories/savings_repository.dart';

class WatchPots {
  final SavingsRepository repository;

  WatchPots(this.repository);

  Stream<List<SavingsPot>> call(PotKind kind) => repository.watchPots(kind);
}

/// Adds a new pot (id 0) or saves changes to an existing one.
class SavePot {
  final SavingsRepository repository;
  final DateTime Function() clock;

  SavePot(this.repository, {DateTime Function()? clock})
    : clock = clock ?? DateTime.now;

  Future<void> call(SavingsPot pot) {
    final name = pot.name.trim();
    if (name.isEmpty) {
      throw ArgumentError.value(pot.name, 'name', 'must not be empty');
    }
    if (pot.target <= 0) {
      throw ArgumentError.value(pot.target, 'target', 'must be more than 0');
    }

    // A lower target can make it reached, a higher one can undo that
    var clean = pot.copyWith(name: name);
    if (clean.isReached && clean.reachedAt == null) {
      clean = clean.copyWith(reachedAt: clock());
    } else if (!clean.isReached && clean.reachedAt != null) {
      clean = clean.copyWith(clearReachedAt: true);
    }

    if (clean.id == 0) return repository.add(clean);
    return repository.update(clean);
  }
}

/// Puts money in a pot, or takes some out with a negative [millimes].
class MoveMoney {
  final SavingsRepository repository;
  final DateTime Function() clock;

  MoveMoney(this.repository, {DateTime Function()? clock})
    : clock = clock ?? DateTime.now;

  /// Returns the pot as saved, so the screen can celebrate when it's
  /// reached.
  Future<SavingsPot> call(SavingsPot pot, int millimes) async {
    if (millimes == 0) return pot;

    // Can't take out more than what's in it
    var saved = pot.saved + millimes;
    if (saved < 0) saved = 0;

    var updated = pot.copyWith(saved: saved);
    if (updated.isReached && updated.reachedAt == null) {
      updated = updated.copyWith(reachedAt: clock());
    } else if (!updated.isReached) {
      updated = updated.copyWith(clearReachedAt: true);
    }

    await repository.update(updated);
    return updated;
  }
}

class DeletePot {
  final SavingsRepository repository;

  DeletePot(this.repository);

  Future<void> call(int id) => repository.delete(id);
}
