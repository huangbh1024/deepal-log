import '../../../core/format/formatters.dart';
import 'energy_models.dart';

/// 能耗总览的纯函数集合：百分比分配、文案格式化、周期选择。
/// 不依赖 Flutter，可直接单测。

/// 每公里成本，例如 42 分 → `¥0.42`。
String formatYuanPerKm(int cents) => '¥${(cents / 100).toStringAsFixed(2)}';

/// 胎压保留两位小数，例如 `2.40`。
String formatTirePressure(double bar) => bar.toStringAsFixed(2);

/// 记录支出金额，例如 6840 分 → `-¥68.40`。
String formatExpenseAmount(int cents) => '-${formatYuanDetail(cents)}';

/// 趋势对比文案，例如 8400 分 → `比上期少 ¥84`。
String trendDeltaLabel(int savedVsPreviousCents) {
  if (savedVsPreviousCents >= 0) {
    return '比上期少 ${formatYuanCompact(savedVsPreviousCents)}';
  }
  return '比上期多 ${formatYuanCompact(-savedVsPreviousCents)}';
}

/// 最大余数法：把各项整数金额换算成总和恰为 100 的百分比。
///
/// 先取下取整，再按小数余数从大到小依次补 1；余数相同时按原顺序，
/// 保证结果稳定可测。全为 0 时返回全 0。
List<int> largestRemainderPercents(List<int> parts) {
  if (parts.any((value) => value < 0)) {
    throw ArgumentError.value(parts, 'parts', '金额不能为负数');
  }
  final total = parts.fold<int>(0, (sum, value) => sum + value);
  if (total <= 0) {
    return List<int>.filled(parts.length, 0);
  }

  final exact = [for (final value in parts) value / total * 100];
  final result = [for (final value in exact) value.floor()];
  var remaining = 100 - result.fold<int>(0, (sum, value) => sum + value);
  final order = List<int>.generate(parts.length, (index) => index)
    ..sort((a, b) {
      final byRemainder = (exact[b] - result[b]).compareTo(
        exact[a] - result[a],
      );
      return byRemainder != 0 ? byRemainder : a.compareTo(b);
    });

  for (var i = 0; i < order.length && remaining > 0; i++, remaining--) {
    result[order[i]] += 1;
  }
  return result;
}

/// 开销构成各项的整数百分比（总和 100）。
List<int> expensePercents(ExpenseBreakdown breakdown) =>
    largestRemainderPercents([
      for (final item in breakdown.items) item.amountCents,
    ]);

/// 某一项在环形图中的占比，0~1；总额为 0 时返回 0。
double expenseFraction(ExpenseItem item, int totalCents) =>
    totalCents <= 0 ? 0 : item.amountCents / totalCents;

/// 按时间范围取趋势数据；找不到时返回 null。
TrendPeriod? trendPeriodFor(List<TrendPeriod> periods, TrendRange range) {
  for (final period in periods) {
    if (period.range == range) {
      return period;
    }
  }
  return null;
}

/// 默认展示「30天」；数据缺少该周期时退回第一条。
TrendRange initialTrendRange(List<TrendPeriod> periods) =>
    trendPeriodFor(periods, TrendRange.thirtyDays)?.range ??
    periods.first.range;
