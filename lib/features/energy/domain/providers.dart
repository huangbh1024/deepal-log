import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_providers.dart';
import '../data/energy_repository.dart';
import '../data/http_energy_repository.dart';
import '../data/http_record_repository.dart';
import '../data/record_repository.dart';
import 'energy_models.dart';

/// 智行能耗总览数据仓库：走 deepal-log-api（`GET /api/energy/overview`）。
final energyRepositoryProvider = Provider<EnergyRepository>(
  (ref) => HttpEnergyRepository(ref.watch(apiClientProvider)),
);

/// 「记一笔」写入仓库：保存流水（`POST /api/records`）与 OCR 识别
/// （`POST /api/ocr/receipt`）。
final recordRepositoryProvider = Provider<RecordRepository>(
  (ref) => HttpRecordRepository(ref.watch(apiClientProvider)),
);

/// 智行能耗总览数据。
///
/// - `autoDispose`：页面销毁后释放，重新进入会重新请求；
/// - 页面用 `ref.watch` 订阅，用 `ref.invalidate` 触发重试 / 刷新。
final energyOverviewProvider = FutureProvider.autoDispose<EnergyOverview>(
  (ref) => ref.watch(energyRepositoryProvider).fetchOverview(),
);
