import '../../../core/format/formatters.dart';
import 'profile_models.dart';

/// 「我的」页的纯函数集合：金额 / 百分比 / 文案格式化与开关切换。
/// 不依赖 Flutter，可直接单测。

/// 连续记录徽标：`连续记录 128 天`。
String formatStreakLabel(int days) => '连续记录 $days 天';

/// 车辆副标题：`智界 S7 Pro · 纯电 · 粤B·D89216`。
String formatVehicleSubtitle(OwnerProfile owner) =>
    '${owner.vehicleName} · ${owner.energyType} · ${owner.plate}';

/// 累计里程：`25,190 km`。
String formatTotalKmLabel(int km) => '${formatCount(km)} km';

/// 累计省钱：`¥4,820`。
String formatSavedAmountLabel(int cents) => formatYuanCompact(cents);

/// 减碳排放：`3,140 kg`。
String formatCarbonLabel(int kg) => '${formatCount(kg)} kg';

/// 月度预算使用率（0~100 的数值）；预算为 0 时按 0 处理。
double budgetUsagePercent(MonthlyBudget budget) {
  if (budget.budgetCents <= 0) {
    return 0;
  }
  return budget.spentCents / budget.budgetCents * 100;
}

/// 预算使用率胶囊：`74.7%`。
String formatBudgetUsage(double percent) => '${percent.toStringAsFixed(1)}%';

/// 预算进度条填充比例：0~1，超支时按满格显示。
double budgetProgress(MonthlyBudget budget) =>
    (budgetUsagePercent(budget) / 100).clamp(0.0, 1.0).toDouble();

/// 预算摘要：`本月已使用 ¥896.00 / 预算 ¥1,200.00`。
String formatBudgetSummary(MonthlyBudget budget) =>
    '本月已使用 ${formatYuanDetail(budget.spentCents)} / '
    '预算 ${formatYuanDetail(budget.budgetCents)}';

/// 电价数值：`¥0.32`。
String formatRateValue(int centsPerKwh) => formatYuanDetail(centsPerKwh);

/// 车辆标定副标题：`82 kWh · 官标 14.5 kWh/100km`。
String formatCalibrationSubtitle(VehicleCalibration calibration) =>
    '${formatDecimalCompact(calibration.batteryKwh)} kWh · '
    '官标 ${formatOneDecimal(calibration.officialKwhPer100Km)} kWh/100km';

/// 应用版本说明：`版本 v2.4.0 · 数据已加密同步`。
String formatAppVersionNote(AppIdentity identity) =>
    '版本 ${identity.version} · ${identity.syncNote}';

/// OCR 归类状态徽标：`已开启` / `已关闭`。
String formatOcrBadge(bool enabled) => enabled ? '已开启' : '已关闭';

/// 可切换的偏好项语义。
enum ProfileSwitch { autoValleyRecognition, highPriceAlert, ocrAutoClassify }

/// 读取某个偏好开关的当前值。
bool preferenceValue(ProfilePreferences preferences, ProfileSwitch which) =>
    switch (which) {
      ProfileSwitch.autoValleyRecognition => preferences.autoValleyRecognition,
      ProfileSwitch.highPriceAlert => preferences.highPriceAlert,
      ProfileSwitch.ocrAutoClassify => preferences.ocrAutoClassify,
    };

/// 切换某个偏好开关，返回新的不可变副本。
ProfilePreferences togglePreference(
  ProfilePreferences preferences,
  ProfileSwitch which,
) => switch (which) {
  ProfileSwitch.autoValleyRecognition => preferences.copyWith(
    autoValleyRecognition: !preferences.autoValleyRecognition,
  ),
  ProfileSwitch.highPriceAlert => preferences.copyWith(
    highPriceAlert: !preferences.highPriceAlert,
  ),
  ProfileSwitch.ocrAutoClassify => preferences.copyWith(
    ocrAutoClassify: !preferences.ocrAutoClassify,
  ),
};

/// 把某个开关设成 [enabled] 的增量更新（PATCH 只带这一项）。
PreferencesPatch preferencePatch(ProfileSwitch which, bool enabled) =>
    switch (which) {
      ProfileSwitch.autoValleyRecognition => PreferencesPatch(
        autoValleyRecognition: enabled,
      ),
      ProfileSwitch.highPriceAlert => PreferencesPatch(highPriceAlert: enabled),
      ProfileSwitch.ocrAutoClassify => PreferencesPatch(
        ocrAutoClassify: enabled,
      ),
    };
