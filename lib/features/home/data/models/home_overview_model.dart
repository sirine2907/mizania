import '../../domain/entities/category.dart';
import '../../domain/entities/home_overview.dart';
import 'category_model.dart';
import 'transaction_model.dart';

class HomeOverviewModel {
  final String userName;
  final DateTime today;
  final int monthlyIncome;
  final int spentThisMonth;
  final DateTime nextPayday;
  final List<CategoryModel> categories;
  final List<String> quickCategoryIds;
  final List<TransactionModel> todayTransactions;

  const HomeOverviewModel({
    required this.userName,
    required this.today,
    required this.monthlyIncome,
    required this.spentThisMonth,
    required this.nextPayday,
    required this.categories,
    required this.quickCategoryIds,
    required this.todayTransactions,
  });

  factory HomeOverviewModel.fromJson(Map<String, dynamic> json) {
    final categories = (json['categories'] as List)
        .map((item) => CategoryModel.fromJson(item as Map<String, dynamic>))
        .toList();
    final transactions = (json['todayTransactions'] as List)
        .map((item) => TransactionModel.fromJson(item as Map<String, dynamic>))
        .toList();

    return HomeOverviewModel(
      userName: json['userName'] as String,
      today: DateTime.parse(json['today'] as String),
      monthlyIncome: json['monthlyIncome'] as int,
      spentThisMonth: json['spentThisMonth'] as int,
      nextPayday: DateTime.parse(json['nextPayday'] as String),
      categories: categories,
      quickCategoryIds: List<String>.from(json['quickCategoryIds'] as List),
      todayTransactions: transactions,
    );
  }

  HomeOverview toEntity() {
    final categoriesById = <String, Category>{};
    for (final model in categories) {
      categoriesById[model.id] = model.toEntity();
    }

    final quickCategories = <Category>[];
    for (final id in quickCategoryIds) {
      final category = categoriesById[id];
      if (category != null) quickCategories.add(category);
    }

    return HomeOverview(
      userName: userName,
      today: today,
      monthlyIncome: monthlyIncome,
      spentThisMonth: spentThisMonth,
      nextPayday: nextPayday,
      quickCategories: quickCategories,
      todayTransactions: todayTransactions
          .map((model) => model.toEntity(categoriesById))
          .toList(),
    );
  }
}
