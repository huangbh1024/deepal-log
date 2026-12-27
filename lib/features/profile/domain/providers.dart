import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_profile_repository.dart';
import '../data/profile_repository.dart';
import 'profile_models.dart';

/// 当前使用本地 Mock。接入真实接口时把这里换成 HttpProfileRepository。
final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => MockProfileRepository(),
);

/// 「我的」页整屏数据。
///
/// - `autoDispose`：页面销毁后释放，重新进入会重新请求；
/// - 页面用 `ref.watch` 订阅，用 `ref.invalidate` 触发重试 / 刷新。
final profileOverviewProvider = FutureProvider.autoDispose<ProfileOverview>(
  (ref) => ref.watch(profileRepositoryProvider).fetchOverview(),
);
