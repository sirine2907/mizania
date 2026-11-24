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

/// Money put aside: a savings goal (laptop, Djerba...) or a seasonal
/// budget (Ramadan, Aïd, rentrée...). Both fill up towards a target.
@DataClassName('PotRecord')
class SavingsPots extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// goal or seasonal
  TextColumn get kind => text()();
  TextColumn get name => text()();
  TextColumn get emoji => text()();

  /// coral, sky, mint, yellow or violet
  TextColumn get tone => text()();

  /// Millimes.
  IntColumn get target => integer()();

  /// Millimes.
  IntColumn get saved => integer().withDefault(const Constant(0))();

  /// Goal: the deadline. Seasonal: the day it starts.
  DateTimeColumn get date => dateTime().nullable()();

  /// Seasonal only: how many days it lasts (30 for Ramadan).
  IntColumn get days => integer().nullable()();

  /// Set the first time [saved] reaches [target].
  DateTimeColumn get reachedAt => dateTime().nullable()();
}

/// Kredi: money lent to a friend, or borrowed from one.
@DataClassName('DebtRecord')
class Debts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get person => text()();
  TextColumn get note => text().withDefault(const Constant(''))();

  /// Millimes, always positive. [direction] says who owes who.
  IntColumn get amount => integer()();

  /// theyOwe (they owe me) or iOwe
  TextColumn get direction => text()();
  DateTimeColumn get date => dateTime()();

  /// Set when it's paid back. Paid ones leave the list.
  DateTimeColumn get paidAt => dateTime().nullable()();
}
