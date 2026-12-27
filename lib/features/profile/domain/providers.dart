import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_providers.dart';
import '../data/http_profile_preferences_repository.dart';
import '../data/http_profile_repository.dart';
import '../data/profile_preferences_repository.dart';
import '../data/profile_repository.dart';
import 'profile_models.dart';

/// 「我的」页数据仓库：走 deepal-log-api（`GET /api/profile/overview`）。
final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => HttpProfileRepository(ref.watch(apiClientProvider)),
);

/// 偏好开关写入仓库（`PATCH /api/profile/preferences`）。
final profilePreferencesRepositoryProvider =
    Provider<ProfilePreferencesRepository>(
      (ref) => HttpProfilePreferencesRepository(ref.watch(apiClientProvider)),
    );

/// 「我的」页整屏数据。
///
/// - `autoDispose`：页面销毁后释放，重新进入会重新请求；
/// - 页面用 `ref.watch` 订阅，用 `ref.invalidate` 触发重试 / 刷新。
final profileOverviewProvider = FutureProvider.autoDispose<ProfileOverview>(
  (ref) => ref.watch(profileRepositoryProvider).fetchOverview(),
);
