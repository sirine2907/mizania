import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../transactions/domain/entities/category.dart';
import '../../domain/entities/savings_pot.dart';

abstract class SavingsLocalDataSource {
  Stream<List<SavingsPot>> watchPots(PotKind kind);

  Future<int> add(SavingsPot pot);

  Future<void> update(SavingsPot pot);

  Future<void> delete(int id);
}

class SavingsLocalDataSourceImpl implements SavingsLocalDataSource {
  final AppDatabase db;

  SavingsLocalDataSourceImpl(this.db);

  @override
  Stream<List<SavingsPot>> watchPots(PotKind kind) {
    final query = db.select(db.savingsPots)
      ..where((p) => p.kind.equals(kind.name))
      ..orderBy([(p) => OrderingTerm.asc(p.id)]);
    return query.watch().map((records) => records.map(_toEntity).toList());
  }

  @override
  Future<int> add(SavingsPot pot) {
    return db
        .into(db.savingsPots)
        .insert(
          SavingsPotsCompanion.insert(
            kind: pot.kind.name,
            name: pot.name,
            emoji: pot.emoji,
            tone: pot.tone.name,
            target: pot.target,
            saved: Value(pot.saved),
            date: Value(pot.date),
            days: Value(pot.days),
            reachedAt: Value(pot.reachedAt),
          ),
        );
  }

  @override
  Future<void> update(SavingsPot pot) async {
    await (db.update(db.savingsPots)..where((p) => p.id.equals(pot.id))).write(
      SavingsPotsCompanion(
        name: Value(pot.name),
        emoji: Value(pot.emoji),
        tone: Value(pot.tone.name),
        target: Value(pot.target),
        saved: Value(pot.saved),
        date: Value(pot.date),
        days: Value(pot.days),
        reachedAt: Value(pot.reachedAt),
      ),
    );
  }

  @override
  Future<void> delete(int id) async {
    await (db.delete(db.savingsPots)..where((p) => p.id.equals(id))).go();
  }

  SavingsPot _toEntity(PotRecord record) {
    return SavingsPot(
      id: record.id,
      kind: PotKind.values.byName(record.kind),
      name: record.name,
      emoji: record.emoji,
      tone: CategoryTone.values.byName(record.tone),
      target: record.target,
      saved: record.saved,
      date: record.date,
      days: record.days,
      reachedAt: record.reachedAt,
    );
  }
}
