import 'dart:convert';

import 'package:deepal_log/core/network/api_client.dart';
import 'package:deepal_log/features/profile/data/http_profile_preferences_repository.dart';
import 'package:deepal_log/features/profile/data/http_profile_repository.dart';
import 'package:deepal_log/features/profile/domain/profile_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// 与 `GET /api/profile/overview` 实测返回同构的样本。
const _profilePayload = '''
{
  "vehicleStatusLabel": "纯电 · 在线",
  "unreadNotifications": 12,
  "owner": {
    "name": "陈先生", "streakDays": 128, "vehicleName": "智界 S7 Pro",
    "energyType": "纯电", "plate": "粤B·D89216", "totalKm": 25190,
    "savedCents": 482000, "carbonReducedKg": 3140
  },
  "calibration": {"batteryKwh": 82, "officialKwhPer100Km": 14.5},
  "budget": {"spentCents": 89600, "budgetCents": 120000},
  "rates": [
    {"kind": "valley", "label": "家充谷电", "priceCentsPerKwh": 32,
     "windowLabel": "23:00 – 07:00"},
    {"kind": "flat", "label": "平峰电价", "priceCentsPerKwh": 68,
     "windowLabel": "07:00 – 23:00"}
  ],
  "preferences": {
    "autoValleyRecognition": true, "highPriceAlert": true, "ocrAutoClassify": true
  },
  "managementItems": [
    {"kind": "calibration", "title": "电池容量与 WLTP 标定", "subtitle": ""},
    {"kind": "ocrClassify", "title": "OCR 票据自动归类",
     "subtitle": "充电截图、停车电子发票自动识别"},
    {"kind": "backup", "title": "能耗与账单明细备份",
     "subtitle": "支持云端同步与年度报表归档"}
  ],
  "appIdentity": {
    "name": "智行能耗 · 纯电专版", "version": "v2.4.0",
    "syncNote": "数据已加密同步", "badge": "最新版"
  }
}
''';

ApiClient _client(
  String body, {
  int status = 200,
  void Function(http.Request request)? onRequest,
}) => ApiClient(
  baseUrl: 'http://114.132.222.155:18080',
  httpClient: MockClient((request) async {
    onRequest?.call(request);
    return http.Response(
      body,
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  }),
);

void main() {
  test('HttpProfileRepository 请求 /api/profile/overview 并解析成模型', () async {
    Uri? requested;
    final repository = HttpProfileRepository(
      _client(_profilePayload, onRequest: (request) => requested = request.url),
    );

    final overview = await repository.fetchOverview();

    expect(requested?.path, '/api/profile/overview');
    expect(overview.owner.name, '陈先生');
    expect(overview.owner.plate, '粤B·D89216');
    expect(overview.calibration.officialKwhPer100Km, 14.5);
    expect(overview.budget.budgetCents, 120000);
    expect(overview.rates.first.kind, ElectricityRateKind.valley);
    expect(overview.rates.last.windowLabel, '07:00 – 23:00');
    expect(overview.preferences.ocrAutoClassify, isTrue);
    expect(
      [for (final item in overview.managementItems) item.kind],
      [
        ManagementItemKind.calibration,
        ManagementItemKind.ocrClassify,
        ManagementItemKind.backup,
      ],
    );
    expect(overview.appIdentity.version, 'v2.4.0');
  });

  test('HttpProfilePreferencesRepository 只发改动的开关并解析返回', () async {
    late http.Request captured;
    final repository = HttpProfilePreferencesRepository(
      _client(
        jsonEncode({
          'autoValleyRecognition': true,
          'highPriceAlert': false,
          'ocrAutoClassify': true,
        }),
        onRequest: (request) => captured = request,
      ),
    );

    final preferences = await repository.updatePreferences(
      const PreferencesPatch(highPriceAlert: false),
    );

    expect(captured.method, 'PATCH');
    expect(captured.url.path, '/api/profile/preferences');
    expect(jsonDecode(captured.body), {'highPriceAlert': false});
    expect(preferences.highPriceAlert, isFalse);
    expect(preferences.autoValleyRecognition, isTrue);
  });
}
