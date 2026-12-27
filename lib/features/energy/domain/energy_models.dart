// 智行能耗总览的领域模型。
//
// 约定：金额一律用整数「分」保存；距离、电耗、胎压等物理量保留 double，
// 只在展示层做格式化。

/// 趋势图可选的时间周期。
enum TrendRange { sevenDays, thirtyDays, sixMonths, oneYear }

extension TrendRangeLabel on TrendRange {
  String get label => switch (this) {
    TrendRange.sevenDays => '7天',
    TrendRange.thirtyDays => '30天',
    TrendRange.sixMonths => '半年',
    TrendRange.oneYear => '1年',
  };
}

/// 开销构成分类（顺序即环形图与图例的展示顺序）。
enum ExpenseCategory { charging, maintenance, parking, toll, carWash, other }

extension ExpenseCategoryLabel on ExpenseCategory {
  String get label => switch (this) {
    ExpenseCategory.charging => '充电',
    ExpenseCategory.maintenance => '保养',
    ExpenseCategory.parking => '停车',
    ExpenseCategory.toll => '过路费',
    ExpenseCategory.carWash => '洗车',
    ExpenseCategory.other => '其他',
  };
}

/// 最近记录的图标语义，展示层据此选图标与强调色。
enum EnergyRecordKind { supercharge, charging, parking }

class EnergyOverview {
  const EnergyOverview({
    required this.vehicle,
    required this.cost,
    required this.quickMetrics,
    required this.trendPeriods,
    required this.expenses,
    required this.recentRecords,
  });

  final VehicleStatus vehicle;
  final CostSummary cost;
  final QuickMetrics quickMetrics;
  final List<TrendPeriod> trendPeriods;
  final ExpenseBreakdown expenses;
  final List<RecentRecord> recentRecords;
}

class VehicleStatus {
  const VehicleStatus({
    required this.name,
    required this.powertrain,
    required this.online,
    required this.rangeKm,
    required this.batteryPercent,
    required this.updatedAt,
    required this.modeLabel,
    required this.location,
    required this.maintenanceDaysLeft,
    required this.maintenanceKmLeft,
    required this.unreadNotifications,
  });

  final String name;

  /// 动力类型，例如「纯电」「增程」。
  final String powertrain;
  final bool online;
  final int rangeKm;
  final int batteryPercent;
  final DateTime updatedAt;
  final String modeLabel;
  final String location;
  final int maintenanceDaysLeft;
  final int maintenanceKmLeft;
  final int unreadNotifications;

  String get statusLabel => '$powertrain · ${online ? '在线' : '离线'}';
}

class CostSummary {
  const CostSummary({
    required this.costPerKmCents,
    required this.monthOverMonthPercent,
    required this.monthCostCents,
    required this.monthKm,
    required this.electricityCostPerKmCents,
  });

  /// 综合每公里成本，单位：分 / km。
  final int costPerKmCents;

  /// 相对上月的变化百分比，负数表示下降。
  final double monthOverMonthPercent;
  final int monthCostCents;
  final int monthKm;

  /// 纯电每公里成本，单位：分 / km。
  final int electricityCostPerKmCents;
}

class QuickMetrics {
  const QuickMetrics({
    required this.todayDistanceKm,
    required this.todayConsumptionKwhPer100Km,
    required this.averageConsumptionKwhPer100Km,
    required this.chargesThisMonth,
    required this.tirePressureBar,
    required this.nextMaintenanceKm,
  });

  final double todayDistanceKm;
  final double todayConsumptionKwhPer100Km;
  final double averageConsumptionKwhPer100Km;
  final int chargesThisMonth;
  final double tirePressureBar;
  final int nextMaintenanceKm;
}

class TrendPeriod {
  const TrendPeriod({
    required this.range,
    required this.totalCents,
    required this.savedVsPreviousCents,
  });

  final TrendRange range;
  final int totalCents;

  /// 相比上一周期少花的金额；负数表示多花。
  final int savedVsPreviousCents;
}

class ExpenseBreakdown {
  const ExpenseBreakdown({required this.totalCents, required this.items});

  final int totalCents;
  final List<ExpenseItem> items;
}

class ExpenseItem {
  const ExpenseItem({required this.category, required this.amountCents});

  final ExpenseCategory category;
  final int amountCents;
}

class RecentRecord {
  const RecentRecord({
    required this.kind,
    required this.title,
    required this.occurredLabel,
    required this.detail,
    required this.amountCents,
    this.unitPriceLabel,
  });

  final EnergyRecordKind kind;
  final String title;

  /// 已按「今天 17:30 / 昨天 08:42」格式化好的发生时间。
  final String occurredLabel;

  /// 补充数量，例如「54.2 kWh」「3 小时」。
  final String detail;
  final int amountCents;

  /// 单价说明，例如「¥1.26/度」；停车等无单价时为 null。
  final String? unitPriceLabel;
}
