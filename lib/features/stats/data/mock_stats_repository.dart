import '../domain/stats_models.dart';
import 'stats_repository.dart';

/// 本地 Mock 实现：默认周期（本月）的数据取自 Stitch「能耗趋势统计」设计稿，
/// 其余周期按设计稿切换条给出的主卡数值补全为同构快照。
class MockStatsRepository implements StatsRepository {
  MockStatsRepository({this.delay = const Duration(milliseconds: 300)});

  /// 模拟网络延迟；测试里传 [Duration.zero] 让 `pumpAndSettle` 立即结束。
  final Duration delay;

  @override
  Future<StatsOverview> fetchOverview() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    return _overview;
  }

  static const _overview = StatsOverview(
    vehicleStatusLabel: '纯电 · 在线',
    unreadNotifications: 12,
    referenceKwhPer100Km: 14.5,
    defaultPeriod: StatsPeriod.month,
    snapshots: [_week, _month, _halfYear, _year],
  );

  static const _week = StatsSnapshot(
    period: StatsPeriod.week,
    score: EfficiencyScore(
      kwhPer100Km: 13.5,
      wltpAchievementPercent: 92.8,
      betterThanPercent: 88,
      totalKwh: 68.4,
      totalKm: 506,
      regenKwh: 10.2,
    ),
    daily: _recentWeekDaily,
    splits: [
      EnergySplitItem(
        kind: EnergySplitKind.commute,
        label: '城市通勤驱动',
        value: 12.4,
        unit: EnergySplitUnit.per100Km,
        percent: 58,
      ),
      EnergySplitItem(
        kind: EnergySplitKind.highway,
        label: '高速巡航驱动',
        value: 16.2,
        unit: EnergySplitUnit.per100Km,
        percent: 29,
      ),
      EnergySplitItem(
        kind: EnergySplitKind.climate,
        label: '空调与座舱温控',
        value: 6.2,
        unit: EnergySplitUnit.kwh,
        percent: 9,
      ),
      EnergySplitItem(
        kind: EnergySplitKind.sentry,
        label: '哨兵与驻车待机',
        value: 2.7,
        unit: EnergySplitUnit.kwh,
        percent: 4,
      ),
    ],
    charging: ChargingStructure(
      items: [
        ChargingMethodItem(
          kind: ChargingMethodKind.homeValley,
          label: '家充谷电',
          kwh: 34.3,
          priceCentsPerKwh: 32,
        ),
        ChargingMethodItem(
          kind: ChargingMethodKind.publicFast,
          label: '公共超充',
          kwh: 24.3,
          priceCentsPerKwh: 126,
        ),
        ChargingMethodItem(
          kind: ChargingMethodKind.destinationSlow,
          label: '目的地慢充',
          kwh: 9.8,
          priceCentsPerKwh: 85,
        ),
      ],
      savedCents: 2742,
    ),
  );

  static const _month = StatsSnapshot(
    period: StatsPeriod.month,
    score: EfficiencyScore(
      kwhPer100Km: 13.8,
      wltpAchievementPercent: 91.4,
      betterThanPercent: 82,
      totalKwh: 295.3,
      totalKm: 2140,
      regenKwh: 42.6,
    ),
    daily: _recentWeekDaily,
    splits: [
      EnergySplitItem(
        kind: EnergySplitKind.commute,
        label: '城市通勤驱动',
        value: 12.4,
        unit: EnergySplitUnit.per100Km,
        percent: 58,
      ),
      EnergySplitItem(
        kind: EnergySplitKind.highway,
        label: '高速巡航驱动',
        value: 16.2,
        unit: EnergySplitUnit.per100Km,
        percent: 29,
      ),
      EnergySplitItem(
        kind: EnergySplitKind.climate,
        label: '空调与座舱温控',
        value: 26.6,
        unit: EnergySplitUnit.kwh,
        percent: 9,
      ),
      EnergySplitItem(
        kind: EnergySplitKind.sentry,
        label: '哨兵与驻车待机',
        value: 11.8,
        unit: EnergySplitUnit.kwh,
        percent: 4,
      ),
    ],
    charging: ChargingStructure(
      items: [
        ChargingMethodItem(
          kind: ChargingMethodKind.homeValley,
          label: '家充谷电',
          kwh: 148,
          priceCentsPerKwh: 32,
        ),
        ChargingMethodItem(
          kind: ChargingMethodKind.publicFast,
          label: '公共超充',
          kwh: 105,
          priceCentsPerKwh: 126,
        ),
        ChargingMethodItem(
          kind: ChargingMethodKind.destinationSlow,
          label: '目的地慢充',
          kwh: 42,
          priceCentsPerKwh: 85,
        ),
      ],
      savedCents: 11840,
    ),
  );

  static const _halfYear = StatsSnapshot(
    period: StatsPeriod.halfYear,
    score: EfficiencyScore(
      kwhPer100Km: 14.2,
      wltpAchievementPercent: 88.9,
      betterThanPercent: 76,
      totalKwh: 1794,
      totalKm: 12630,
      regenKwh: 248.5,
    ),
    daily: [
      DailyConsumptionPoint(label: '一', kwhPer100Km: 14.6),
      DailyConsumptionPoint(label: '二', kwhPer100Km: 14.1),
      DailyConsumptionPoint(label: '三', kwhPer100Km: 15.3),
      DailyConsumptionPoint(label: '四', kwhPer100Km: 13.7),
      DailyConsumptionPoint(label: '五', kwhPer100Km: 14.9),
      DailyConsumptionPoint(label: '六', kwhPer100Km: 15.6),
      DailyConsumptionPoint(label: '日', kwhPer100Km: 14.2),
    ],
    splits: [
      EnergySplitItem(
        kind: EnergySplitKind.commute,
        label: '城市通勤驱动',
        value: 14.0,
        unit: EnergySplitUnit.per100Km,
        percent: 55,
      ),
      EnergySplitItem(
        kind: EnergySplitKind.highway,
        label: '高速巡航驱动',
        value: 16.8,
        unit: EnergySplitUnit.per100Km,
        percent: 30,
      ),
      EnergySplitItem(
        kind: EnergySplitKind.climate,
        label: '空调与座舱温控',
        value: 197.3,
        unit: EnergySplitUnit.kwh,
        percent: 11,
      ),
      EnergySplitItem(
        kind: EnergySplitKind.sentry,
        label: '哨兵与驻车待机',
        value: 71.8,
        unit: EnergySplitUnit.kwh,
        percent: 4,
      ),
    ],
    charging: ChargingStructure(
      items: [
        ChargingMethodItem(
          kind: ChargingMethodKind.homeValley,
          label: '家充谷电',
          kwh: 899.2,
          priceCentsPerKwh: 32,
        ),
        ChargingMethodItem(
          kind: ChargingMethodKind.publicFast,
          label: '公共超充',
          kwh: 638,
          priceCentsPerKwh: 126,
        ),
        ChargingMethodItem(
          kind: ChargingMethodKind.destinationSlow,
          label: '目的地慢充',
          kwh: 256.8,
          priceCentsPerKwh: 85,
        ),
      ],
      savedCents: 71930,
    ),
  );

  static const _year = StatsSnapshot(
    period: StatsPeriod.year,
    score: EfficiencyScore(
      kwhPer100Km: 14.4,
      wltpAchievementPercent: 87.6,
      betterThanPercent: 71,
      totalKwh: 3628,
      totalKm: 25190,
      regenKwh: 512.0,
    ),
    daily: [
      DailyConsumptionPoint(label: '一', kwhPer100Km: 14.8),
      DailyConsumptionPoint(label: '二', kwhPer100Km: 15.2),
      DailyConsumptionPoint(label: '三', kwhPer100Km: 14.3),
      DailyConsumptionPoint(label: '四', kwhPer100Km: 14.0),
      DailyConsumptionPoint(label: '五', kwhPer100Km: 15.5),
      DailyConsumptionPoint(label: '六', kwhPer100Km: 14.9),
      DailyConsumptionPoint(label: '日', kwhPer100Km: 15.1),
    ],
    splits: [
      EnergySplitItem(
        kind: EnergySplitKind.commute,
        label: '城市通勤驱动',
        value: 14.4,
        unit: EnergySplitUnit.per100Km,
        percent: 54,
      ),
      EnergySplitItem(
        kind: EnergySplitKind.highway,
        label: '高速巡航驱动',
        value: 17.1,
        unit: EnergySplitUnit.per100Km,
        percent: 30,
      ),
      EnergySplitItem(
        kind: EnergySplitKind.climate,
        label: '空调与座舱温控',
        value: 435.4,
        unit: EnergySplitUnit.kwh,
        percent: 12,
      ),
      EnergySplitItem(
        kind: EnergySplitKind.sentry,
        label: '哨兵与驻车待机',
        value: 145.1,
        unit: EnergySplitUnit.kwh,
        percent: 4,
      ),
    ],
    charging: ChargingStructure(
      items: [
        ChargingMethodItem(
          kind: ChargingMethodKind.homeValley,
          label: '家充谷电',
          kwh: 1818.4,
          priceCentsPerKwh: 32,
        ),
        ChargingMethodItem(
          kind: ChargingMethodKind.publicFast,
          label: '公共超充',
          kwh: 1290.2,
          priceCentsPerKwh: 126,
        ),
        ChargingMethodItem(
          kind: ChargingMethodKind.destinationSlow,
          label: '目的地慢充',
          kwh: 519.4,
          priceCentsPerKwh: 85,
        ),
      ],
      savedCents: 145480,
    ),
  );

  /// 设计稿「每日电耗波动」的 7 根柱子。
  static const _recentWeekDaily = [
    DailyConsumptionPoint(label: '一', kwhPer100Km: 13.2),
    DailyConsumptionPoint(label: '二', kwhPer100Km: 12.8),
    DailyConsumptionPoint(label: '三', kwhPer100Km: 15.4),
    DailyConsumptionPoint(label: '四', kwhPer100Km: 12.1),
    DailyConsumptionPoint(label: '五', kwhPer100Km: 13.9),
    DailyConsumptionPoint(label: '六', kwhPer100Km: 15.1),
    DailyConsumptionPoint(label: '日', kwhPer100Km: 14.0),
  ];
}
