import '../domain/stats_models.dart';

/// 统计数据仓库接口。页面只依赖它，不直接依赖 Mock / HTTP 实现。
abstract interface class StatsRepository {
  Future<StatsOverview> fetchOverview();
}
