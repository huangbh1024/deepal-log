import '../domain/profile_models.dart';

/// 「我的」页数据仓库接口。页面只依赖它，不直接依赖 Mock / HTTP 实现。
abstract interface class ProfileRepository {
  Future<ProfileOverview> fetchOverview();
}
