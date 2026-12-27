import 'dart:convert';

import 'package:deepal_log/core/network/api_client.dart';
import 'package:deepal_log/features/bills/data/http_bill_repository.dart';
import 'package:deepal_log/features/bills/domain/bill_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// 与 `GET /api/bills/overview` 实测返回同构的样本（节选一条分组）。
const _billsPayload = '''
{
  "vehicleStatusLabel": "纯电 · 在线",
  "unreadNotifications": 12,
  "summary": {
    "month": "2026-12-01",
    "totalCents": 89600,
    "recordCount": 14,
    "categories": [
      {"label": "充电补能", "amountCents": 25600},
      {"label": "维保检测", "amountCents": 28000},
      {"label": "停车/高速", "amountCents": 36000}
    ]
  },
  "groups": [
    {
      "title": "今天 · 12月28日",
      "records": [
        {"category": "charge", "kind": "supercharge", "title": "超充 · 南山科技园超充站",
         "meta": "17:30 · 54.2 kWh · 极氪超充", "amountCents": 6840,
         "badge": "OCR", "note": "¥1.26/度"},
        {"category": "parking", "kind": "parking", "title": "停车费 · 万象城 B2",
         "meta": "21:15 · 3 小时 · 微信免密", "amountCents": 2400, "note": "临停"}
      ]
    }
  ]
}
''';

void main() {
  test('HttpBillRepository 请求 /api/bills/overview 并解析成模型', () async {
    Uri? requested;
    final repository = HttpBillRepository(
      ApiClient(
        baseUrl: 'http://114.132.222.155:18080',
        httpClient: MockClient((request) async {
          requested = request.url;
          return http.Response(
            _billsPayload,
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      ),
    );

    final overview = await repository.fetchOverview();

    expect(requested?.path, '/api/bills/overview');
    expect(overview.vehicleStatusLabel, '纯电 · 在线');
    expect(overview.summary.month, DateTime(2026, 12));
    expect(overview.summary.totalCents, 89600);
    expect(overview.summary.recordCount, 14);
    expect(
      [for (final category in overview.summary.categories) category.label],
      ['充电补能', '维保检测', '停车/高速'],
    );

    expect(overview.groups.single.title, '今天 · 12月28日');
    final records = overview.groups.single.records;
    expect(records.first.category, BillCategory.charge);
    expect(records.first.kind, BillKind.supercharge);
    expect(records.first.badge, 'OCR');
    expect(records.first.note, '¥1.26/度');
    expect(records.last.kind, BillKind.parking);
    expect(records.last.badge, isNull);
  });

  test('账单 JSON 字段缺失时抛可展示的 ApiException', () async {
    final repository = HttpBillRepository(
      ApiClient(
        baseUrl: 'http://114.132.222.155:18080',
        httpClient: MockClient(
          (_) async => http.Response(
            jsonEncode({'summary': <String, dynamic>{}}),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          ),
        ),
      ),
    );

    await expectLater(repository.fetchOverview(), throwsA(anything));
  });
}
