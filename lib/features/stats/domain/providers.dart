import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_stats_repository.dart';
import '../data/stats_repository.dart';
import 'stats_models.dart';

/// 当前使用本地 Mock。接入真实接口时把这里换成 HttpStatsRepository。
final statsRepositoryProvider = Provider<StatsRepository>(
  (ref) => MockStatsRepository(),
);

/// 能耗趋势统计数据。
///
/// - `autoDispose`：页面销毁后释放，重新进入会重新请求；
/// - 页面用 `ref.watch` 订阅，用 `ref.invalidate` 触发重试 / 刷新。
final statsOverviewProvider = FutureProvider.autoDispose<StatsOverview>(
  (ref) => ref.watch(statsRepositoryProvider).fetchOverview(),
);
