/// 接口 JSON → 领域模型的取值助手。
///
/// 统一在这里校验字段类型：缺字段或类型不符直接抛 [FormatException]，
/// 由仓库层转成可展示的 [ApiException]，避免静默的默认值把脏数据带进 UI。
library;

Map<String, dynamic> jsonObject(Object? value, String field) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  throw FormatException('$field 应为 JSON 对象');
}

List<Object?> jsonArray(Object? value, String field) {
  if (value is List) {
    return value;
  }
  throw FormatException('$field 应为 JSON 数组');
}

String jsonString(Object? value, String field) {
  if (value is String) {
    return value;
  }
  throw FormatException('$field 应为字符串');
}

String? jsonStringOrNull(Object? value, String field) =>
    value == null ? null : jsonString(value, field);

bool jsonBool(Object? value, String field) {
  if (value is bool) {
    return value;
  }
  throw FormatException('$field 应为布尔值');
}

int jsonInt(Object? value, String field) {
  if (value is int) {
    return value;
  }
  if (value is num && value == value.roundToDouble()) {
    return value.toInt();
  }
  throw FormatException('$field 应为整数');
}

double jsonDouble(Object? value, String field) {
  if (value is num) {
    return value.toDouble();
  }
  throw FormatException('$field 应为数字');
}

DateTime jsonDateTime(Object? value, String field) {
  final text = jsonString(value, field);
  final parsed = DateTime.tryParse(text);
  if (parsed == null) {
    throw FormatException('$field 不是合法的 ISO-8601 时间：$text');
  }
  return parsed;
}

/// 按枚举的 `name` 解析接口下发的英文 code。
T jsonEnum<T extends Enum>(List<T> values, Object? value, String field) {
  final code = jsonString(value, field);
  for (final candidate in values) {
    if (candidate.name == code) {
      return candidate;
    }
  }
  throw FormatException('$field 的枚举值 $code 不在客户端预期范围内');
}
