import '../../../core/network/api_client.dart';
import '../../../core/network/json_decode.dart';
import '../domain/stats_models.dart';
import 'stats_repository.dart';

/// deepal-log-api 实现：`GET /api/stats/overview`（一次返回 4 个周期快照）。
class HttpStatsRepository implements StatsRepository {
  HttpStatsRepository(this._client);

  final ApiClient _client;

  @override
  Future<StatsOverview> fetchOverview() async {
    final json = await _client.getJson('/api/stats/overview');
    return decodeResponse(() => parseStatsOverview(json));
  }
}

/// 接口 JSON → [StatsOverview]；字段缺失或类型不符时抛 [FormatException]。
StatsOverview parseStatsOverview(Map<String, dynamic> json) {
  return StatsOverview(
    vehicleStatusLabel: jsonString(
      json['vehicleStatusLabel'],
      'vehicleStatusLabel',
    ),
    unreadNotifications: jsonInt(
      json['unreadNotifications'],
      'unreadNotifications',
    ),
    referenceKwhPer100Km: jsonDouble(
      json['referenceKwhPer100Km'],
      'referenceKwhPer100Km',
    ),
    defaultPeriod: jsonEnum(
      StatsPeriod.values,
      json['defaultPeriod'],
      'defaultPeriod',
    ),
    snapshots: [
      for (final item in jsonArray(json['snapshots'], 'snapshots'))
        _parseSnapshot(item),
    ],
  );
}

StatsSnapshot _parseSnapshot(Object? raw) {
  final json = jsonObject(raw, 'snapshots[]');
  final score = jsonObject(json['score'], 'snapshots[].score');
  final charging = jsonObject(json['charging'], 'snapshots[].charging');
  return StatsSnapshot(
    period: jsonEnum(StatsPeriod.values, json['period'], 'snapshots[].period'),
    score: EfficiencyScore(
      kwhPer100Km: jsonDouble(
        score['kwhPer100Km'],
        'snapshots[].score.kwhPer100Km',
      ),
      wltpAchievementPercent: jsonDouble(
        score['wltpAchievementPercent'],
        'snapshots[].score.wltpAchievementPercent',
      ),
      betterThanPercent: jsonInt(
        score['betterThanPercent'],
        'snapshots[].score.betterThanPercent',
      ),
      totalKwh: jsonDouble(score['totalKwh'], 'snapshots[].score.totalKwh'),
      totalKm: jsonInt(score['totalKm'], 'snapshots[].score.totalKm'),
      regenKwh: jsonDouble(score['regenKwh'], 'snapshots[].score.regenKwh'),
    ),
    daily: [
      for (final item in jsonArray(json['daily'], 'snapshots[].daily'))
        _parseDailyPoint(item),
    ],
    splits: [
      for (final item in jsonArray(json['splits'], 'snapshots[].splits'))
        _parseSplit(item),
    ],
    charging: ChargingStructure(
      items: [
        for (final item in jsonArray(
          charging['items'],
          'snapshots[].charging.items',
        ))
          _parseChargingItem(item),
      ],
      savedCents: jsonInt(
        charging['savedCents'],
        'snapshots[].charging.savedCents',
      ),
    ),
  );
}

DailyConsumptionPoint _parseDailyPoint(Object? raw) {
  final json = jsonObject(raw, 'snapshots[].daily[]');
  return DailyConsumptionPoint(
    label: jsonString(json['label'], 'snapshots[].daily[].label'),
    kwhPer100Km: jsonDouble(
      json['kwhPer100Km'],
      'snapshots[].daily[].kwhPer100Km',
    ),
  );
}

EnergySplitItem _parseSplit(Object? raw) {
  final json = jsonObject(raw, 'snapshots[].splits[]');
  return EnergySplitItem(
    kind: jsonEnum(
      EnergySplitKind.values,
      json['kind'],
      'snapshots[].splits[].kind',
    ),
    label: jsonString(json['label'], 'snapshots[].splits[].label'),
    value: jsonDouble(json['value'], 'snapshots[].splits[].value'),
    unit: jsonEnum(
      EnergySplitUnit.values,
      json['unit'],
      'snapshots[].splits[].unit',
    ),
    percent: jsonInt(json['percent'], 'snapshots[].splits[].percent'),
  );
}

ChargingMethodItem _parseChargingItem(Object? raw) {
  final json = jsonObject(raw, 'snapshots[].charging.items[]');
  return ChargingMethodItem(
    kind: jsonEnum(
      ChargingMethodKind.values,
      json['kind'],
      'snapshots[].charging.items[].kind',
    ),
    label: jsonString(json['label'], 'snapshots[].charging.items[].label'),
    kwh: jsonDouble(json['kwh'], 'snapshots[].charging.items[].kwh'),
    priceCentsPerKwh: jsonInt(
      json['priceCentsPerKwh'],
      'snapshots[].charging.items[].priceCentsPerKwh',
    ),
  );
}
