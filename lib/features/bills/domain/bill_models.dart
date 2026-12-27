// 账单页的领域模型。
//
// 约定：金额一律用整数「分」保存，展示时经 core/format/formatters.dart 与
// bill_presenter.dart 格式化。

/// 账单分类，对应设计稿的筛选 chips。
enum BillCategory { charge, parking, maintenance, other }

extension BillCategoryLabel on BillCategory {
  String get label => switch (this) {
    BillCategory.charge => '充电',
    BillCategory.parking => '停车',
    BillCategory.maintenance => '保养',
    BillCategory.other => '高速/洗车',
  };
}

/// 账单条目的图标 / 配色语义，决定列表行的视觉样式。
enum BillKind { supercharge, charging, parking, maintenance, toll, carWash }

/// 本月账单汇总卡的数据。
class BillMonthSummary {
  const BillMonthSummary({
    required this.month,
    required this.totalCents,
    required this.recordCount,
    required this.categories,
  });

  /// 账单月份（取当月 1 号）。
  final DateTime month;
  final int totalCents;

  /// 当月账单笔数。
  final int recordCount;
  final List<BillCategoryTotal> categories;
}

/// 汇总卡底部的分类小计，例如「充电补能 ¥256」。
class BillCategoryTotal {
  const BillCategoryTotal({required this.label, required this.amountCents});

  final String label;
  final int amountCents;
}

/// 一条账单明细。
class BillRecord {
  const BillRecord({
    required this.category,
    required this.kind,
    required this.title,
    required this.meta,
    required this.amountCents,
    this.badge,
    this.note,
  });

  final BillCategory category;
  final BillKind kind;

  /// 标题，例如「超充 · 南山科技园超充站」。
  final String title;

  /// 副标题：时间、电量或补充说明。
  final String meta;
  final int amountCents;

  /// 标题右侧的小徽标，例如「OCR」。
  final String? badge;

  /// 金额下方的补充说明，例如「¥1.26/度」「临停」。
  final String? note;
}

/// 按时间归组的账单：今天 / 昨天 / 本月更早。
class BillGroup {
  const BillGroup({required this.title, required this.records});

  /// 分组标题，例如「今天 · 6月27日」。
  final String title;
  final List<BillRecord> records;
}

/// 账单筛选选项：`category == null` 表示「全部」。
class BillFilterOption {
  const BillFilterOption({
    required this.category,
    required this.label,
    required this.count,
  });

  final BillCategory? category;
  final String label;
  final int count;
}

/// 账单页整屏数据。
class BillsOverview {
  const BillsOverview({
    required this.vehicleStatusLabel,
    required this.unreadNotifications,
    required this.summary,
    required this.groups,
  });

  final String vehicleStatusLabel;
  final int unreadNotifications;
  final BillMonthSummary summary;
  final List<BillGroup> groups;
}
