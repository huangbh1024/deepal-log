import 'dart:convert';

import 'package:deepal_log/core/network/api_client.dart';
import 'package:deepal_log/features/energy/data/http_record_repository.dart';
import 'package:deepal_log/features/energy/domain/record_energy_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('recordDraftJson', () {
    test('充电补能带单价与总里程', () {
      const draft = RecordEnergyDraft(
        type: RecordType.charge,
        station: '南山科技园超充站',
        kwh: 54.2,
        costCents: 6840,
        unitPriceCentsPerKwh: 126,
        odometerKm: 18480,
      );

      expect(recordDraftJson(draft), {
        'type': 'charge',
        'station': '南山科技园超充站',
        'kwh': 54.2,
        'costCents': 6840,
        'unitPriceCentsPerKwh': 126,
        'odometerKm': 18480,
      });
    });

    test('停车等非充电类型不带单价，未填的可选字段不出现', () {
      const draft = RecordEnergyDraft(
        type: RecordType.parking,
        station: '万象城 B2',
        kwh: 0,
        costCents: 2400,
      );

      expect(recordDraftJson(draft), {
        'type': 'parking',
        'station': '万象城 B2',
        'kwh': 0,
        'costCents': 2400,
      });
    });
  });

  test('createRecord 把请求体 POST 到 /api/records', () async {
    late http.Request captured;
    final repository = HttpRecordRepository(
      ApiClient(
        baseUrl: 'http://114.132.222.155:18080',
        httpClient: MockClient((request) async {
          captured = request;
          return http.Response(
            '{"id":"15","type":"charge"}',
            201,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      ),
    );

    await repository.createRecord(
      const RecordEnergyDraft(
        type: RecordType.charge,
        station: '南山科技园超充站',
        kwh: 54.2,
        costCents: 6840,
      ),
    );

    expect(captured.method, 'POST');
    expect(captured.url.path, '/api/records');
    expect(jsonDecode(captured.body), {
      'type': 'charge',
      'station': '南山科技园超充站',
      'kwh': 54.2,
      'costCents': 6840,
    });
  });

  test('recognizeReceipt 上传 file 字段并解析识别结果', () async {
    late http.Request captured;
    final repository = HttpRecordRepository(
      ApiClient(
        baseUrl: 'http://114.132.222.155:18080',
        httpClient: MockClient((request) async {
          captured = request;
          return http.Response(
            jsonEncode({
              'title': '已识别 · 极氪超充订单截图',
              'summary': '南山科技园超充站 · 54.2 kWh · ¥68.40',
              'station': '南山科技园超充站',
              'kwhText': '54.2',
              'costText': '68.40',
              'unitPriceText': '1.26',
              'confidencePercent': 98,
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      ),
    );

    final sample = await repository.recognizeReceipt(
      bytes: utf8.encode('receipt-image-bytes'),
      filename: 'receipt.png',
    );

    expect(captured.url.path, '/api/ocr/receipt');
    expect(captured.body, contains('name="file"'));
    expect(sample.title, '已识别 · 极氪超充订单截图');
    expect(sample.station, '南山科技园超充站');
    expect(sample.confidencePercent, 98);
  });
}
