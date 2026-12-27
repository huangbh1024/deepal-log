import 'package:deepal_log/features/profile/data/mock_profile_repository.dart';
import 'package:deepal_log/features/profile/data/profile_repository.dart';
import 'package:deepal_log/features/profile/domain/profile_models.dart';
import 'package:deepal_log/features/profile/domain/profile_presenter.dart';
import 'package:deepal_log/features/profile/domain/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 抛出 [StateError]（Error，不是 Exception），Riverpod 不会自动重试。
class _FailingProfileRepository implements ProfileRepository {
  @override
  Future<ProfileOverview> fetchOverview() async {
    throw StateError('离线');
  }
}

ProviderContainer _mockContainer() => ProviderContainer.test(
  overrides: [
    profileRepositoryProvider.overrideWithValue(
      MockProfileRepository(delay: Duration.zero),
    ),
  ],
);

void main() {
  test('profileOverviewProvider 通过注入的仓库取数', () async {
    final container = _mockContainer();

    final overview = await container.read(profileOverviewProvider.future);

    expect(overview.vehicleStatusLabel, '纯电 · 在线');
    expect(overview.unreadNotifications, 12);
  });

  test('车主与车辆档案与设计稿一致', () async {
    final container = _mockContainer();

    final overview = await container.read(profileOverviewProvider.future);
    final owner = overview.owner;

    expect(owner.name, '陈先生');
    expect(owner.streakDays, 128);
    expect(owner.vehicleName, '智界 S7 Pro');
    expect(owner.energyType, '纯电');
    expect(owner.plate, '粤B·D89216');
    expect(owner.totalKm, 25190);
    expect(owner.savedCents, 482000);
    expect(owner.carbonReducedKg, 3140);

    expect(overview.calibration.batteryKwh, 82);
    expect(overview.calibration.officialKwhPer100Km, 14.5);
  });

  test('月度预算与峰谷电价与设计稿一致', () async {
    final container = _mockContainer();

    final overview = await container.read(profileOverviewProvider.future);

    expect(overview.budget.spentCents, 89600);
    expect(overview.budget.budgetCents, 120000);
    expect(formatBudgetUsage(budgetUsagePercent(overview.budget)), '74.7%');

    expect(overview.rates, hasLength(2));
    final valley = overview.rates.first;
    expect(valley.kind, ElectricityRateKind.valley);
    expect(valley.label, '家充谷电');
    expect(valley.priceCentsPerKwh, 32);
    expect(valley.windowLabel, '23:00 – 07:00');

    final flat = overview.rates.last;
    expect(flat.kind, ElectricityRateKind.flat);
    expect(flat.label, '平峰电价');
    expect(flat.priceCentsPerKwh, 68);
    expect(flat.windowLabel, '07:00 – 23:00');
  });

  test('默认开关全开，管理列表三条与设计稿一致', () async {
    final container = _mockContainer();

    final overview = await container.read(profileOverviewProvider.future);

    expect(overview.preferences.autoValleyRecognition, isTrue);
    expect(overview.preferences.highPriceAlert, isTrue);
    expect(overview.preferences.ocrAutoClassify, isTrue);

    expect(
      [for (final item in overview.managementItems) item.kind],
      [
        ManagementItemKind.calibration,
        ManagementItemKind.ocrClassify,
        ManagementItemKind.backup,
      ],
    );
    expect(
      [for (final item in overview.managementItems) item.title],
      ['电池容量与 WLTP 标定', 'OCR 票据自动归类', '能耗与账单明细备份'],
    );

    expect(overview.appIdentity.name, '智行能耗 · 纯电专版');
    expect(overview.appIdentity.version, 'v2.4.0');
  });

  test('仓库异常会进入 error 状态', () async {
    final container = ProviderContainer.test(
      overrides: [
        profileRepositoryProvider.overrideWithValue(
          _FailingProfileRepository(),
        ),
      ],
    );
    // autoDispose 的 provider 需要有监听者，否则结束后会被立即释放。
    final subscription = container.listen(profileOverviewProvider, (_, _) {});

    await expectLater(
      container.read(profileOverviewProvider.future),
      throwsA(anything),
    );
    expect(container.read(profileOverviewProvider).hasError, isTrue);

    subscription.close();
  });
}
