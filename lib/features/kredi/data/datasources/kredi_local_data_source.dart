import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/debt.dart';

abstract class KrediLocalDataSource {
  Stream<List<Debt>> watchUnpaid(DebtDirection direction);

  Future<int> add(Debt debt);

  Future<void> update(Debt debt);

  Future<void> setPaidAt(int id, DateTime? paidAt);

  Future<void> delete(int id);
}

class KrediLocalDataSourceImpl implements KrediLocalDataSource {
  final AppDatabase db;

  KrediLocalDataSourceImpl(this.db);

  @override
  Stream<List<Debt>> watchUnpaid(DebtDirection direction) {
    final query = db.select(db.debts)
      ..where((d) => d.direction.equals(direction.name) & d.paidAt.isNull())
      ..orderBy([
        (d) => OrderingTerm.asc(d.date),
        (d) => OrderingTerm.asc(d.id),
      ]);
    return query.watch().map((records) => records.map(_toEntity).toList());
  }

  @override
  Future<int> add(Debt debt) {
    return db
        .into(db.debts)
        .insert(
          DebtsCompanion.insert(
            person: debt.person,
            note: Value(debt.note),
            amount: debt.amount,
            direction: debt.direction.name,
            date: debt.date,
            paidAt: Value(debt.paidAt),
          ),
        );
  }

  @override
  Future<void> update(Debt debt) async {
    await (db.update(db.debts)..where((d) => d.id.equals(debt.id))).write(
      DebtsCompanion(
        person: Value(debt.person),
        note: Value(debt.note),
        amount: Value(debt.amount),
        direction: Value(debt.direction.name),
        date: Value(debt.date),
      ),
    );
  }

  @override
  Future<void> setPaidAt(int id, DateTime? paidAt) async {
    await (db.update(db.debts)..where((d) => d.id.equals(id))).write(
      DebtsCompanion(paidAt: Value(paidAt)),
    );
  }

  @override
  Future<void> delete(int id) async {
    await (db.delete(db.debts)..where((d) => d.id.equals(id))).go();
  }

  Debt _toEntity(DebtRecord record) {
    return Debt(
      id: record.id,
      person: record.person,
      note: record.note,
      amount: record.amount,
      direction: DebtDirection.values.byName(record.direction),
      date: record.date,
      paidAt: record.paidAt,
    );
  }
}
