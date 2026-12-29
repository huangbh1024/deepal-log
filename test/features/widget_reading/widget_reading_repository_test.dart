import 'dart:convert';

import 'package:deepal_log/core/network/api_client.dart';
import 'package:deepal_log/core/network/api_exception.dart';
import 'package:deepal_log/features/widget_reading/data/widget_pack_repository.dart';
import 'package:deepal_log/features/widget_reading/data/widget_reading_repository.dart';
import 'package:deepal_log/features/widget_reading/domain/widget_reading.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

ApiClient _client(
  String body, {
  int status = 200,
  void Function(http.Request)? onRequest,
}) {
  return ApiClient(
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
}

const _packListPayload = '''
{"packs":[{"id":"deepal","name":"深蓝汽车","version":1,"packageName":"deepal.com.cn.app"}]}
''';

String _packPayload() => jsonEncode({
  'schema': 1,
  'id': 'deepal',
  'name': '深蓝汽车',
  'version': 1,
  'packageName': 'deepal.com.cn.app',
  'providers': [
    {
      'role': 'vehicle',
      'provider': 'deepal.com.cn.carwidget.CarAppWidgetMedium',
      'fields': {'batteryPercent': 'tvWidgetPowerPercent'},
      'guards': {
        'blockIfVisible': ['flNotLoginView'],
        'loadingIfVisible': ['pbWidgetProgress'],
      },
      'refresh': ['imgDefaultRefresh'],
    },
  ],
});

const _readingPayload = '''
{
  "batteryPercent": 76, "rangeKm": 343, "statusText": "站岗中",
  "yesterdayKm": 5.6, "yesterdayKwhPer100Km": 14.8,
  "capturedAt": "2026-12-29T14:16:00Z", "receivedAt": "2026-12-29T14:20:00Z"
}
''';

void main() {
  test('listPacks 请求 /api/widget-packs 并解析摘要', () async {
    http.Request? seen;
    final repository = HttpWidgetPackRepository(
      _client(_packListPayload, onRequest: (request) => seen = request),
    );

    final packs = await repository.listPacks();

    expect(seen?.url.path, '/api/widget-packs');
    expect(packs, hasLength(1));
    expect(packs.first.id, 'deepal');
    expect(packs.first.packageName, 'deepal.com.cn.app');
  });

  test('downloadPack 请求 /api/widget-packs/deepal 并解析适配包', () async {
    http.Request? seen;
    final repository = HttpWidgetPackRepository(
      _client(_packPayload(), onRequest: (request) => seen = request),
    );

    final pack = await repository.downloadPack('deepal');

    expect(seen?.url.path, '/api/widget-packs/deepal');
    expect(pack.id, 'deepal');
    expect(
      pack.providers.single.fields['batteryPercent'],
      'tvWidgetPowerPercent',
    );
  });

  test('适配包字段不合法时抛可展示的 ApiException', () async {
    final repository = HttpWidgetPackRepository(_client('{"id":"deepal"}'));
    expect(
      () => repository.downloadPack('deepal'),
      throwsA(isA<ApiException>()),
    );
  });

  test('submit 把读数 POST 到 /api/vehicle/widget-reading 并取回服务端回存', () async {
    http.Request? seen;
    final repository = HttpWidgetReadingRepository(
      _client(_readingPayload, onRequest: (request) => seen = request),
    );

    final saved = await repository.submit(
      WidgetReading(
        batteryPercent: 76,
        rangeKm: 343,
        statusText: '站岗中',
        yesterdayKm: 5.6,
        yesterdayKwhPer100Km: 14.8,
        capturedAt: DateTime.utc(2026, 12, 29, 14, 16),
      ),
    );

    expect(seen?.method, 'POST');
    expect(seen?.url.path, '/api/vehicle/widget-reading');
    final body = jsonDecode(seen!.body) as Map<String, dynamic>;
    expect(body['batteryPercent'], 76);
    expect(body['rangeKm'], 343);
    expect(body['statusText'], '站岗中');
    expect(body['capturedAt'], '2026-12-29T14:16:00.000Z');
    expect(body.containsKey('yesterdayFuelLPer100Km'), isFalse);

    expect(saved.batteryPercent, 76);
    expect(saved.statusText, '站岗中');
    expect(saved.capturedAt.isUtc, isTrue);
    expect(saved.capturedAt, DateTime.utc(2026, 12, 29, 14, 16));
  });

  test('latest 返回最近一条读数', () async {
    final repository = HttpWidgetReadingRepository(_client(_readingPayload));
    final reading = await repository.latest();
    expect(reading?.rangeKm, 343);
  });

  test('latest 遇到 404 返回 null（还没上报过）', () async {
    final repository = HttpWidgetReadingRepository(
      _client('{"code":"not_found","message":"数据尚未初始化"}', status: 404),
    );
    expect(await repository.latest(), isNull);
  });

  test('latest 的其它错误照常抛出', () async {
    final repository = HttpWidgetReadingRepository(
      _client('{"code":"internal_error","message":"服务内部错误"}', status: 500),
    );
    expect(repository.latest(), throwsA(isA<ApiException>()));
  });
}
