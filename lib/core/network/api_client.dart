import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

/// deepal-log-api 的最小 HTTP 封装：拼地址、JSON 编解码与统一错误映射。
///
/// 约定见 `docs/api-contract.md`：非 2xx 统一 `{ "code": "…", "message": "…" }`，
/// [ApiException.message] 直接展示给用户。
class ApiClient {
  ApiClient({
    required this.baseUrl,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
  }) : _http = httpClient ?? http.Client();

  /// 服务根地址，例如 `http://114.132.222.155:18080`。
  final String baseUrl;

  /// 单次请求超时；到点后按网络失败处理。
  final Duration timeout;

  final http.Client _http;

  static const _jsonHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json; charset=utf-8',
  };

  /// GET 并解析 JSON 对象响应。
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? query,
  }) => _send(() => _http.get(_uri(path, query)));

  /// POST JSON 请求体并解析 JSON 对象响应。
  Future<Map<String, dynamic>> postJson(
    String path,
    Map<String, dynamic> body,
  ) => _send(
    () => _http.post(_uri(path), headers: _jsonHeaders, body: jsonEncode(body)),
  );

  /// PATCH JSON 请求体并解析 JSON 对象响应。
  Future<Map<String, dynamic>> patchJson(
    String path,
    Map<String, dynamic> body,
  ) => _send(
    () =>
        _http.patch(_uri(path), headers: _jsonHeaders, body: jsonEncode(body)),
  );

  /// 以 multipart/form-data 上传单个文件字段（OCR 票据图片）。
  Future<Map<String, dynamic>> postFile(
    String path, {
    required String field,
    required List<int> bytes,
    required String filename,
  }) => _send(() async {
    final request = http.MultipartRequest('POST', _uri(path))
      ..files.add(
        http.MultipartFile.fromBytes(field, bytes, filename: filename),
      );
    final streamed = await _http.send(request);
    return http.Response.fromStream(streamed);
  });

  /// 释放底层连接池；由 Provider 销毁时调用。
  void close() => _http.close();

  Uri _uri(String path, [Map<String, String>? query]) {
    final root = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final uri = Uri.parse('$root$path');
    if (query == null || query.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: query);
  }

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() send,
  ) async {
    final http.Response response;
    try {
      response = await send().timeout(timeout);
    } on TimeoutException {
      throw const ApiException('请求超时，请检查网络后重试');
    } on SocketException {
      throw const ApiException('无法连接服务器，请检查网络后重试');
    } on http.ClientException catch (error) {
      throw ApiException('网络请求失败：${error.message}');
    }

    final body = _decodeJson(response);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (body is Map<String, dynamic>) {
        return body;
      }
      throw ApiException('服务返回的数据格式异常', statusCode: response.statusCode);
    }
    throw _errorFrom(response.statusCode, body);
  }

  Object? _decodeJson(http.Response response) {
    final text = utf8.decode(response.bodyBytes, allowMalformed: true).trim();
    if (text.isEmpty) {
      return null;
    }
    try {
      return jsonDecode(text);
    } on FormatException {
      return null;
    }
  }

  ApiException _errorFrom(int statusCode, Object? body) {
    if (body is Map<String, dynamic>) {
      final message = body['message'];
      final code = body['code'];
      if (message is String && message.isNotEmpty) {
        return ApiException(
          message,
          statusCode: statusCode,
          code: code is String ? code : null,
        );
      }
    }
    return ApiException('请求失败（HTTP $statusCode）', statusCode: statusCode);
  }
}

/// 解析响应体；把 [FormatException] 统一转成可展示的 [ApiException]。
T decodeResponse<T>(T Function() parse) {
  try {
    return parse();
  } on FormatException catch (error) {
    throw ApiException('服务返回的数据格式异常：${error.message}');
  }
}
