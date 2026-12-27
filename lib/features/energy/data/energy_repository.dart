import '../domain/energy_models.dart';

/// 能耗总览数据仓库接口。页面只依赖它，不直接依赖 Mock / HTTP 实现。
abstract interface class EnergyRepository {
  Future<EnergyOverview> fetchOverview();
}
