// 统计页的领域模型。
//
// 约定：电耗单位 kWh/100km、电量单位 kWh、里程单位 km，均用 double 保存；
// 百分比在模型里保存 0~100 的数值，只在展示层拼 `%`；金额一律用整数「分」。

/// 统计页可选的时间周期（顺序即切换条的展示顺序）。
enum StatsPeriod { week, month, halfYear, year }

extension StatsPeriodLabel on StatsPeriod {
  String get label => switch (this) {
    StatsPeriod.week => '本周',
    StatsPeriod.month => '本月',
    StatsPeriod.halfYear => '近半年',
    StatsPeriod.year => '全年',
  };
}

/// 每日电耗柱状图的单根柱子。
class DailyConsumptionPoint {
  const DailyConsumptionPoint({required this.label, required this.kwhPer100Km});

  /// 横轴标签：周一至周日简写为「一」…「日」。
  final String label;
  final double kwhPer100Km;
}

/// 主卡：平均百公里电耗 + WLTP 续航达成率 + 三项周期汇总。
class EfficiencyScore {
  const EfficiencyScore({
    required this.kwhPer100Km,
    required this.wltpAchievementPercent,
    required this.betterThanPercent,
    required this.totalKwh,
    required this.totalKm,
    required this.regenKwh,
  });

  final double kwhPer100Km;
  final double wltpAchievementPercent;

  /// 优于同车型的百分比，整数。
  final int betterThanPercent;
  final double totalKwh;
  final int totalKm;

  /// 动能回收电量，恒为非负，展示时带 `+` 号。
  final double regenKwh;
}

/// 场景与系统能耗拆解项的图标 / 配色语义。
enum EnergySplitKind { commute, highway, climate, sentry }

/// 拆解项的数值单位：百公里电耗或绝对电量。
enum EnergySplitUnit { per100Km, kwh }

extension EnergySplitUnitSuffix on EnergySplitUnit {
  String get suffix => switch (this) {
    EnergySplitUnit.per100Km => 'kWh/100km',
    EnergySplitUnit.kwh => 'kWh',
  };
}

class EnergySplitItem {
  const EnergySplitItem({
    required this.kind,
    required this.label,
    required this.value,
    required this.unit,
    required this.percent,
  });

  final EnergySplitKind kind;
  final String label;
  final double value;
  final EnergySplitUnit unit;

  /// 占周期总能耗的整数百分比。
  final int percent;
}

/// 补能方式语义，决定卡片底色与图标的强调色。
enum ChargingMethodKind { homeValley, publicFast, destinationSlow }

class ChargingMethodItem {
  const ChargingMethodItem({
    required this.kind,
    required this.label,
    required this.kwh,
    required this.priceCentsPerKwh,
  });

  final ChargingMethodKind kind;
  final String label;
  final double kwh;

  /// 单价，单位：分 / 度。
  final int priceCentsPerKwh;
}

class ChargingStructure {
  const ChargingStructure({required this.items, required this.savedCents});

  final List<ChargingMethodItem> items;

  /// 错峰家充在当前周期内节省的金额（分）。
  final int savedCents;
}

/// 一个时间周期的完整统计数据。
class StatsSnapshot {
  const StatsSnapshot({
    required this.period,
    required this.score,
    required this.daily,
    required this.splits,
    required this.charging,
  });

  final StatsPeriod period;
  final EfficiencyScore score;
  final List<DailyConsumptionPoint> daily;
  final List<EnergySplitItem> splits;
  final ChargingStructure charging;
}

/// 统计页整屏数据。
class StatsOverview {
  const StatsOverview({
    required this.vehicleStatusLabel,
    required this.unreadNotifications,
    required this.referenceKwhPer100Km,
    required this.defaultPeriod,
    required this.snapshots,
  });

  final String vehicleStatusLabel;
  final int unreadNotifications;

  /// 官标参考电耗（设计稿柱状图里的虚线），整车固定，不随周期变化。
  final double referenceKwhPer100Km;
  final StatsPeriod defaultPeriod;
  final List<StatsSnapshot> snapshots;
}
