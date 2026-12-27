import '../domain/bill_models.dart';

/// 账单数据仓库接口。页面只依赖它，不直接依赖 Mock / HTTP 实现。
abstract interface class BillRepository {
  Future<BillsOverview> fetchOverview();
}
