import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_providers.dart';
import '../data/bill_repository.dart';
import '../data/http_bill_repository.dart';
import 'bill_models.dart';

/// 账单数据仓库：走 deepal-log-api（`GET /api/bills/overview`）。
final billRepositoryProvider = Provider<BillRepository>(
  (ref) => HttpBillRepository(ref.watch(apiClientProvider)),
);

/// 账单页数据。
///
/// - `autoDispose`：页面销毁后释放，重新进入会重新请求；
/// - 页面用 `ref.watch` 订阅，用 `ref.invalidate` 触发重试 / 刷新。
final billsOverviewProvider = FutureProvider.autoDispose<BillsOverview>(
  (ref) => ref.watch(billRepositoryProvider).fetchOverview(),
);
