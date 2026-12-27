import '../domain/bill_models.dart';
import 'bill_repository.dart';

/// 本地 Mock 实现：数据取自 Stitch「智行账单」设计稿。
class MockBillRepository implements BillRepository {
  MockBillRepository({this.delay = const Duration(milliseconds: 300)});

  /// 模拟网络延迟；测试里传 [Duration.zero] 让 `pumpAndSettle` 立即结束。
  final Duration delay;

  @override
  Future<BillsOverview> fetchOverview() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    return _overview;
  }

  static final _overview = BillsOverview(
    vehicleStatusLabel: '纯电 · 在线',
    unreadNotifications: 12,
    summary: BillMonthSummary(
      month: DateTime(2026, 6),
      totalCents: 89600,
      recordCount: 14,
      categories: const [
        BillCategoryTotal(label: '充电补能', amountCents: 25600),
        BillCategoryTotal(label: '维保检测', amountCents: 28000),
        BillCategoryTotal(label: '停车/高速', amountCents: 36000),
      ],
    ),
    groups: const [
      BillGroup(
        title: '今天 · 6月27日',
        records: [
          BillRecord(
            category: BillCategory.charge,
            kind: BillKind.supercharge,
            title: '超充 · 南山科技园超充站',
            meta: '17:30 · 54.2 kWh · 极氪超充',
            amountCents: 6840,
            badge: 'OCR',
            note: '¥1.26/度',
          ),
          BillRecord(
            category: BillCategory.charge,
            kind: BillKind.charging,
            title: '家充谷电 · 地下车库慢充',
            meta: '02:15 · 38.0 kWh · 谷电预约',
            amountCents: 1216,
            note: '¥0.32/度',
          ),
        ],
      ),
      BillGroup(
        title: '昨天 · 6月26日',
        records: [
          BillRecord(
            category: BillCategory.charge,
            kind: BillKind.charging,
            title: '充电 · 特来电科技园站',
            meta: '08:42 · 42.6 kWh · 快充桩',
            amountCents: 5110,
            note: '¥1.20/度',
          ),
          BillRecord(
            category: BillCategory.parking,
            kind: BillKind.parking,
            title: '停车费 · 万象城 B2',
            meta: '21:15 · 3 小时 · 微信免密',
            amountCents: 2400,
            note: '临停',
          ),
        ],
      ),
      BillGroup(
        title: '本月更早记录',
        records: [
          BillRecord(
            category: BillCategory.maintenance,
            kind: BillKind.maintenance,
            title: '保养 · 极氪家常规检测',
            meta: '6月12日 · 空调滤芯 + 制动液',
            amountCents: 28000,
            note: '维保',
          ),
          BillRecord(
            category: BillCategory.other,
            kind: BillKind.toll,
            title: '过路费 · 广深沿江高速',
            meta: '6月10日 · 宝安 → 南沙 · ETC',
            amountCents: 3800,
            note: 'ETC',
          ),
          BillRecord(
            category: BillCategory.other,
            kind: BillKind.carWash,
            title: '洗车 · 精洗打蜡',
            meta: '6月08日 · 车友会合作门店',
            amountCents: 7000,
            note: '洗美',
          ),
        ],
      ),
    ],
  );
}
