import '../domain/widget_pack.dart';
import '../domain/widget_reading.dart';
import '../domain/widget_reading_decoder.dart';
import '../domain/widget_snapshot.dart';
import 'widget_host.dart';
import 'widget_reading_repository.dart';

/// 一次「读小组件 → 上报服务端」的结果。
class WidgetIntakeResult {
  const WidgetIntakeResult({
    required this.outcome,
    required this.bindings,
    this.saved,
  });

  /// 解码结果（状态 + 说明 + 读数）。
  final WidgetReadOutcome outcome;

  /// 这一轮用到的已绑定小组件（适配包里每个 provider 一个）。
  final List<BoundWidget> bindings;

  /// 上报成功后服务端回存的读数；解码失败或没上报时为 null。
  final WidgetReading? saved;
}

/// 编排：绑定适配包里的小组件 → 拍 View 树快照 → 按适配包解码 → 上报服务端。
class WidgetIntake {
  WidgetIntake({
    required this._host,
    required this._readings,
    DateTime Function()? now,
    this._refreshDelay = const Duration(milliseconds: 1500),
    this._pollInterval = const Duration(milliseconds: 800),
    this._refreshPolls = 12,
  }) : _now = now ?? DateTime.now;

  final WidgetHost _host;
  final WidgetReadingRepository _readings;
  final DateTime Function() _now;
  final Duration _refreshDelay;
  final Duration _pollInterval;
  final int _refreshPolls;

  /// 把适配包里的每个 provider 都绑上（已绑过的直接复用）。
  ///
  /// 返回 bindings（每个 role 一个）以及这一轮有没有新绑定的小组件。
  Future<({List<BoundWidget> bindings, bool fresh})> _bindAll(
    WidgetPack pack,
  ) async {
    final existing = await _host.boundWidgets();
    final bindings = <BoundWidget>[];
    var fresh = false;
    for (final provider in pack.providers) {
      final match = _findBound(existing, provider.provider);
      if (match != null) {
        bindings.add(match);
        continue;
      }
      bindings.add(await _host.bind(pack.packageName, provider.provider));
      fresh = true;
    }
    return (bindings: bindings, fresh: fresh);
  }

  /// 读一轮并上报。
  ///
  /// [refresh] 为 true 时先点一下小组件里的刷新控件再读（深蓝的 RemoteViews
  /// 只有用户点击刷新才会去拉最新车况）。
  Future<WidgetIntakeResult> collect(
    WidgetPack pack, {
    bool refresh = false,
  }) async {
    final bound = await _bindAll(pack);
    final bindings = bound.bindings;
    if (refresh) {
      await _clickRefresh(pack, bindings);
      await Future<void>.delayed(_refreshDelay);
    }

    var result = await _readOnce(pack, bindings);
    // 两种情况要多等几轮：刚点完刷新小组件还在转圈；刚绑定的小组件要等官方 App
    // 推送第一份 RemoteViews（这时候还读不到电量 / 续航）。
    var polls = 0;
    while (polls < _refreshPolls && _shouldWait(result, refresh, bound.fresh)) {
      await Future<void>.delayed(_pollInterval);
      result = await _readOnce(pack, bindings);
      polls++;
    }
    return result;
  }

  bool _shouldWait(WidgetIntakeResult result, bool refresh, bool fresh) {
    if (refresh && result.outcome.status == WidgetReadStatus.loading) {
      return true;
    }
    return fresh && result.outcome.status == WidgetReadStatus.incomplete;
  }

  Future<WidgetIntakeResult> _readOnce(
    WidgetPack pack,
    List<BoundWidget> bindings,
  ) async {
    final snapshots = <WidgetSnapshot>[];
    for (final binding in bindings) {
      snapshots.add(await _host.snapshot(binding.widgetId));
    }
    final outcome = decodeWidgetReading(
      pack: pack,
      snapshots: snapshots,
      now: _now(),
    );
    if (!outcome.isOk) {
      return WidgetIntakeResult(outcome: outcome, bindings: bindings);
    }
    final saved = await _readings.submit(outcome.reading!);
    return WidgetIntakeResult(
      outcome: outcome,
      bindings: bindings,
      saved: saved,
    );
  }

  Future<void> _clickRefresh(
    WidgetPack pack,
    List<BoundWidget> bindings,
  ) async {
    for (final binding in bindings) {
      WidgetPackProvider? provider;
      for (final candidate in pack.providers) {
        if (candidate.provider == binding.provider) {
          provider = candidate;
          break;
        }
      }
      if (provider == null) {
        continue;
      }
      final snapshot = await _host.snapshot(binding.widgetId);
      final viewId = firstRefreshViewId(provider, snapshot);
      if (viewId != null) {
        await _host.click(binding.widgetId, viewId);
      }
    }
  }

  BoundWidget? _findBound(List<BoundWidget> existing, String provider) {
    for (final binding in existing) {
      if (binding.provider == provider) {
        return binding;
      }
    }
    return null;
  }
}
