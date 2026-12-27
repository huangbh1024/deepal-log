import 'package:deepal_log/features/bills/domain/bill_models.dart';
import 'package:deepal_log/features/bills/domain/bill_presenter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final june = DateTime(2026, 6);

  group('月份与日均', () {
    test('月份标题与笔数文案与设计稿一致', () {
      expect(formatBillMonthTitle(june), '2026年6月账单');
      expect(formatBillCountLabel(14), '共 14 笔');
    });

    test('当月天数按月份与闰年计算', () {
      expect(daysInBillingMonth(june), 30);
      expect(daysInBillingMonth(DateTime(2026, 2)), 28);
      expect(daysInBillingMonth(DateTime(2024, 2)), 29);
      expect(daysInBillingMonth(DateTime(2026, 12)), 31);
    });

    test('日均按当月天数四舍五入到分', () {
      expect(billDailyAverageCents(89600, june), 2987);
      expect(formatBillDailyAverage(89600, june), '日均 ¥29.87');
    });
  });

  group('金额与分类文案', () {
    test('账单金额带负号与两位小数', () {
      expect(formatBillAmount(6840), '-¥68.40');
      expect(formatBillAmount(28000), '-¥280.00');
    });

    test('分类文案与设计稿筛选 chips 一致', () {
      expect(
        [for (final category in BillCategory.values) category.label],
        ['充电', '停车', '保养', '高速/洗车'],
      );
    });
  });

  group('筛选与分组小计', () {
    const groups = [
      BillGroup(
        title: '今天 · 6月27日',
        records: [
          BillRecord(
            category: BillCategory.charge,
            kind: BillKind.supercharge,
            title: '超充 · 南山科技园超充站',
            meta: '17:30 · 54.2 kWh · 极氪超充',
            amountCents: 6840,
          ),
          BillRecord(
            category: BillCategory.charge,
            kind: BillKind.charging,
            title: '家充谷电 · 地下车库慢充',
            meta: '02:15 · 38.0 kWh · 谷电预约',
            amountCents: 1216,
          ),
        ],
      ),
      BillGroup(
        title: '昨天 · 6月26日',
        records: [
          BillRecord(
            category: BillCategory.parking,
            kind: BillKind.parking,
            title: '停车费 · 万象城 B2',
            meta: '21:15 · 3 小时 · 微信免密',
            amountCents: 2400,
          ),
          BillRecord(
            category: BillCategory.other,
            kind: BillKind.toll,
            title: '过路费 · 广深沿江高速',
            meta: '6月10日 · 宝安 → 南沙 · ETC',
            amountCents: 3800,
          ),
        ],
      ),
    ];

    test('筛选 chips 依次为全部与四个分类并带数量', () {
      final filters = buildBillFilters(groups);

      expect(
        [for (final option in filters) formatBillFilterLabel(option)],
        ['全部 (4)', '充电 (2)', '停车 (1)', '保养 (0)', '高速/洗车 (1)'],
      );
      expect(
        [for (final option in filters) option.category],
        [
          null,
          BillCategory.charge,
          BillCategory.parking,
          BillCategory.maintenance,
          BillCategory.other,
        ],
      );
    });

    test('按分类筛选只保留对应明细并丢弃空分组', () {
      final parking = filterBillGroups(groups, BillCategory.parking);

      expect(parking, hasLength(1));
      expect(parking.single.title, '昨天 · 6月26日');
      expect(parking.single.records.single.title, '停车费 · 万象城 B2');

      expect(filterBillGroups(groups, BillCategory.maintenance), isEmpty);
      expect(filterBillGroups(groups, null), same(groups));
    });

    test('分组小计等于组内金额之和', () {
      expect(billGroupTotalCents(groups.first), 8056);
      expect(formatBillGroupExpense(groups.first), '支出 ¥80.56');
      expect(formatBillGroupExpense(groups.last), '支出 ¥62.00');
    });
  });
}
