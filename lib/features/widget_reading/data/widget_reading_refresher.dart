import '../domain/widget_pack.dart';
import 'widget_host.dart';
import 'widget_intake.dart';
import 'widget_pack_cache.dart';
import 'widget_reading_repository.dart';

/// 首页下拉刷新时同步官方小组件读数的状态。
enum WidgetReadingRefreshStatus {
  /// 已让小组件刷新，并成功上报一条新读数。
  refreshed,

  /// 当前平台没有 AppWidgetHost（仅 Android 支持）。
  unsupported,

  /// 用户还没在「车况数据源」下载适配包。
  notConfigured,

  /// 适配包里有小组件尚未绑定。
  notBound,

  /// 读了小组件，但读数不可用（刷新中、未登录、缺字段等），没有上报。
  stale,

  /// 缓存、原生桥或上报接口抛错。
  failed,
}

/// 同步结果；[message] 非空时首页用它提示用户。
class WidgetReadingRefreshResult {
  const WidgetReadingRefreshResult(this.status, {this.message = ''});

  final WidgetReadingRefreshStatus status;
  final String message;
}

/// 首页刷新复用的小组件同步编排。
///
/// 只刷新已经完成配置和绑定的小组件：下拉是随手手势，不能在这里触发系统
/// 绑定授权页。首次配置仍走「我的 → 车况数据源」。
class WidgetReadingRefresher {
  WidgetReadingRefresher({
    required this._cache,
    required this._host,
    required this._readings,
    this._refreshDelay = const Duration(milliseconds: 1500),
    this._pollInterval = const Duration(milliseconds: 800),
    this._refreshPolls = 12,
  });

  final WidgetPackCache _cache;
  final WidgetHost _host;
  final WidgetReadingRepository _readings;
  final Duration _refreshDelay;
  final Duration _pollInterval;
  final int _refreshPolls;

  Future<WidgetReadingRefreshResult> refresh() async {
    if (!_host.isSupported) {
      return const WidgetReadingRefreshResult(
        WidgetReadingRefreshStatus.unsupported,
      );
    }

    try {
      final pack = await _cache.read(deepalWidgetPackId);
      if (pack == null) {
        return const WidgetReadingRefreshResult(
          WidgetReadingRefreshStatus.notConfigured,
        );
      }

      final bound = await _host.boundWidgets();
      final boundProviders = {for (final widget in bound) widget.provider};
      if (pack.providers.any(
        (provider) => !boundProviders.contains(provider.provider),
      )) {
        return const WidgetReadingRefreshResult(
          WidgetReadingRefreshStatus.notBound,
        );
      }

      final intake = WidgetIntake(
        host: _host,
        readings: _readings,
        refreshDelay: _refreshDelay,
        pollInterval: _pollInterval,
        refreshPolls: _refreshPolls,
      );
      final result = await intake.collect(pack, refresh: true);
      if (result.outcome.isOk && result.saved != null) {
        return const WidgetReadingRefreshResult(
          WidgetReadingRefreshStatus.refreshed,
        );
      }
      return WidgetReadingRefreshResult(
        WidgetReadingRefreshStatus.stale,
        message: result.outcome.message,
      );
    } catch (error) {
      return WidgetReadingRefreshResult(
        WidgetReadingRefreshStatus.failed,
        message: '刷新小组件失败：${describeWidgetHostError(error)}',
      );
    }
  }
}
