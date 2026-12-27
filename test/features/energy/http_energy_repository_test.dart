import 'dart:convert';

import 'package:deepal_log/core/network/api_client.dart';
import 'package:deepal_log/core/network/api_exception.dart';
import 'package:deepal_log/features/energy/data/http_energy_repository.dart';
import 'package:deepal_log/features/energy/domain/energy_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// 与 `GET /api/energy/overview` 实测返回同构的样本。
const _energyPayload = '''
{
  "vehicle": {
    "name": "苍蝇一号", "powertrain": "纯电", "online": true,
    "rangeKm": 486, "batteryPercent": 82,
    "updatedAt": "2026-12-27T16:07:27Z",
    "modeLabel": "纯电模式", "location": "佛山狮山",
    "maintenanceDaysLeft": 103, "maintenanceKmLeft": 10910,
    "unreadNotifications": 12
  },
  "cost": {
    "costPerKmCents": 42, "monthOverMonthPercent": -8.2,
    "monthCostCents": 89600, "monthKm": 2140,
    "electricityCostPerKmCents": 12
  },
  "quickMetrics": {
    "todayDistanceKm": 34.6, "todayConsumptionKwhPer100Km": 13.8,
    "averageConsumptionKwhPer100Km": 13.8, "chargesThisMonth": 6,
    "tirePressureBar": 2.4, "nextMaintenanceKm": 1574
  },
  "trendPeriods": [
    {"range": "sevenDays", "totalCents": 13744, "savedVsPreviousCents": 9856},
    {"range": "thirtyDays", "totalCents": 81544, "savedVsPreviousCents": 16056},
    {"range": "sixMonths", "totalCents": 515944, "savedVsPreviousCents": 8056},
    {"range": "oneYear", "totalCents": 1039944, "savedVsPreviousCents": 97056}
  ],
  "expenses": {
    "totalCents": 89600,
    "items": [
      {"category": "charging", "amountCents": 25600},
      {"category": "maintenance", "amountCents": 28000},
      {"category": "parking", "amountCents": 14800},
      {"category": "toll", "amountCents": 11200},
      {"category": "carWash", "amountCents": 7000},
      {"category": "other", "amountCents": 3000}
    ]
  },
  "recentRecords": [
    {"kind": "supercharge", "title": "超充 · 南山科技园超充站",
     "occurredLabel": "今天 17:30", "detail": "54.2 kWh",
     "amountCents": 6840, "unitPriceLabel": "¥1.26/度"},
    {"kind": "parking", "title": "停车费 · 万象城 B2",
     "occurredLabel": "昨天 21:15", "detail": "3 小时", "amountCents": 2400}
  ]
}
''';

ApiClient _client(String body, {int status = 200, void Function(Uri)? onUri}) {
  return ApiClient(
    baseUrl: 'http://114.132.222.155:18080',
    httpClient: MockClient((request) async {
      onUri?.call(request.url);
      return http.Response(
        body,
        status,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }),
  );
}

void main() {
  test('HttpEnergyRepository 请求 /api/energy/overview 并解析成模型', () async {
    Uri? requested;
    final repository = HttpEnergyRepository(
      _client(_energyPayload, onUri: (uri) => requested = uri),
    );

    final overview = await repository.fetchOverview();

    expect(requested?.path, '/api/energy/overview');
    expect(overview.vehicle.name, '苍蝇一号');
    expect(overview.vehicle.statusLabel, '纯电 · 在线');
    expect(overview.vehicle.updatedAt.isUtc, isTrue);
    expect(overview.cost.monthOverMonthPercent, -8.2);
    expect(overview.quickMetrics.tirePressureBar, 2.4);

    expect([
      for (final period in overview.trendPeriods) period.range,
    ], TrendRange.values);
    expect(overview.trendPeriods.last.totalCents, 1039944);

    expect([
      for (final item in overview.expenses.items) item.category,
    ], ExpenseCategory.values);
    expect(overview.expenses.totalCents, 89600);

    expect(overview.recentRecords.first.kind, EnergyRecordKind.supercharge);
    expect(overview.recentRecords.first.unitPriceLabel, '¥1.26/度');
    expect(overview.recentRecords.last.unitPriceLabel, isNull);
  });

  test('字段缺失 / 枚举值不认识时抛可展示的 ApiException', () async {
    final repository = HttpEnergyRepository(
      _client(jsonEncode({'vehicle': <String, dynamic>{}})),
    );

    await expectLater(
      repository.fetchOverview(),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'message',
          contains('数据格式异常'),
        ),
      ),
    );
  });
}
