import 'package:deepal_log/features/stats/domain/stats_models.dart';
import 'package:deepal_log/features/stats/domain/stats_presenter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const daily = [
    DailyConsumptionPoint(label: '一', kwhPer100Km: 13.2),
    DailyConsumptionPoint(label: '二', kwhPer100Km: 12.8),
    DailyConsumptionPoint(label: '三', kwhPer100Km: 15.4),
    DailyConsumptionPoint(label: '四', kwhPer100Km: 12.1),
    DailyConsumptionPoint(label: '五', kwhPer100Km: 13.9),
    DailyConsumptionPoint(label: '六', kwhPer100Km: 15.1),
    DailyConsumptionPoint(label: '日', kwhPer100Km: 14.0),
  ];

  const charging = ChargingStructure(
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
  );

  group('主卡文案', () {
    test('电耗、达成率、排名徽标与三项汇总与设计稿一致', () {
      expect(formatConsumptionValue(13.8), '13.8');
      expect(formatAchievementValue(91.4), '91.4%');
      expect(formatBetterThanLabel(82), '优于 82% 同车型');
      expect(formatTotalKmValue(2140), '2,140');
      expect(formatRegenValue(42.6), '+42.6');
      expect(formatRegenValue(512.0), '+512');
      expect(formatTotalKwhValue(295.3), '295.3');
      expect(formatTotalKwhValue(3628), '3,628');
    });

    test('参考线说明与拆解合计文案', () {
      expect(formatReferenceHint(14.5), '虚线为官标参考值 14.5 kWh/100km');
      expect(formatTotalEnergyLabel(295.3), '总计 295.3 kWh');
      expect(formatTotalEnergyLabel(3628), '总计 3,628 kWh');
    });
  });

  group('拆解项', () {
    test('数值单位随拆解项后缀变化', () {
      const commute = EnergySplitItem(
        kind: EnergySplitKind.commute,
        label: '城市通勤驱动',
        value: 12.4,
        unit: EnergySplitUnit.per100Km,
        percent: 58,
      );
      const climate = EnergySplitItem(
        kind: EnergySplitKind.climate,
        label: '空调与座舱温控',
        value: 26.6,
        unit: EnergySplitUnit.kwh,
        percent: 9,
      );

      expect(formatSplitMetric(commute), '12.4 kWh/100km');
      expect(formatSplitMetric(climate), '26.6 kWh');
    });
  });

  group('补能结构', () {
    test('电量整数不带小数，非整数保留一位', () {
      expect(formatChargingKwh(148), '148');
      expect(formatChargingKwh(34.3), '34.3');
      expect(formatChargingKwh(1818.4), '1,818.4');
    });

    test('每度电单价保留两位小数', () {
      expect(formatPricePerKwh(32), '¥0.32/度');
      expect(formatPricePerKwh(126), '¥1.26/度');
      expect(formatPricePerKwh(85), '¥0.85/度');
    });

    test('谷电占比按电量取整，空列表返回 0', () {
      expect(valleySharePercent(charging), 50);
      expect(formatValleyShareLabel(50), '谷电占比 50%');
      expect(
        valleySharePercent(const ChargingStructure(items: [], savedCents: 0)),
        0,
      );
    });

    test('省钱条标题跟随所选周期', () {
      expect(formatSavingsTitle(StatsPeriod.week), '夜间错峰家充本周已为您节省');
      expect(formatSavingsTitle(StatsPeriod.month), '夜间错峰家充本月已为您节省');
      expect(formatSavingsTitle(StatsPeriod.halfYear), '夜间错峰家充近半年已为您节省');
      expect(formatSavingsTitle(StatsPeriod.year), '夜间错峰家充全年已为您节省');
    });
  });

  group('每日电耗柱状图', () {
    test('最低电耗与徽标文案', () {
      expect(minConsumption(daily), 12.1);
      expect(formatMinConsumptionBadge(daily), '最低 12.1');
    });

    test('柱高归一化：最低为 0、最高为 1、其余线性插值', () {
      expect(consumptionFraction(12.1, daily), 0);
      expect(consumptionFraction(15.4, daily), 1);
      expect(consumptionFraction(13.2, daily), closeTo(1.1 / 3.3, 0.0001));
      expect(consumptionFraction(99, daily), 1);
      expect(consumptionFraction(1, daily), 0);
    });

    test('柱高归一化：全部相同或没有数据时取中间值', () {
      expect(
        consumptionFraction(13, const [
          DailyConsumptionPoint(label: '一', kwhPer100Km: 13),
          DailyConsumptionPoint(label: '二', kwhPer100Km: 13),
        ]),
        0.5,
      );
      expect(consumptionFraction(13, const []), 0.5);
    });

    test('配色语义：最低为主色，高于参考值为超标，其余默认', () {
      DailyBarTone toneOf(double value) => dailyBarTone(
        point: daily.firstWhere((point) => point.kwhPer100Km == value),
        points: daily,
        referenceKwhPer100Km: 14.5,
      );

      expect(toneOf(12.1), DailyBarTone.best);
      expect(toneOf(15.4), DailyBarTone.above);
      expect(toneOf(15.1), DailyBarTone.above);
      expect(toneOf(13.2), DailyBarTone.normal);
      expect(toneOf(14.0), DailyBarTone.normal);
    });
  });

  group('周期快照', () {
    const snapshots = [
      StatsSnapshot(
        period: StatsPeriod.month,
        score: EfficiencyScore(
          kwhPer100Km: 13.8,
          wltpAchievementPercent: 91.4,
          betterThanPercent: 82,
          totalKwh: 295.3,
          totalKm: 2140,
          regenKwh: 42.6,
        ),
        daily: [],
        splits: [],
        charging: ChargingStructure(items: [], savedCents: 0),
      ),
    ];

    test('按周期取快照，缺失返回 null', () {
      expect(
        snapshotFor(snapshots, StatsPeriod.month)?.period,
        StatsPeriod.month,
      );
      expect(snapshotFor(snapshots, StatsPeriod.year), isNull);
    });
  });
}
