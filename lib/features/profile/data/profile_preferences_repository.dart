import '../domain/profile_models.dart';

/// 「我的」页偏好开关的写入接口。
abstract interface class ProfilePreferencesRepository {
  /// `PATCH /api/profile/preferences`：只提交发生变化的开关，返回最新开关。
  Future<ProfilePreferences> updatePreferences(PreferencesPatch patch);
}
