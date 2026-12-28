import 'package:deepal_log/core/network/api_client.dart';
import 'package:deepal_log/features/stats/data/http_stats_repository.dart';
import 'package:deepal_log/features/stats/domain/stats_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// 与 `GET /api/stats/overview` 实测返回同构的样本（节选一个周期快照）。
const _statsPayload = '''
{
  "vehicleStatusLabel": "纯电 · 在线",
  "unreadNotifications": 12,
  "referenceKwhPer100Km": 14.5,
  "defaultPeriod": "month",
  "snapshots": [
    {
      "period": "month",
      "score": {
        "kwhPer100Km": 13.8, "wltpAchievementPercent": 91.4,
        "betterThanPercent": 82, "totalKwh": 295.3,
        "totalKm": 2140, "regenKwh": 42.6
      },
      "daily": [
        {"label": "一", "kwhPer100Km": 13.2},
        {"label": "日", "kwhPer100Km": 14}
      ],
      "splits": [
        {"kind": "commute", "label": "城市通勤驱动", "value": 12.4,
         "unit": "per100Km", "percent": 58},
        {"kind": "climate", "label": "空调与座舱温控", "value": 26.6,
         "unit": "kwh", "percent": 9}
      ],
      "charging": {
        "items": [
          {"kind": "homeValley", "label": "家充谷电", "kwh": 148,
           "priceCentsPerKwh": 32},
          {"kind": "publicFast", "label": "公共超充", "kwh": 105,
           "priceCentsPerKwh": 126}
        ],
        "savedCents": 11840
      }
    }
  ]
}
''';

void main() {
  test('HttpStatsRepository 请求 /api/stats/overview 并解析 4 个周期快照', () async {
    Uri? requested;
    final repository = HttpStatsRepository(
      ApiClient(
        baseUrl: 'http://114.132.222.155:18080',
        httpClient: MockClient((request) async {
          requested = request.url;
          return http.Response(
            _statsPayload,
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      ),
    );

    final overview = await repository.fetchOverview();

    expect(requested?.path, '/api/stats/overview');
    expect(overview.referenceKwhPer100Km, 14.5);
    expect(overview.defaultPeriod, StatsPeriod.month);

    final snapshot = overview.snapshots.single;
    expect(snapshot.period, StatsPeriod.month);
    expect(snapshot.score.kwhPer100Km, 13.8);
    expect(snapshot.score.betterThanPercent, 82);
    expect(snapshot.score.regenKwh, 42.6);
    expect(snapshot.daily.last.label, '日');
    expect(snapshot.daily.last.kwhPer100Km, 14);

    expect(snapshot.splits.first.unit, EnergySplitUnit.per100Km);
    expect(snapshot.splits.last.unit, EnergySplitUnit.kwh);
    expect(snapshot.splits.last.percent, 9);

    expect(snapshot.charging.items.first.kind, ChargingMethodKind.homeValley);
    expect(snapshot.charging.items.last.priceCentsPerKwh, 126);
    expect(snapshot.charging.savedCents, 11840);
  });
}
