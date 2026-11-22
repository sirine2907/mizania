import 'package:drift/drift.dart';

/// One row only (id = 1): the person using the app.
@DataClassName('ProfileRecord')
class Profiles extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get name => text()();

  /// Day of the month the salary lands (1 to 31).
  IntColumn get paydayDay => integer()();

  /// Net monthly salary in millimes.
  IntColumn get monthlyIncome => integer()();
  BoolColumn get reminderEnabled =>
      boolean().withDefault(const Constant(false))();

  /// Reminder time as minutes after midnight (21:00 = 1260).
  IntColumn get reminderMinutes =>
      integer().withDefault(const Constant(21 * 60))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CategoryRecord')
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get emoji => text()();

  /// coral, sky, mint, yellow or violet
  TextColumn get tone => text()();

  /// expense or income
  TextColumn get kind => text()();
  IntColumn get position => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TransactionRecord')
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get categoryId => text().references(Categories, #id)();

  /// Millimes. Negative for an expense, positive for income.
  IntColumn get amount => integer()();
  DateTimeColumn get date => dateTime()();
  TextColumn get emoji => text().nullable()();
}

/// Monthly limit for one expense category. It restarts every payday.
@DataClassName('BudgetRecord')
class Budgets extends Table {
  TextColumn get categoryId => text().references(Categories, #id)();

  /// Millimes.
  IntColumn get limitAmount => integer()();

  @override
  Set<Column> get primaryKey => {categoryId};
}
