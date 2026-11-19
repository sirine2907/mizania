import 'package:rxdart/rxdart.dart';

import '../../../profile/domain/entities/user_profile.dart';
import '../../../profile/domain/pay_calendar.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../../transactions/domain/entities/category.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../../transactions/domain/repositories/transaction_repository.dart';
import '../entities/home_overview.dart';

/// Builds the Home overview from the profile and this pay month's
/// transactions, and rebuilds it every time one of them changes.
class WatchHomeOverview {
  final ProfileRepository profiles;
  final TransactionRepository transactions;

  WatchHomeOverview({required this.profiles, required this.transactions});

  static const int quickCategoryCount = 3;

  /// Used before onboarding is done, so Home never crashes on a fresh app.
  static const UserProfile _noProfileYet = UserProfile(
    name: '',
    paydayDay: 1,
    monthlyIncome: 0,
  );

  Stream<HomeOverview> call(DateTime now) {
    final categoriesFuture = transactions.getCategories(CategoryKind.expense);

    return profiles.watchProfile().switchMap((profile) {
      final user = profile ?? _noProfileYet;
      final period = PayCalendar.periodFor(now, user.paydayDay);

      return transactions
          .watchBetween(period.start, period.nextPayday)
          .asyncMap((list) async {
            final categories = await categoriesFuture;
            return _build(user, period, list, categories, now);
          });
    });
  }

  HomeOverview _build(
    UserProfile user,
    PayPeriod period,
    List<Transaction> list,
    List<Category> categories,
    DateTime now,
  ) {
    var spent = 0;
    var extraIncome = 0;
    final today = <Transaction>[];

    for (final transaction in list) {
      if (transaction.isExpense) {
        spent += -transaction.amount;
      } else {
        extraIncome += transaction.amount;
      }
      if (_isSameDay(transaction.date, now)) {
        today.add(transaction);
      }
    }

    return HomeOverview(
      userName: user.name,
      today: now,
      monthlyIncome: user.monthlyIncome,
      extraIncome: extraIncome,
      spentThisMonth: spent,
      nextPayday: period.nextPayday,
      quickCategories: _mostUsed(list, categories),
      todayTransactions: today,
    );
  }

  /// The 3 expense categories used most this month, shown in their usual
  /// order so the chips don't jump around. Unused months fall back to the
  /// first categories.
  List<Category> _mostUsed(List<Transaction> list, List<Category> categories) {
    final uses = <String, int>{};
    for (final transaction in list) {
      if (!transaction.isExpense) continue;
      final id = transaction.category.id;
      uses[id] = (uses[id] ?? 0) + 1;
    }

    final ranked = [...categories];
    ranked.sort((a, b) {
      final byUses = (uses[b.id] ?? 0).compareTo(uses[a.id] ?? 0);
      if (byUses != 0) return byUses;
      return categories.indexOf(a).compareTo(categories.indexOf(b));
    });

    final top = ranked.take(quickCategoryCount).toList();
    top.sort((a, b) => categories.indexOf(a).compareTo(categories.indexOf(b)));
    return top;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
