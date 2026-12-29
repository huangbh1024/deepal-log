/// 原生 `AppWidgetHost` 对某一个已绑定小组件拍下的 View 树快照。
///
/// 原生侧只负责把 View 树原样铺平成节点列表；「哪个 id 是电量、哪个是续航」
/// 由 Dart 按服务端下发的适配包解释。
class WidgetSnapshot {
  const WidgetSnapshot({
    required this.widgetId,
    required this.provider,
    required this.packageName,
    required this.nodes,
  });

  final int widgetId;

  /// 小组件类名，例如 `deepal.com.cn.carwidget.CarAppWidgetMedium`。
  final String provider;
  final String packageName;
  final List<WidgetNode> nodes;

  /// 按 View id 找节点；同 id 取第一个。
  WidgetNode? nodeById(String id) {
    for (final node in nodes) {
      if (node.id == id) {
        return node;
      }
    }
    return null;
  }

  /// id 对应的节点是否可见（visibility == VISIBLE）。
  bool isVisible(String id) => nodeById(id)?.visible ?? false;

  /// 列表里任意一个 View 可见就返回 true。
  bool anyVisible(List<String> ids) => ids.any(isVisible);
}

/// View 树上的一个节点。
class WidgetNode {
  const WidgetNode({
    required this.id,
    required this.type,
    required this.visible,
    this.text,
    this.progress,
    this.max,
  });

  /// 资源 entry name（`R.id.xxx` 的 `xxx`）；取不到时为空串。
  final String id;

  /// View 的简单类名，如 `TextView` / `ProgressBar`。
  final String type;

  /// 节点自身及其所有祖先都可见时才为 true。
  ///
  /// 原生侧在遍历时已经沿路径算好（深蓝的 `car_report_day_ava_oil` 就是
  /// 自身 VISIBLE、父布局 GONE 的情况），Dart 侧不用再关心父子关系。
  final bool visible;

  /// `TextView.getText()`；非文本节点为 null。
  final String? text;

  /// `ProgressBar.getProgress()`；非进度条为 null。
  final int? progress;
  final int? max;

  /// 文本类节点的文本（去首尾空白）；没有文本时返回 null。
  String? get trimmedText {
    final value = text?.trim();
    return value == null || value.isEmpty ? null : value;
  }
}

/// MethodChannel 返回的 `Map<Object?, Object?>` → [WidgetSnapshot]。
WidgetSnapshot parseWidgetSnapshot(Map<Object?, Object?> raw) {
  final widgetId = raw['widgetId'];
  final provider = raw['provider'];
  final packageName = raw['packageName'];
  final nodes = raw['nodes'];
  if (widgetId is! int || provider is! String || packageName is! String) {
    throw const FormatException('小组件快照缺少 widgetId / provider / packageName');
  }
  if (nodes is! List) {
    throw const FormatException('小组件快照缺少 nodes 数组');
  }
  return WidgetSnapshot(
    widgetId: widgetId,
    provider: provider,
    packageName: packageName,
    nodes: [
      for (final node in nodes)
        if (node is Map) _parseNode(node),
    ],
  );
}

WidgetNode _parseNode(Map<Object?, Object?> raw) {
  final id = raw['id'];
  final type = raw['type'];
  final visible = raw['visible'];
  return WidgetNode(
    id: id is String ? id : '',
    type: type is String ? type : '',
    visible: visible is bool ? visible : false,
    text: raw['text'] is String ? raw['text'] as String : null,
    progress: raw['progress'] is int ? raw['progress'] as int : null,
    max: raw['max'] is int ? raw['max'] as int : null,
  );
}

/// 已绑定到本 App `AppWidgetHost` 的一个小组件。
class BoundWidget {
  const BoundWidget({
    required this.widgetId,
    required this.provider,
    required this.packageName,
    required this.label,
  });

  final int widgetId;
  final String provider;
  final String packageName;
  final String label;
}

BoundWidget parseBoundWidget(Map<Object?, Object?> raw) {
  final widgetId = raw['widgetId'];
  final provider = raw['provider'];
  final packageName = raw['packageName'];
  if (widgetId is! int || provider is! String || packageName is! String) {
    throw const FormatException('已绑定小组件缺少 widgetId / provider / packageName');
  }
  return BoundWidget(
    widgetId: widgetId,
    provider: provider,
    packageName: packageName,
    label: raw['label'] is String ? raw['label'] as String : '',
  );
}

/// 指定包名下可绑定的小组件（`AppWidgetManager.getInstalledProvidersForPackage`）。
class WidgetProviderInfo {
  const WidgetProviderInfo({
    required this.className,
    required this.label,
    required this.minWidth,
    required this.minHeight,
  });

  final String className;
  final String label;
  final int minWidth;
  final int minHeight;
}

WidgetProviderInfo parseWidgetProviderInfo(Map<Object?, Object?> raw) {
  final className = raw['className'];
  if (className is! String) {
    throw const FormatException('小组件 provider 缺少 className');
  }
  return WidgetProviderInfo(
    className: className,
    label: raw['label'] is String ? raw['label'] as String : '',
    minWidth: raw['minWidth'] is int ? raw['minWidth'] as int : 0,
    minHeight: raw['minHeight'] is int ? raw['minHeight'] as int : 0,
  );
}
