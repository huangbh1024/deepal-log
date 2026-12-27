import 'dart:math' as math;

import '../../../core/format/formatters.dart';
import 'stats_models.dart';

/// 统计页的纯函数集合：数值格式化、柱高归一化与周期选择。
/// 不依赖 Flutter，可直接单测。

/// 百公里电耗数值，例如 `13.8`。
String formatConsumptionValue(double kwhPer100Km) =>
    formatOneDecimal(kwhPer100Km);

/// WLTP 续航达成率，例如 `91.4%`。
String formatAchievementValue(double percent) =>
    '${percent.toStringAsFixed(1)}%';

/// 同级排名徽标：`优于 82% 同车型`。
String formatBetterThanLabel(int percent) => '优于 $percent% 同车型';

/// 统计里程，例如 `2,140`。
String formatTotalKmValue(int km) => formatCount(km);

/// 动能回收电量，例如 `+42.6`。
String formatRegenValue(double kwh) => '+${formatDecimalCompact(kwh)}';

/// 总用电量数值，例如 `295.3` / `3,628`。
String formatTotalKwhValue(double kwh) => formatDecimalCompact(kwh);

/// 参考线说明：`虚线为官标参考值 14.5 kWh/100km`。
String formatReferenceHint(double referenceKwhPer100Km) =>
    '虚线为官标参考值 ${formatOneDecimal(referenceKwhPer100Km)} kWh/100km';

/// 拆解卡右上角合计：`总计 295.3 kWh`。
String formatTotalEnergyLabel(double totalKwh) =>
    '总计 ${formatDecimalCompact(totalKwh)} kWh';

/// 拆解项右侧数值：`12.4 kWh/100km` / `26.6 kWh`。
String formatSplitMetric(EnergySplitItem item) =>
    '${formatOneDecimal(item.value)} ${item.unit.suffix}';

/// 补能电量：整数不带小数（`148`），否则保留一位（`34.3`）。
String formatChargingKwh(double kwh) => formatDecimalCompact(kwh);

/// 每度电单价：`¥0.32/度`。
String formatPricePerKwh(int cents) => '${formatYuanDetail(cents)}/度';

/// 谷电占比：谷电电量占全部补能电量的整数百分比；总量为 0 时返回 0。
int valleySharePercent(ChargingStructure charging) {
  final total = charging.items.fold<double>(0, (sum, item) => sum + item.kwh);
  if (total <= 0) {
    return 0;
  }
  final valley = charging.items
      .where((item) => item.kind == ChargingMethodKind.homeValley)
      .fold<double>(0, (sum, item) => sum + item.kwh);
  return (valley / total * 100).round();
}

/// 谷电占比胶囊：`谷电占比 50%`。
String formatValleyShareLabel(int percent) => '谷电占比 $percent%';

/// 省钱条标题：`夜间错峰家充本月已为您节省`。
String formatSavingsTitle(StatsPeriod period) => '夜间错峰家充${period.label}已为您节省';

/// 周期内最低日电耗。
double minConsumption(List<DailyConsumptionPoint> points) {
  var lowest = double.infinity;
  for (final point in points) {
    lowest = math.min(lowest, point.kwhPer100Km);
  }
  return lowest;
}

/// 最低电耗徽标：`最低 12.1`。
String formatMinConsumptionBadge(List<DailyConsumptionPoint> points) =>
    '最低 ${formatOneDecimal(minConsumption(points))}';

/// 柱高归一化：0 表示周期内最低电耗，1 表示最高；全部相同或为空时返回 0.5。
double consumptionFraction(double value, List<DailyConsumptionPoint> points) {
  if (points.isEmpty) {
    return 0.5;
  }
  var lowest = double.infinity;
  var highest = double.negativeInfinity;
  for (final point in points) {
    lowest = math.min(lowest, point.kwhPer100Km);
    highest = math.max(highest, point.kwhPer100Km);
  }
  final span = highest - lowest;
  if (span <= 0) {
    return 0.5;
  }
  return ((value - lowest) / span).clamp(0.0, 1.0).toDouble();
}

/// 柱子的配色语义：最低的一根高亮为主色，高于官标参考值的标为超标。
enum DailyBarTone { normal, above, best }

/// 判定某根柱子的配色语义；最低电耗优先于超标判定。
DailyBarTone dailyBarTone({
  required DailyConsumptionPoint point,
  required List<DailyConsumptionPoint> points,
  required double referenceKwhPer100Km,
}) {
  if (points.isNotEmpty && point.kwhPer100Km <= minConsumption(points)) {
    return DailyBarTone.best;
  }
  if (point.kwhPer100Km > referenceKwhPer100Km) {
    return DailyBarTone.above;
  }
  return DailyBarTone.normal;
}

/// 按周期取快照；找不到时返回 null。
StatsSnapshot? snapshotFor(List<StatsSnapshot> snapshots, StatsPeriod period) {
  for (final snapshot in snapshots) {
    if (snapshot.period == period) {
      return snapshot;
    }
  }
  return null;
}
