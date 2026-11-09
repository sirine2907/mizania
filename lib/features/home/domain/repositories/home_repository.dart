import '../entities/home_overview.dart';

abstract class HomeRepository {
  Future<HomeOverview> getOverview(DateTime today);
}
