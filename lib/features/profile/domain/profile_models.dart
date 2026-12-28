// 「我的」页（车主与车辆档案）的领域模型。
//
// 约定：金额一律用整数「分」保存，里程用 km、碳排用 kg；
// 百分比在模型里保存 0~100 的数值，只在展示层拼 `%`。

/// 车主与纯电车辆档案（身份卡的头部信息）。
class OwnerProfile {
  const OwnerProfile({
    required this.name,
    required this.streakDays,
    required this.vehicleName,
    required this.energyType,
    required this.plate,
    required this.totalKm,
    required this.savedCents,
    required this.carbonReducedKg,
  });

  final String name;

  /// 连续记录天数，展示为「连续记录 128 天」。
  final int streakDays;
  final String vehicleName;

  /// 能源类型，例如「纯电」。
  final String energyType;

  /// 车牌号，例如 `粤B·D89216`。
  final String plate;
  final int totalKm;

  /// 累计省钱，单位：分。
  final int savedCents;

  /// 累计减碳，单位：kg。
  final int carbonReducedKg;
}

/// 峰谷电价档位：谷电档高亮，平峰档用中性底色。
enum ElectricityRateKind { valley, flat }

/// 一档电价（谷电 / 平峰）。
class ElectricityRate {
  const ElectricityRate({
    required this.kind,
    required this.label,
    required this.priceCentsPerKwh,
    required this.windowLabel,
  });

  final ElectricityRateKind kind;
  final String label;

  /// 电价，单位：分 / 度。
  final int priceCentsPerKwh;

  /// 时段文案，例如 `23:00 – 07:00`。
  final String windowLabel;
}

/// 月度电费预算。
class MonthlyBudget {
  const MonthlyBudget({required this.spentCents, required this.budgetCents});

  /// 本月已使用金额，单位：分。
  final int spentCents;
  final int budgetCents;
}

/// 正在记录的数据对应的车辆（用于标定副标题）。
class VehicleCalibration {
  const VehicleCalibration({
    required this.batteryKwh,
    required this.officialKwhPer100Km,
  });

  /// 电池容量，单位：kWh。
  final double batteryKwh;

  /// 官标 WLTP 电耗，单位：kWh/100km。
  final double officialKwhPer100Km;
}

/// 「我的」页里可切换的开关集合，页面内状态可变。
class ProfilePreferences {
  const ProfilePreferences({
    required this.autoValleyRecognition,
    required this.highPriceAlert,
    required this.ocrAutoClassify,
  });

  /// 家充谷电时段自动识别。
  final bool autoValleyRecognition;

  /// 超充高电价异常提醒。
  final bool highPriceAlert;

  /// OCR 票据自动归类。
  final bool ocrAutoClassify;

  ProfilePreferences copyWith({
    bool? autoValleyRecognition,
    bool? highPriceAlert,
    bool? ocrAutoClassify,
  }) {
    return ProfilePreferences(
      autoValleyRecognition:
          autoValleyRecognition ?? this.autoValleyRecognition,
      highPriceAlert: highPriceAlert ?? this.highPriceAlert,
      ocrAutoClassify: ocrAutoClassify ?? this.ocrAutoClassify,
    );
  }
}

/// 偏好开关的增量更新：null 表示该项不改。
///
/// 对应 `PATCH /api/profile/preferences` 的请求体，只带用户改过的那一项。
class PreferencesPatch {
  const PreferencesPatch({
    this.autoValleyRecognition,
    this.highPriceAlert,
    this.ocrAutoClassify,
  });

  final bool? autoValleyRecognition;
  final bool? highPriceAlert;
  final bool? ocrAutoClassify;

  bool get isEmpty =>
      autoValleyRecognition == null &&
      highPriceAlert == null &&
      ocrAutoClassify == null;

  Map<String, dynamic> toJson() => {
    if (autoValleyRecognition != null)
      'autoValleyRecognition': autoValleyRecognition,
    if (highPriceAlert != null) 'highPriceAlert': highPriceAlert,
    if (ocrAutoClassify != null) 'ocrAutoClassify': ocrAutoClassify,
  };
}

/// 「车辆标定与数据管理」列表项语义：决定图标 / 配色与右侧是徽标还是箭头。
enum ManagementItemKind { calibration, ocrClassify, backup }

class ManagementItem {
  const ManagementItem({
    required this.kind,
    required this.title,
    required this.subtitle,
  });

  final ManagementItemKind kind;
  final String title;
  final String subtitle;
}

/// 关于应用信息（页脚卡片）。
class AppIdentity {
  const AppIdentity({
    required this.name,
    required this.version,
    required this.syncNote,
    required this.badge,
  });

  final String name;
  final String version;

  /// 同步状态说明，例如「数据已加密同步」。
  final String syncNote;
  final String badge;
}

/// 「我的」页整屏数据。
class ProfileOverview {
  const ProfileOverview({
    required this.vehicleStatusLabel,
    required this.unreadNotifications,
    required this.owner,
    required this.calibration,
    required this.budget,
    required this.rates,
    required this.preferences,
    required this.managementItems,
    required this.appIdentity,
  });

  final String vehicleStatusLabel;
  final int unreadNotifications;
  final OwnerProfile owner;
  final VehicleCalibration calibration;
  final MonthlyBudget budget;
  final List<ElectricityRate> rates;
  final ProfilePreferences preferences;
  final List<ManagementItem> managementItems;
  final AppIdentity appIdentity;
}
