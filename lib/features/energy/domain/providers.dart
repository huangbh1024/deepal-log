import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/energy_repository.dart';
import '../data/mock_energy_repository.dart';
import 'energy_models.dart';

/// 当前使用本地 Mock。接入真实接口时把这里换成 HttpEnergyRepository。
final energyRepositoryProvider = Provider<EnergyRepository>(
  (ref) => MockEnergyRepository(),
);

/// 智行能耗总览数据。
///
/// - `autoDispose`：页面销毁后释放，重新进入会重新请求；
/// - 页面用 `ref.watch` 订阅，用 `ref.invalidate` 触发重试 / 刷新。
final energyOverviewProvider = FutureProvider.autoDispose<EnergyOverview>(
  (ref) => ref.watch(energyRepositoryProvider).fetchOverview(),
);
