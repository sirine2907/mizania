import '../models/home_overview_model.dart';

abstract class HomeLocalDataSource {
  Future<HomeOverviewModel> getOverview(DateTime today);
}

/// Sample data until real storage is added. It's the same data as the
/// Home screen in Figma, with dates built around [today] so the screen
/// always looks alive.
class HomeLocalDataSourceImpl implements HomeLocalDataSource {
  @override
  Future<HomeOverviewModel> getOverview(DateTime today) async {
    DateTime at(int hour, int minute) {
      return DateTime(today.year, today.month, today.day, hour, minute);
    }

    final nextPayday = DateTime(today.year, today.month, today.day + 12);

    final json = <String, dynamic>{
      'userName': 'Yasmine',
      'today': today.toIso8601String(),
      'monthlyIncome': 1800000,
      'spentThisMonth': 554500,
      'nextPayday': nextPayday.toIso8601String(),
      'categories': [
        {'id': 'cafe', 'name': 'Café', 'emoji': '☕', 'tone': 'coral'},
        {'id': 'transport', 'name': 'Transport', 'emoji': '🚕', 'tone': 'sky'},
        {'id': 'marche', 'name': 'Marché', 'emoji': '🥕', 'tone': 'mint'},
      ],
      'quickCategoryIds': ['cafe', 'transport', 'marche'],
      'todayTransactions': [
        {
          'id': 't1',
          'title': 'Café Mestiri',
          'categoryId': 'cafe',
          'amount': -2500,
          'date': at(9, 24).toIso8601String(),
        },
        {
          'id': 't2',
          'title': 'Louage Tunis → Sousse',
          'categoryId': 'transport',
          'amount': -12000,
          'date': at(12, 10).toIso8601String(),
          'emoji': '🚐',
        },
        {
          'id': 't3',
          'title': 'Marché Central',
          'categoryId': 'marche',
          'amount': -18750,
          'date': at(17, 45).toIso8601String(),
        },
      ],
    };

    return HomeOverviewModel.fromJson(json);
  }
}
