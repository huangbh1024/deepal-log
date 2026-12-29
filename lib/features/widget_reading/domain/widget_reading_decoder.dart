import 'widget_pack.dart';
import 'widget_reading.dart';
import 'widget_snapshot.dart';

/// 解码一条小组件快照的结果状态。
enum WidgetReadStatus {
  /// 读到了可用车况。
  ok,

  /// 小组件正在刷新，稍后再读。
  loading,

  /// 小组件显示未登录 / 无权限 —— 去深蓝 App 里登录后再读。
  blocked,

  /// 没绑定、缺字段或值不合法。
  incomplete,
}

/// 解码结果：状态 + 可直接展示的中文说明 +（成功时）读数。
class WidgetReadOutcome {
  const WidgetReadOutcome({
    required this.status,
    required this.message,
    this.reading,
  });

  final WidgetReadStatus status;
  final String message;
  final WidgetReading? reading;

  bool get isOk => status == WidgetReadStatus.ok;
}

/// 按适配包把原生 View 快照解成一条 [WidgetReading]。
///
/// - 先看 `guards`：命中 `blockIfVisible` / `loadingIfVisible` 就整条作废；
/// - 再按 `fields` 的「语义字段名 → View id」取值：数字类字段容忍 `%`、`km` 等单位后缀
///   和 `--` 占位符；`updatedAt` 的 HH:mm 会补成完整时间（未来的钟点算前一天）。
WidgetReadOutcome decodeWidgetReading({
  required WidgetPack pack,
  required List<WidgetSnapshot> snapshots,
  DateTime? now,
}) {
  final at = now ?? DateTime.now();
  final vehicleProvider = pack.providerForRole('vehicle');
  if (vehicleProvider == null) {
    return const WidgetReadOutcome(
      status: WidgetReadStatus.incomplete,
      message: '适配包里没有 vehicle 小组件配置',
    );
  }

  final vehicle = _snapshotFor(snapshots, vehicleProvider.provider);
  if (vehicle == null) {
    return WidgetReadOutcome(
      status: WidgetReadStatus.incomplete,
      message: '还没有绑定 ${_shortName(vehicleProvider.provider)} 小组件',
    );
  }
  if (vehicle.anyVisible(vehicleProvider.guards.blockIfVisible)) {
    return const WidgetReadOutcome(
      status: WidgetReadStatus.blocked,
      message: '官方小组件显示未登录 / 未授权，请先在深蓝 App 里登录',
    );
  }
  if (vehicle.anyVisible(vehicleProvider.guards.loadingIfVisible)) {
    return const WidgetReadOutcome(
      status: WidgetReadStatus.loading,
      message: '小组件正在刷新，请稍后再读',
    );
  }

  final batteryPercent = _number(
    vehicle,
    vehicleProvider.fields['batteryPercent'],
  );
  final rangeKm = _number(vehicle, vehicleProvider.fields['rangeKm']);
  if (batteryPercent == null || rangeKm == null) {
    return const WidgetReadOutcome(
      status: WidgetReadStatus.incomplete,
      message: '小组件里没有读到电量 / 续航，适配包可能已过期',
    );
  }
  if (batteryPercent < 0 || batteryPercent > 100 || rangeKm < 0) {
    return const WidgetReadOutcome(
      status: WidgetReadStatus.incomplete,
      message: '小组件里的电量 / 续航数值不合法',
    );
  }

  final report = _dailyReport(pack, snapshots);
  return WidgetReadOutcome(
    status: WidgetReadStatus.ok,
    message: '',
    reading: WidgetReading(
      batteryPercent: batteryPercent,
      rangeKm: rangeKm,
      statusText: _text(vehicle, vehicleProvider.fields['statusText']) ?? '',
      yesterdayKm: report?.yesterdayKm,
      yesterdayKwhPer100Km: report?.yesterdayKwhPer100Km,
      yesterdayFuelLPer100Km: report?.yesterdayFuelLPer100Km,
      capturedAt:
          parseWidgetTime(
            _text(vehicle, vehicleProvider.fields['updatedAt']),
            at,
          ) ??
          at,
    ),
  );
}

/// 昨日三项（`dailyReport` 角色）。小组件没绑定 / 被守卫挡住时整块返回 null。
_DailyReport? _dailyReport(WidgetPack pack, List<WidgetSnapshot> snapshots) {
  final provider = pack.providerForRole('dailyReport');
  if (provider == null) {
    return null;
  }
  final snapshot = _snapshotFor(snapshots, provider.provider);
  if (snapshot == null) {
    return null;
  }
  if (snapshot.anyVisible(provider.guards.blockIfVisible) ||
      snapshot.anyVisible(provider.guards.loadingIfVisible)) {
    return null;
  }
  return _DailyReport(
    yesterdayKm: _number(snapshot, provider.fields['yesterdayKm']),
    yesterdayKwhPer100Km: _number(
      snapshot,
      provider.fields['yesterdayKwhPer100Km'],
    ),
    yesterdayFuelLPer100Km: _number(
      snapshot,
      provider.fields['yesterdayFuelLPer100Km'],
    ),
  );
}

class _DailyReport {
  const _DailyReport({
    required this.yesterdayKm,
    required this.yesterdayKwhPer100Km,
    required this.yesterdayFuelLPer100Km,
  });

  final double? yesterdayKm;
  final double? yesterdayKwhPer100Km;
  final double? yesterdayFuelLPer100Km;
}

WidgetSnapshot? _snapshotFor(List<WidgetSnapshot> snapshots, String provider) {
  for (final snapshot in snapshots) {
    if (snapshot.provider == provider) {
      return snapshot;
    }
  }
  return null;
}

/// `deepal.com.cn.carwidget.CarAppWidgetMedium` → `CarAppWidgetMedium`。
String _shortName(String providerClass) {
  final index = providerClass.lastIndexOf('.');
  return index < 0 ? providerClass : providerClass.substring(index + 1);
}

String? _text(WidgetSnapshot snapshot, String? viewId) {
  if (viewId == null) {
    return null;
  }
  final node = snapshot.nodeById(viewId);
  if (node == null || !node.visible) {
    return null;
  }
  return node.trimmedText;
}

double? _number(WidgetSnapshot snapshot, String? viewId) =>
    parseWidgetNumber(_text(snapshot, viewId));

/// 小组件文本 → 数字：`76` / `76%` / `343 km` 都能读；`--`、空串返回 null。
double? parseWidgetNumber(String? text) {
  if (text == null) {
    return null;
  }
  final cleaned = text.replaceAll(RegExp(r'[^0-9.\-]'), '');
  if (cleaned.isEmpty || cleaned == '-' || cleaned == '.' || cleaned == '-.') {
    return null;
  }
  return double.tryParse(cleaned);
}

/// 小组件上的 `HH:mm`（也接受 `HH:mm:ss`）补成完整时间。
///
/// 小组件只显示钟点：算出来的时间比「现在」还晚 5 分钟以上，就认为是昨天的。
DateTime? parseWidgetTime(String? text, DateTime now) {
  if (text == null) {
    return null;
  }
  final match = RegExp(r'^(\d{1,2}):(\d{2})(?::(\d{2}))?$')
      .firstMatch(text.trim());
  if (match == null) {
    return null;
  }
  final hour = int.parse(match.group(1)!);
  final minute = int.parse(match.group(2)!);
  final second = int.parse(match.group(3) ?? '0');
  if (hour > 23 || minute > 59 || second > 59) {
    return null;
  }
  var candidate = DateTime(now.year, now.month, now.day, hour, minute, second);
  if (candidate.isAfter(now.add(const Duration(minutes: 5)))) {
    candidate = candidate.subtract(const Duration(days: 1));
  }
  return candidate;
}

/// 找适配包里某个 provider 的刷新控件 id（按顺序取第一个在快照里可见的）。
String? firstRefreshViewId(
  WidgetPackProvider provider,
  WidgetSnapshot snapshot,
) {
  for (final viewId in provider.refresh) {
    if (snapshot.isVisible(viewId)) {
      return viewId;
    }
  }
  return provider.refresh.isEmpty ? null : provider.refresh.first;
}
