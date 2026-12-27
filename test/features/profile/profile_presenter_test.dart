import 'package:deepal_log/features/profile/domain/profile_models.dart';
import 'package:deepal_log/features/profile/domain/profile_presenter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const owner = OwnerProfile(
    name: '陈先生',
    streakDays: 128,
    vehicleName: '智界 S7 Pro',
    energyType: '纯电',
    plate: '粤B·D89216',
    totalKm: 25190,
    savedCents: 482000,
    carbonReducedKg: 3140,
  );

  const calibration = VehicleCalibration(
    batteryKwh: 82,
    officialKwhPer100Km: 14.5,
  );

  const budget = MonthlyBudget(spentCents: 89600, budgetCents: 120000);

  const identity = AppIdentity(
    name: '智行能耗 · 纯电专版',
    version: 'v2.4.0',
    syncNote: '数据已加密同步',
    badge: '最新版',
  );

  group('车主身份卡文案', () {
    test('连续记录、车辆副标题与三项累计数据与设计稿一致', () {
      expect(formatStreakLabel(128), '连续记录 128 天');
      expect(formatVehicleSubtitle(owner), '智界 S7 Pro · 纯电 · 粤B·D89216');
      expect(formatTotalKmLabel(25190), '25,190 km');
      expect(formatSavedAmountLabel(482000), '¥4,820');
      expect(formatCarbonLabel(3140), '3,140 kg');
    });
  });

  group('月度电费预算', () {
    test('使用率与摘要与设计稿一致', () {
      expect(budgetUsagePercent(budget), closeTo(74.6667, 0.001));
      expect(formatBudgetUsage(budgetUsagePercent(budget)), '74.7%');
      expect(formatBudgetSummary(budget), '本月已使用 ¥896.00 / 预算 ¥1,200.00');
    });

    test('进度条比例限制在 0~1，预算为 0 时不除零', () {
      expect(budgetProgress(budget), closeTo(0.7467, 0.001));
      expect(
        budgetProgress(
          const MonthlyBudget(spentCents: 150000, budgetCents: 120000),
        ),
        1,
      );
      expect(
        budgetUsagePercent(
          const MonthlyBudget(spentCents: 100, budgetCents: 0),
        ),
        0,
      );
      expect(
        budgetProgress(const MonthlyBudget(spentCents: 100, budgetCents: 0)),
        0,
      );
    });
  });

  group('电价、标定与关于应用', () {
    test('电价数值与时段、标定副标题、版本说明与徽标', () {
      expect(formatRateValue(32), '¥0.32');
      expect(formatRateValue(68), '¥0.68');
      expect(
        formatCalibrationSubtitle(calibration),
        '82 kWh · 官标 14.5 kWh/100km',
      );
      expect(formatAppVersionNote(identity), '版本 v2.4.0 · 数据已加密同步');
      expect(formatOcrBadge(true), '已开启');
      expect(formatOcrBadge(false), '已关闭');
    });
  });

  group('偏好开关', () {
    const defaults = ProfilePreferences(
      autoValleyRecognition: true,
      highPriceAlert: true,
      ocrAutoClassify: true,
    );

    test('读取当前值', () {
      expect(
        preferenceValue(defaults, ProfileSwitch.autoValleyRecognition),
        isTrue,
      );
      expect(preferenceValue(defaults, ProfileSwitch.highPriceAlert), isTrue);
      expect(preferenceValue(defaults, ProfileSwitch.ocrAutoClassify), isTrue);
    });

    test('只切换目标开关，原对象保持不变', () {
      final toggled = togglePreference(defaults, ProfileSwitch.highPriceAlert);

      expect(toggled.highPriceAlert, isFalse);
      expect(toggled.autoValleyRecognition, isTrue);
      expect(toggled.ocrAutoClassify, isTrue);
      expect(defaults.highPriceAlert, isTrue);

      final restored = togglePreference(toggled, ProfileSwitch.highPriceAlert);
      expect(restored.highPriceAlert, isTrue);
    });

    test('三个开关各自独立', () {
      final toggled = togglePreference(defaults, ProfileSwitch.ocrAutoClassify);
      expect(toggled.ocrAutoClassify, isFalse);
      expect(toggled.autoValleyRecognition, isTrue);
      expect(toggled.highPriceAlert, isTrue);

      final valley = togglePreference(
        defaults,
        ProfileSwitch.autoValleyRecognition,
      );
      expect(valley.autoValleyRecognition, isFalse);
      expect(valley.highPriceAlert, isTrue);
      expect(valley.ocrAutoClassify, isTrue);
    });

    test('PATCH 增量只带改过的那一个开关', () {
      final patch = preferencePatch(ProfileSwitch.highPriceAlert, false);

      expect(patch.isEmpty, isFalse);
      expect(patch.toJson(), {'highPriceAlert': false});
      expect(preferencePatch(ProfileSwitch.ocrAutoClassify, true).toJson(), {
        'ocrAutoClassify': true,
      });
      expect(
        preferencePatch(ProfileSwitch.autoValleyRecognition, false).toJson(),
        {'autoValleyRecognition': false},
      );
    });
  });
}
