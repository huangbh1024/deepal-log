import 'package:deepal_log/features/energy/domain/energy_models.dart';
import 'package:deepal_log/features/energy/domain/energy_presenter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('largestRemainderPercents', () {
    test('开销构成各项百分比与设计稿一致且总和为 100', () {
      final percents = largestRemainderPercents([
        25600,
        28000,
        14800,
        11200,
        7000,
        3000,
      ]);

      expect(percents, [29, 31, 17, 12, 8, 3]);
      expect(percents.fold<int>(0, (sum, value) => sum + value), 100);
    });

    test('余数相同时按原顺序补位', () {
      expect(largestRemainderPercents([1, 1, 1]), [34, 33, 33]);
    });

    test('全为 0 时返回全 0，不除零', () {
      expect(largestRemainderPercents([0, 0, 0]), [0, 0, 0]);
    });

    test('负数金额抛 ArgumentError', () {
      expect(() => largestRemainderPercents([-1, 2]), throwsArgumentError);
    });
  });

  group('expensePercents / expenseFraction', () {
    const breakdown = ExpenseBreakdown(
      totalCents: 89600,
      items: [
        ExpenseItem(category: ExpenseCategory.charging, amountCents: 25600),
        ExpenseItem(category: ExpenseCategory.maintenance, amountCents: 28000),
        ExpenseItem(category: ExpenseCategory.parking, amountCents: 14800),
        ExpenseItem(category: ExpenseCategory.toll, amountCents: 11200),
        ExpenseItem(category: ExpenseCategory.carWash, amountCents: 7000),
        ExpenseItem(category: ExpenseCategory.other, amountCents: 3000),
      ],
    );

    test('六类开销换算为 29/31/17/12/8/3', () {
      expect(expensePercents(breakdown), [29, 31, 17, 12, 8, 3]);
    });

    test('环图占比按金额 / 总额计算', () {
      final fraction = expenseFraction(breakdown.items.first, 89600);
      expect(fraction, closeTo(25600 / 89600, 1e-9));
      expect(expenseFraction(breakdown.items.first, 0), 0);
    });
  });

  group('周期与文案', () {
    const periods = [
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
    ];

    test('默认选中 30 天，缺失时退回第一条', () {
      expect(initialTrendRange(periods), TrendRange.thirtyDays);
      expect(initialTrendRange([periods.first]), TrendRange.sevenDays);
      expect(trendPeriodFor(periods, TrendRange.thirtyDays)?.totalCents, 89600);
      expect(trendPeriodFor(periods, TrendRange.oneYear), isNull);
    });

    test('趋势对比文案区分少花与多花', () {
      expect(trendDeltaLabel(8400), '比上期少 ¥84');
      expect(trendDeltaLabel(0), '比上期少 ¥0');
      expect(trendDeltaLabel(-8400), '比上期多 ¥84');
    });

    test('金额与物理量格式化', () {
      expect(formatYuanPerKm(42), '¥0.42');
      expect(formatYuanPerKm(12), '¥0.12');
      expect(formatTirePressure(2.4), '2.40');
      expect(formatExpenseAmount(6840), '-¥68.40');
    });

    test('周期枚举文案与分类文案', () {
      expect(
        [for (final range in TrendRange.values) range.label],
        ['7天', '30天', '半年', '1年'],
      );
      expect(
        [for (final category in ExpenseCategory.values) category.label],
        ['充电', '保养', '停车', '过路费', '洗车', '其他'],
      );
    });
  });
}
