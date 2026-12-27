import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_providers.dart';
import '../data/http_stats_repository.dart';
import '../data/stats_repository.dart';
import 'stats_models.dart';

/// 统计数据仓库：走 deepal-log-api（`GET /api/stats/overview`）。
final statsRepositoryProvider = Provider<StatsRepository>(
  (ref) => HttpStatsRepository(ref.watch(apiClientProvider)),
);

/// 能耗趋势统计数据。
///
/// - `autoDispose`：页面销毁后释放，重新进入会重新请求；
/// - 页面用 `ref.watch` 订阅，用 `ref.invalidate` 触发重试 / 刷新。
final statsOverviewProvider = FutureProvider.autoDispose<StatsOverview>(
  (ref) => ref.watch(statsRepositoryProvider).fetchOverview(),
);
