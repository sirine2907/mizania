import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';

/// Reads every table into plain maps for the backup file, and writes them
/// back when restoring. Dates are ISO strings, money stays in millimes.
class BackupLocalDataSource {
  final AppDatabase db;

  BackupLocalDataSource(this.db);

  Future<Map<String, dynamic>> readAll() async {
    final profile = await db.select(db.profiles).getSingleOrNull();
    final categories = await db.select(db.categories).get();
    final transactions = await db.select(db.transactions).get();
    final budgets = await db.select(db.budgets).get();
    final pots = await db.select(db.savingsPots).get();
    final debts = await db.select(db.debts).get();

    return {
      'profile': profile == null
          ? null
          : {
              'name': profile.name,
              'paydayDay': profile.paydayDay,
              'monthlyIncome': profile.monthlyIncome,
              'reminderEnabled': profile.reminderEnabled,
              'reminderMinutes': profile.reminderMinutes,
            },
      'categories': [
        for (final c in categories)
          {
            'id': c.id,
            'name': c.name,
            'emoji': c.emoji,
            'tone': c.tone,
            'kind': c.kind,
            'position': c.position,
          },
      ],
      'transactions': [
        for (final t in transactions)
          {
            'id': t.id,
            'title': t.title,
            'categoryId': t.categoryId,
            'amount': t.amount,
            'date': t.date.toIso8601String(),
            'emoji': t.emoji,
          },
      ],
      'budgets': [
        for (final b in budgets)
          {'categoryId': b.categoryId, 'limit': b.limitAmount},
      ],
      'pots': [
        for (final p in pots)
          {
            'id': p.id,
            'kind': p.kind,
            'name': p.name,
            'emoji': p.emoji,
            'tone': p.tone,
            'target': p.target,
            'saved': p.saved,
            'date': p.date?.toIso8601String(),
            'days': p.days,
            'reachedAt': p.reachedAt?.toIso8601String(),
          },
      ],
      'debts': [
        for (final d in debts)
          {
            'id': d.id,
            'person': d.person,
            'note': d.note,
            'amount': d.amount,
            'direction': d.direction,
            'date': d.date.toIso8601String(),
            'paidAt': d.paidAt?.toIso8601String(),
          },
      ],
    };
  }

  /// Replaces everything with [data]. In one transaction: if any row is
  /// broken, nothing changes.
  Future<void> replaceAll(Map<String, dynamic> data) {
    return db.transaction(() async {
      // Children first because of the foreign keys
      await db.delete(db.transactions).go();
      await db.delete(db.budgets).go();
      await db.delete(db.categories).go();
      await db.delete(db.savingsPots).go();
      await db.delete(db.debts).go();
      await db.delete(db.profiles).go();

      final profile = data['profile'] as Map<String, dynamic>?;
      if (profile != null) {
        await db
            .into(db.profiles)
            .insert(
              ProfilesCompanion.insert(
                name: profile['name'] as String,
                paydayDay: profile['paydayDay'] as int,
                monthlyIncome: profile['monthlyIncome'] as int,
                reminderEnabled: Value(profile['reminderEnabled'] as bool),
                reminderMinutes: Value(profile['reminderMinutes'] as int),
              ),
            );
      }

      for (final c in _rows(data, 'categories')) {
        await db
            .into(db.categories)
            .insert(
              CategoriesCompanion.insert(
                id: c['id'] as String,
                name: c['name'] as String,
                emoji: c['emoji'] as String,
                tone: c['tone'] as String,
                kind: c['kind'] as String,
                position: c['position'] as int,
              ),
            );
      }

      for (final t in _rows(data, 'transactions')) {
        await db
            .into(db.transactions)
            .insert(
              TransactionsCompanion.insert(
                id: Value(t['id'] as int),
                title: t['title'] as String,
                categoryId: t['categoryId'] as String,
                amount: t['amount'] as int,
                date: DateTime.parse(t['date'] as String),
                emoji: Value(t['emoji'] as String?),
              ),
            );
      }

      for (final b in _rows(data, 'budgets')) {
        await db
            .into(db.budgets)
            .insert(
              BudgetsCompanion.insert(
                categoryId: b['categoryId'] as String,
                limitAmount: b['limit'] as int,
              ),
            );
      }

      for (final p in _rows(data, 'pots')) {
        await db
            .into(db.savingsPots)
            .insert(
              SavingsPotsCompanion.insert(
                id: Value(p['id'] as int),
                kind: p['kind'] as String,
                name: p['name'] as String,
                emoji: p['emoji'] as String,
                tone: p['tone'] as String,
                target: p['target'] as int,
                saved: Value(p['saved'] as int),
                date: Value(_date(p['date'])),
                days: Value(p['days'] as int?),
                reachedAt: Value(_date(p['reachedAt'])),
              ),
            );
      }

      for (final d in _rows(data, 'debts')) {
        await db
            .into(db.debts)
            .insert(
              DebtsCompanion.insert(
                id: Value(d['id'] as int),
                person: d['person'] as String,
                note: Value(d['note'] as String),
                amount: d['amount'] as int,
                direction: d['direction'] as String,
                date: DateTime.parse(d['date'] as String),
                paidAt: Value(_date(d['paidAt'])),
              ),
            );
      }
    });
  }

  List<Map<String, dynamic>> _rows(Map<String, dynamic> data, String key) {
    final list = data[key] as List<dynamic>? ?? const [];
    return list.cast<Map<String, dynamic>>();
  }

  DateTime? _date(Object? value) {
    return value == null ? null : DateTime.parse(value as String);
  }
}
