import 'dart:io' show Platform;

import 'package:flutter/services.dart';

import '../domain/widget_snapshot.dart';

/// 原生 `AppWidgetHost` 的 Dart 桥（仅 Android 有实现）。
///
/// 原生侧只做三件事：绑定官方小组件、把 View 树拍平成节点列表、替用户点一下
/// 小组件里的刷新控件。解释字段 / 上报数据都在 Dart 侧完成。
class WidgetHost {
  WidgetHost({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  static const channelName = 'com.deepal.log/widget_host';

  final MethodChannel _channel;

  /// 只有 Android 有 AppWidgetHost；其它平台一律当作不支持。
  bool get isSupported => Platform.isAndroid;

  /// 指定包名下可绑定的小组件（`AppWidgetManager.getInstalledProvidersForPackage`）。
  Future<List<WidgetProviderInfo>> listProviders(String packageName) async {
    final raw = await _channel.invokeListMethod<Object?>('listProviders', {
      'packageName': packageName,
    });
    return [
      for (final item in raw ?? const <Object?>[])
        if (item is Map)
          parseWidgetProviderInfo(Map<Object?, Object?>.from(item)),
    ];
  }

  /// 已绑定到本 App 的 `AppWidgetHost` 的小组件。
  Future<List<BoundWidget>> boundWidgets() async {
    final raw = await _channel.invokeListMethod<Object?>('boundWidgets');
    return [
      for (final item in raw ?? const <Object?>[])
        if (item is Map) parseBoundWidget(Map<Object?, Object?>.from(item)),
    ];
  }

  /// 绑定一个小组件并返回它在宿主里的 id；绑定失败抛 [PlatformException]。
  Future<BoundWidget> bind(String packageName, String providerClass) async {
    final raw = await _channel.invokeMethod<Object?>('bind', {
      'packageName': packageName,
      'provider': providerClass,
    });
    if (raw is! Map) {
      throw PlatformException(code: 'bind_failed', message: '绑定小组件没有返回结果');
    }
    return parseBoundWidget(Map<Object?, Object?>.from(raw));
  }

  /// 给已绑定的小组件拍一张 View 树快照。
  Future<WidgetSnapshot> snapshot(int widgetId) async {
    final raw = await _channel.invokeMethod<Object?>('snapshot', {
      'widgetId': widgetId,
    });
    if (raw is! Map) {
      throw PlatformException(code: 'snapshot_failed', message: '读取小组件没有返回快照');
    }
    return parseWidgetSnapshot(Map<Object?, Object?>.from(raw));
  }

  /// 点击小组件里的某个 View（刷新控件）；点了没反应返回 false。
  Future<bool> click(int widgetId, String viewId) async {
    final result = await _channel.invokeMethod<bool>('click', {
      'widgetId': widgetId,
      'viewId': viewId,
    });
    return result ?? false;
  }
}

/// 把桥接层的异常翻成可直接展示的中文。
String describeWidgetHostError(Object error) {
  if (error is PlatformException) {
    final message = error.message;
    if (message != null && message.isNotEmpty) {
      return message;
    }
    return '系统拒绝了小组件操作（${error.code}）';
  }
  if (error is MissingPluginException) {
    return '当前平台不支持读取小组件（仅 Android）';
  }
  return '$error';
}
