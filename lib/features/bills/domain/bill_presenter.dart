import '../../../core/format/formatters.dart';
import 'bill_models.dart';

/// 账单页的纯函数集合：标题、日均、金额、筛选与分组小计。
/// 不依赖 Flutter，可直接单测。

/// 月份标题：`2026年6月账单`。
String formatBillMonthTitle(DateTime month) => '${formatMonthLabel(month)}账单';

/// 笔数徽标：`共 14 笔`。
String formatBillCountLabel(int count) => '共 $count 笔';

/// 账单金额：`-¥68.40`。
String formatBillAmount(int cents) => '-${formatYuanDetail(cents)}';

/// 当月天数，用于计算日均支出。
int daysInBillingMonth(DateTime month) =>
    DateTime(month.year, month.month + 1, 0).day;

/// 日均支出：本月总额按当月天数四舍五入到分。
int billDailyAverageCents(int totalCents, DateTime month) =>
    (totalCents / daysInBillingMonth(month)).round();

/// 日均文案：`日均 ¥29.87`。
String formatBillDailyAverage(int totalCents, DateTime month) =>
    '日均 ${formatYuanDetail(billDailyAverageCents(totalCents, month))}';

/// 分组小计：组内各条金额之和。
int billGroupTotalCents(BillGroup group) =>
    group.records.fold<int>(0, (sum, record) => sum + record.amountCents);

/// 分组小计文案：`支出 ¥80.56`。
String formatBillGroupExpense(BillGroup group) =>
    '支出 ${formatYuanDetail(billGroupTotalCents(group))}';

/// 生成筛选 chips：「全部」+ 各分类，数量取全部账单。
List<BillFilterOption> buildBillFilters(List<BillGroup> groups) {
  final records = [for (final group in groups) ...group.records];
  return [
    BillFilterOption(category: null, label: '全部', count: records.length),
    for (final category in BillCategory.values)
      BillFilterOption(
        category: category,
        label: category.label,
        count: records.where((record) => record.category == category).length,
      ),
  ];
}

/// 筛选选项文案：`全部 (7)` / `充电 (3)`。
String formatBillFilterLabel(BillFilterOption option) =>
    '${option.label} (${option.count})';

/// 按分类筛选：`null` 返回原列表，空分组会被丢弃。
List<BillGroup> filterBillGroups(
  List<BillGroup> groups,
  BillCategory? category,
) {
  if (category == null) {
    return groups;
  }
  return [
    for (final group in groups)
      if (group.records.any((record) => record.category == category))
        BillGroup(
          title: group.title,
          records: [
            for (final record in group.records)
              if (record.category == category) record,
          ],
        ),
  ];
}
