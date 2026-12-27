/// 应用级常量。
///
/// [appName] 会被 `tool/rename_project.sh` 一并替换为新的显示名；
/// 页面标题统一引用这里，不要在各处硬编码应用名。
class AppConfig {
  const AppConfig._();

  static const appName = '深蓝日志';

  /// deepal-log-api 的服务地址。
  ///
  /// 构建时可用 `--dart-define=API_BASE_URL=http://host:port` 覆盖，
  /// 默认指向已部署好的那台服务器。
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://114.132.222.155:18080',
  );
}
