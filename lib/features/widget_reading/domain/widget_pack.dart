import '../../../core/network/json_decode.dart';

/// 深蓝官方小组件适配包的 id（`GET /api/widget-packs/deepal`）。
const deepalWidgetPackId = 'deepal';

/// 服务端下发的小组件适配包（`GET /api/widget-packs/{id}`）。
///
/// 适配包只描述「去哪个官方 App 的哪个小组件、按哪些 View id 读哪些字段」，
/// 不含任何抓取逻辑：官方 App 改版时只要服务端更新这份 JSON，客户端不用发版。
/// 思路同 pocket-car-control 的 brand pack。
class WidgetPack {
  const WidgetPack({
    required this.schema,
    required this.id,
    required this.name,
    required this.version,
    required this.packageName,
    required this.providers,
  });

  /// 客户端认识的最大适配包格式版本。
  static const supportedSchema = 1;

  final int schema;
  final String id;
  final String name;
  final int version;

  /// 官方 App 的包名，例如 `deepal.com.cn.app`。
  final String packageName;

  /// 需要绑定的小组件，按角色区分。
  final List<WidgetPackProvider> providers;

  /// 取指定角色的小组件；适配包里没有该角色时返回 null。
  WidgetPackProvider? providerForRole(String role) {
    for (final provider in providers) {
      if (provider.role == role) {
        return provider;
      }
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
    'schema': schema,
    'id': id,
    'name': name,
    'version': version,
    'packageName': packageName,
    'providers': [for (final provider in providers) provider.toJson()],
  };
}

/// 一个小组件：类名 + 字段映射 + 可见性守卫 + 刷新控件。
class WidgetPackProvider {
  const WidgetPackProvider({
    required this.role,
    required this.provider,
    required this.fields,
    required this.guards,
    required this.refresh,
  });

  /// 角色：`vehicle`（车况主卡）、`dailyReport`（昨日行车报告）。
  final String role;

  /// 小组件类名，例如 `deepal.com.cn.carwidget.CarAppWidgetMedium`。
  final String provider;

  /// 语义字段名 → View id。
  final Map<String, String> fields;

  final WidgetPackGuards guards;

  /// 刷新时可点击的 View id（按顺序取第一个存在的）。
  final List<String> refresh;

  Map<String, dynamic> toJson() => {
    'role': role,
    'provider': provider,
    'fields': fields,
    'guards': guards.toJson(),
    'refresh': refresh,
  };
}

/// 可见性守卫：适配包命中这些 View 时，快照不能当正常数据用。
class WidgetPackGuards {
  const WidgetPackGuards({
    required this.blockIfVisible,
    required this.loadingIfVisible,
  });

  /// 这些 View 可见 = 未登录 / 无权限，整条快照作废。
  final List<String> blockIfVisible;

  /// 这些 View 可见 = 正在刷新，稍后再读。
  final List<String> loadingIfVisible;

  Map<String, dynamic> toJson() => {
    'blockIfVisible': blockIfVisible,
    'loadingIfVisible': loadingIfVisible,
  };
}

/// `GET /api/widget-packs` 列表里的单项摘要。
class WidgetPackSummary {
  const WidgetPackSummary({
    required this.id,
    required this.name,
    required this.version,
    required this.packageName,
  });

  final String id;
  final String name;
  final int version;
  final String packageName;
}

/// 接口 JSON → [WidgetPack]；字段缺失或类型不符时抛 [FormatException]。
WidgetPack parseWidgetPack(Map<String, dynamic> json) {
  final schema = jsonInt(json['schema'], 'schema');
  if (schema > WidgetPack.supportedSchema) {
    throw FormatException(
      '适配包格式版本 $schema 高于客户端支持的 ${WidgetPack.supportedSchema}，请先升级 App',
    );
  }
  return WidgetPack(
    schema: schema,
    id: jsonString(json['id'], 'id'),
    name: jsonString(json['name'], 'name'),
    version: jsonInt(json['version'], 'version'),
    packageName: jsonString(json['packageName'], 'packageName'),
    providers: [
      for (final raw in jsonArray(json['providers'], 'providers'))
        _parseProvider(raw),
    ],
  );
}

WidgetPackProvider _parseProvider(Object? raw) {
  final json = jsonObject(raw, 'providers[]');
  final fieldsJson = jsonObject(json['fields'], 'providers[].fields');
  final guardsJson = jsonObject(json['guards'], 'providers[].guards');
  return WidgetPackProvider(
    role: jsonString(json['role'], 'providers[].role'),
    provider: jsonString(json['provider'], 'providers[].provider'),
    fields: {
      for (final entry in fieldsJson.entries)
        entry.key: jsonString(entry.value, 'providers[].fields.${entry.key}'),
    },
    guards: WidgetPackGuards(
      blockIfVisible: jsonStringList(
        guardsJson['blockIfVisible'],
        'providers[].guards.blockIfVisible',
      ),
      loadingIfVisible: jsonStringList(
        guardsJson['loadingIfVisible'],
        'providers[].guards.loadingIfVisible',
      ),
    ),
    refresh: jsonStringList(json['refresh'], 'providers[].refresh'),
  );
}

/// 可选字符串数组：字段缺省时按空数组处理。
List<String> jsonStringList(Object? value, String field) {
  if (value == null) {
    return const [];
  }
  return [
    for (final item in jsonArray(value, field)) jsonString(item, '$field[]'),
  ];
}

WidgetPackSummary parseWidgetPackSummary(Object? raw) {
  final json = jsonObject(raw, 'packs[]');
  return WidgetPackSummary(
    id: jsonString(json['id'], 'packs[].id'),
    name: jsonString(json['name'], 'packs[].name'),
    version: jsonInt(json['version'], 'packs[].version'),
    packageName: jsonString(json['packageName'], 'packs[].packageName'),
  );
}
