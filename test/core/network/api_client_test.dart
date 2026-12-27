import 'dart:convert';
import 'dart:io';

import 'package:deepal_log/core/network/api_client.dart';
import 'package:deepal_log/core/network/api_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _jsonHeaders = {'content-type': 'application/json; charset=utf-8'};

ApiClient _client(
  Future<http.Response> Function(http.Request request) handler, {
  String baseUrl = 'http://114.132.222.155:18080',
}) => ApiClient(baseUrl: baseUrl, httpClient: MockClient(handler));

void main() {
  group('ApiClient', () {
    test('GET 拼出 baseUrl + path 并解析 JSON', () async {
      late Uri requested;
      final client = _client((request) async {
        requested = request.url;
        return http.Response('{"status":"ok"}', 200, headers: _jsonHeaders);
      });

      final json = await client.getJson('/healthz');

      expect(requested.toString(), 'http://114.132.222.155:18080/healthz');
      expect(json['status'], 'ok');
    });

    test('query 参数会拼进 URL', () async {
      late Uri requested;
      final client = _client((request) async {
        requested = request.url;
        return http.Response('{}', 200, headers: _jsonHeaders);
      });

      await client.getJson('/api/bills/overview', query: {'month': '2026-11'});

      expect(
        requested.toString(),
        'http://114.132.222.155:18080/api/bills/overview?month=2026-11',
      );
    });

    test('POST / PATCH 带 JSON 请求头与请求体', () async {
      final seen = <http.Request>[];
      final client = _client((request) async {
        seen.add(request);
        return http.Response('{}', 200, headers: _jsonHeaders);
      });

      await client.postJson('/api/records', {'type': 'charge'});
      await client.patchJson('/api/profile/preferences', {
        'highPriceAlert': false,
      });

      expect(seen.first.method, 'POST');
      expect(
        seen.first.headers['content-type'],
        'application/json; charset=utf-8',
      );
      expect(jsonDecode(seen.first.body), {'type': 'charge'});
      expect(seen.last.method, 'PATCH');
      expect(jsonDecode(seen.last.body), {'highPriceAlert': false});
    });

    test('multipart 上传以 file 字段提交票据图片', () async {
      late http.Request captured;
      final client = _client((request) async {
        captured = request;
        return http.Response(
          '{"title":"已识别 · 极氪超充订单截图"}',
          200,
          headers: _jsonHeaders,
        );
      });

      final json = await client.postFile(
        '/api/ocr/receipt',
        field: 'file',
        bytes: utf8.encode('fake-receipt-bytes'),
        filename: 'receipt.png',
      );

      expect(captured.method, 'POST');
      expect(
        captured.headers['content-type'],
        startsWith('multipart/form-data'),
      );
      expect(captured.body, contains('name="file"'));
      expect(captured.body, contains('filename="receipt.png"'));
      expect(json['title'], '已识别 · 极氪超充订单截图');
    });

    test('非 2xx 时把服务端 message / code 带进 ApiException', () async {
      final client = _client(
        (_) async => http.Response(
          jsonEncode({'code': 'invalid_request', 'message': '请填写有效的实付金额'}),
          400,
          headers: _jsonHeaders,
        ),
      );

      await expectLater(
        client.postJson('/api/records', {'costCents': 0}),
        throwsA(
          isA<ApiException>()
              .having((error) => error.message, 'message', '请填写有效的实付金额')
              .having((error) => error.statusCode, 'statusCode', 400)
              .having((error) => error.code, 'code', 'invalid_request'),
        ),
      );
    });

    test('错误体不是 JSON 时回退到 HTTP 状态码文案', () async {
      final client = _client(
        (_) async => http.Response('<html>bad gateway</html>', 502),
      );

      await expectLater(
        client.getJson('/api/energy/overview'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.message,
            'message',
            '请求失败（HTTP 502）',
          ),
        ),
      );
    });

    test('连不上服务器时给出可读文案', () async {
      final client = _client(
        (_) async => throw const SocketException('connection refused'),
      );

      await expectLater(
        client.getJson('/api/energy/overview'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.message,
            'message',
            '无法连接服务器，请检查网络后重试',
          ),
        ),
      );
    });

    test('2xx 但不是 JSON 对象时报数据格式异常', () async {
      final client = _client(
        (_) async => http.Response('not-json', 200, headers: _jsonHeaders),
      );

      await expectLater(
        client.getJson('/api/energy/overview'),
        throwsA(isA<ApiException>()),
      );
    });
  });
}
