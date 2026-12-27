/// 接口调用失败（网络异常或服务端返回非 2xx）。
///
/// [message] 已是可直接展示给用户的中文文案：优先取服务端返回的 `message`，
/// 网络层错误由 [ApiClient] 兜底。
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.code});

  /// 用户可读的失败原因。
  final String message;

  /// HTTP 状态码；网络异常时为 null。
  final int? statusCode;

  /// 服务端错误码，例如 `invalid_request`；非 JSON 错误体时为 null。
  final String? code;

  @override
  String toString() => message;
}
