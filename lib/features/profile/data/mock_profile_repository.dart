import '../domain/profile_models.dart';
import 'profile_repository.dart';

/// 本地 Mock 实现：数据取自 Stitch「我的与车辆档案」设计稿。
class MockProfileRepository implements ProfileRepository {
  MockProfileRepository({this.delay = const Duration(milliseconds: 300)});

  /// 模拟网络延迟；测试里传 [Duration.zero] 让 `pumpAndSettle` 立即结束。
  final Duration delay;

  @override
  Future<ProfileOverview> fetchOverview() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    return _overview;
  }

  static const _owner = OwnerProfile(
    name: '陈先生',
    streakDays: 128,
    vehicleName: '智界 S7 Pro',
    energyType: '纯电',
    plate: '粤B·D89216',
    totalKm: 25190,
    savedCents: 482000,
    carbonReducedKg: 3140,
  );

  static const _overview = ProfileOverview(
    vehicleStatusLabel: '纯电 · 在线',
    unreadNotifications: 12,
    owner: _owner,
    calibration: VehicleCalibration(batteryKwh: 82, officialKwhPer100Km: 14.5),
    budget: MonthlyBudget(spentCents: 89600, budgetCents: 120000),
    rates: [
      ElectricityRate(
        kind: ElectricityRateKind.valley,
        label: '家充谷电',
        priceCentsPerKwh: 32,
        windowLabel: '23:00 – 07:00',
      ),
      ElectricityRate(
        kind: ElectricityRateKind.flat,
        label: '平峰电价',
        priceCentsPerKwh: 68,
        windowLabel: '07:00 – 23:00',
      ),
    ],
    preferences: ProfilePreferences(
      autoValleyRecognition: true,
      highPriceAlert: true,
      ocrAutoClassify: true,
    ),
    managementItems: [
      ManagementItem(
        kind: ManagementItemKind.calibration,
        title: '电池容量与 WLTP 标定',
        subtitle: '',
      ),
      ManagementItem(
        kind: ManagementItemKind.ocrClassify,
        title: 'OCR 票据自动归类',
        subtitle: '充电截图、停车电子发票自动识别',
      ),
      ManagementItem(
        kind: ManagementItemKind.backup,
        title: '能耗与账单明细备份',
        subtitle: '支持云端同步与年度报表归档',
      ),
    ],
    appIdentity: AppIdentity(
      name: '智行能耗 · 纯电专版',
      version: 'v2.4.0',
      syncNote: '数据已加密同步',
      badge: '最新版',
    ),
  );
}
