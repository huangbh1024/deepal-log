import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/bill_repository.dart';
import '../data/mock_bill_repository.dart';
import 'bill_models.dart';

/// 当前使用本地 Mock。接入真实接口时把这里换成 HttpBillRepository。
final billRepositoryProvider = Provider<BillRepository>(
  (ref) => MockBillRepository(),
);

/// 账单页数据。
///
/// - `autoDispose`：页面销毁后释放，重新进入会重新请求；
/// - 页面用 `ref.watch` 订阅，用 `ref.invalidate` 触发重试 / 刷新。
final billsOverviewProvider = FutureProvider.autoDispose<BillsOverview>(
  (ref) => ref.watch(billRepositoryProvider).fetchOverview(),
);
