import '../domain/energy_models.dart';
import 'energy_repository.dart';

/// 本地 Mock 实现：数据取自 Stitch「智行能耗总览（融合版）」设计稿。
class MockEnergyRepository implements EnergyRepository {
  MockEnergyRepository({this.delay = const Duration(milliseconds: 300)});

  /// 模拟网络延迟；测试里传 [Duration.zero] 让 `pumpAndSettle` 立即结束。
  final Duration delay;

  @override
  Future<EnergyOverview> fetchOverview() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    return _overview;
  }

  static final _overview = EnergyOverview(
    vehicle: VehicleStatus(
      name: '苍蝇一号',
      powertrain: '纯电',
      online: true,
      rangeKm: 486,
      batteryPercent: 82,
      updatedAt: DateTime(2026, 12, 27, 10, 25),
      modeLabel: '纯电模式',
      location: '佛山狮山',
      maintenanceDaysLeft: 103,
      maintenanceKmLeft: 10910,
      unreadNotifications: 12,
    ),
    cost: const CostSummary(
      costPerKmCents: 42,
      monthOverMonthPercent: -8.2,
      monthCostCents: 89600,
      monthKm: 2140,
      electricityCostPerKmCents: 12,
    ),
    quickMetrics: const QuickMetrics(
      todayDistanceKm: 34.6,
      todayConsumptionKwhPer100Km: 13.8,
      averageConsumptionKwhPer100Km: 13.8,
      chargesThisMonth: 6,
      tirePressureBar: 2.4,
      nextMaintenanceKm: 1574,
    ),
    trendPeriods: const [
      TrendPeriod(
        range: TrendRange.sevenDays,
        totalCents: 21800,
        savedVsPreviousCents: 1800,
      ),
      TrendPeriod(
        range: TrendRange.thirtyDays,
        totalCents: 89600,
        savedVsPreviousCents: 8400,
      ),
      TrendPeriod(
        range: TrendRange.sixMonths,
        totalCents: 524000,
        savedVsPreviousCents: 42000,
      ),
      TrendPeriod(
        range: TrendRange.oneYear,
        totalCents: 1048000,
        savedVsPreviousCents: 89000,
      ),
    ],
    expenses: const ExpenseBreakdown(
      totalCents: 89600,
      items: [
        ExpenseItem(category: ExpenseCategory.charging, amountCents: 25600),
        ExpenseItem(category: ExpenseCategory.maintenance, amountCents: 28000),
        ExpenseItem(category: ExpenseCategory.parking, amountCents: 14800),
        ExpenseItem(category: ExpenseCategory.toll, amountCents: 11200),
        ExpenseItem(category: ExpenseCategory.carWash, amountCents: 7000),
        ExpenseItem(category: ExpenseCategory.other, amountCents: 3000),
      ],
    ),
    recentRecords: const [
      RecentRecord(
        kind: EnergyRecordKind.supercharge,
        title: '超充 · 南山科技园超充站',
        occurredLabel: '今天 17:30',
        detail: '54.2 kWh',
        amountCents: 6840,
        unitPriceLabel: '¥1.26/度',
      ),
      RecentRecord(
        kind: EnergyRecordKind.charging,
        title: '充电 · 特来电科技园站',
        occurredLabel: '昨天 08:42',
        detail: '42.6 kWh',
        amountCents: 5110,
        unitPriceLabel: '¥1.20/度',
      ),
      RecentRecord(
        kind: EnergyRecordKind.parking,
        title: '停车费 · 万象城 B2',
        occurredLabel: '昨天 21:15',
        detail: '3 小时',
        amountCents: 2400,
      ),
    ],
  );
}
