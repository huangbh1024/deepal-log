import '../../../core/network/json_decode.dart';

/// 一次从深蓝官方桌面小组件里读出来的车况。
///
/// 这是「小组件路线」能拿到的全部字段：续航、电量、状态文案、昨日三项。
/// 胎压 / 保养 / 总里程 / 位置在小组件里没有 —— 随 LSP / VDP 路线一并下线。
class WidgetReading {
  const WidgetReading({
    required this.batteryPercent,
    required this.rangeKm,
    required this.statusText,
    required this.capturedAt,
    this.yesterdayKm,
    this.yesterdayKwhPer100Km,
    this.yesterdayFuelLPer100Km,
  });

  final double batteryPercent;
  final double rangeKm;
  final String statusText;
  final double? yesterdayKm;
  final double? yesterdayKwhPer100Km;
  final double? yesterdayFuelLPer100Km;

  /// 小组件上的时间（`tvWidgetTime` 的 HH:mm 补成完整时间）；读不到时用读取时刻。
  final DateTime capturedAt;

  Map<String, dynamic> toJson() => {
    'batteryPercent': batteryPercent,
    'rangeKm': rangeKm,
    'statusText': statusText,
    if (yesterdayKm != null) 'yesterdayKm': yesterdayKm,
    if (yesterdayKwhPer100Km != null)
      'yesterdayKwhPer100Km': yesterdayKwhPer100Km,
    if (yesterdayFuelLPer100Km != null)
      'yesterdayFuelLPer100Km': yesterdayFuelLPer100Km,
    'capturedAt': capturedAt.toUtc().toIso8601String(),
  };
}

/// `POST /api/vehicle/widget-reading` 的响应 / `GET` 的最近一条读数 → [WidgetReading]。
WidgetReading parseWidgetReading(Map<String, dynamic> json) {
  return WidgetReading(
    batteryPercent: jsonDouble(json['batteryPercent'], 'batteryPercent'),
    rangeKm: jsonDouble(json['rangeKm'], 'rangeKm'),
    statusText: jsonStringOrNull(json['statusText'], 'statusText') ?? '',
    yesterdayKm: _optionalDouble(json['yesterdayKm'], 'yesterdayKm'),
    yesterdayKwhPer100Km: _optionalDouble(
      json['yesterdayKwhPer100Km'],
      'yesterdayKwhPer100Km',
    ),
    yesterdayFuelLPer100Km: _optionalDouble(
      json['yesterdayFuelLPer100Km'],
      'yesterdayFuelLPer100Km',
    ),
    capturedAt: jsonDateTime(json['capturedAt'], 'capturedAt'),
  );
}

double? _optionalDouble(Object? value, String field) =>
    value == null ? null : jsonDouble(value, field);
