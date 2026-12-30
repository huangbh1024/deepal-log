import 'package:deepal_log/features/widget_reading/data/widget_host.dart';
import 'package:deepal_log/features/widget_reading/data/widget_pack_cache.dart';
import 'package:deepal_log/features/widget_reading/data/widget_reading_refresher.dart';
import 'package:deepal_log/features/widget_reading/data/widget_reading_repository.dart';
import 'package:deepal_log/features/widget_reading/domain/widget_pack.dart';
import 'package:deepal_log/features/widget_reading/domain/widget_reading.dart';
import 'package:deepal_log/features/widget_reading/domain/widget_snapshot.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _vehicleProvider = 'deepal.com.cn.carwidget.CarAppWidgetMedium';
const _dailyReportProvider = 'deepal.com.cn.carwidget.DailyReportAppWidget';

const _vehiclePackProvider = WidgetPackProvider(
  role: 'vehicle',
  provider: _vehicleProvider,
  fields: {
    'rangeKm': 'tvWidgetPowerMileage',
    'batteryPercent': 'tvWidgetPowerPercent',
    'statusText': 'tvMainInfo',
    'updatedAt': 'tvWidgetTime',
  },
  guards: WidgetPackGuards(
    blockIfVisible: ['flNotLoginView'],
    loadingIfVisible: ['pbWidgetProgress'],
  ),
  refresh: ['imgDefaultRefresh'],
);

const _pack = WidgetPack(
  schema: 1,
  id: 'deepal',
  name: '深蓝汽车',
  version: 1,
  packageName: 'deepal.com.cn.app',
  providers: [_vehiclePackProvider],
);

class _FakeCache implements WidgetPackCache {
  _FakeCache(this.pack);

  WidgetPack? pack;
  int reads = 0;

  @override
  Future<WidgetPack?> read(String id) async {
    reads++;
    return pack;
  }

  @override
  Future<void> save(WidgetPack pack) async {
    this.pack = pack;
  }

  @override
  Future<void> clear(String id) async {
    pack = null;
  }
}

class _FakeHost extends WidgetHost {
  _FakeHost({this.supported = true})
    : super(channel: const MethodChannel('test/widget_host'));

  final bool supported;
  final List<BoundWidget> bound = [];
  final List<String> clicks = [];
  int loadingSnapshotsLeft = 0;
  Object? snapshotError;

  @override
  bool get isSupported => supported;

  @override
  Future<List<BoundWidget>> boundWidgets() async => [...bound];

  @override
  Future<BoundWidget> bind(String packageName, String providerClass) {
    throw StateError('首页刷新不应触发小组件绑定');
  }

  @override
  Future<WidgetSnapshot> snapshot(int widgetId) async {
    final error = snapshotError;
    if (error != null) {
      throw error;
    }
    final loading = loadingSnapshotsLeft > 0;
    if (loading) {
      loadingSnapshotsLeft--;
    }
    return WidgetSnapshot(
      widgetId: widgetId,
      provider: _vehicleProvider,
      packageName: 'deepal.com.cn.app',
      nodes: [
        const WidgetNode(
          id: 'tvWidgetPowerMileage',
          type: 'TextView',
          visible: true,
          text: '343',
        ),
        const WidgetNode(
          id: 'tvWidgetPowerPercent',
          type: 'TextView',
          visible: true,
          text: '76',
        ),
        const WidgetNode(
          id: 'tvWidgetTime',
          type: 'TextView',
          visible: true,
          text: '22:16',
        ),
        const WidgetNode(
          id: 'tvMainInfo',
          type: 'TextView',
          visible: true,
          text: '站岗中',
        ),
        WidgetNode(
          id: 'pbWidgetProgress',
          type: 'ProgressBar',
          visible: loading,
        ),
        const WidgetNode(
          id: 'imgDefaultRefresh',
          type: 'ImageView',
          visible: true,
        ),
      ],
    );
  }

  @override
  Future<bool> click(int widgetId, String viewId) async {
    clicks.add(viewId);
    return true;
  }
}

class _FakeReadings implements WidgetReadingRepository {
  final List<WidgetReading> submitted = [];

  @override
  Future<WidgetReading> submit(WidgetReading reading) async {
    submitted.add(reading);
    return reading;
  }

  @override
  Future<WidgetReading?> latest() async => null;
}

BoundWidget _boundVehicle() => const BoundWidget(
  widgetId: 13,
  provider: _vehicleProvider,
  packageName: 'deepal.com.cn.app',
  label: '深蓝汽车',
);

WidgetReadingRefresher _refresher({
  required _FakeCache cache,
  required _FakeHost host,
  required _FakeReadings readings,
  int refreshPolls = 2,
}) => WidgetReadingRefresher(
  cache: cache,
  host: host,
  readings: readings,
  refreshDelay: Duration.zero,
  pollInterval: Duration.zero,
  refreshPolls: refreshPolls,
);

void main() {
  test('非 Android 平台直接跳过，不读缓存', () async {
    final cache = _FakeCache(_pack);
    final host = _FakeHost(supported: false);
    final readings = _FakeReadings();

    final result = await _refresher(
      cache: cache,
      host: host,
      readings: readings,
    ).refresh();

    expect(result.status, WidgetReadingRefreshStatus.unsupported);
    expect(result.message, isEmpty);
    expect(cache.reads, 0);
    expect(host.clicks, isEmpty);
    expect(readings.submitted, isEmpty);
  });

  test('未下载适配包时跳过，不弹提示', () async {
    final cache = _FakeCache(null);
    final host = _FakeHost();
    final readings = _FakeReadings();

    final result = await _refresher(
      cache: cache,
      host: host,
      readings: readings,
    ).refresh();

    expect(result.status, WidgetReadingRefreshStatus.notConfigured);
    expect(result.message, isEmpty);
    expect(host.clicks, isEmpty);
    expect(readings.submitted, isEmpty);
  });

  test('适配包里有小组件未绑定时不自动绑定、不读取', () async {
    const packWithReport = WidgetPack(
      schema: 1,
      id: 'deepal',
      name: '深蓝汽车',
      version: 1,
      packageName: 'deepal.com.cn.app',
      providers: [
        _vehiclePackProvider,
        WidgetPackProvider(
          role: 'dailyReport',
          provider: _dailyReportProvider,
          fields: {},
          guards: WidgetPackGuards(blockIfVisible: [], loadingIfVisible: []),
          refresh: [],
        ),
      ],
    );
    final cache = _FakeCache(packWithReport);
    final host = _FakeHost()..bound.add(_boundVehicle());
    final readings = _FakeReadings();

    final result = await _refresher(
      cache: cache,
      host: host,
      readings: readings,
    ).refresh();

    expect(result.status, WidgetReadingRefreshStatus.notBound);
    expect(result.message, isEmpty);
    expect(host.clicks, isEmpty);
    expect(readings.submitted, isEmpty);
  });

  test('已绑定时点小组件刷新并上报新读数', () async {
    final cache = _FakeCache(_pack);
    final host = _FakeHost()..bound.add(_boundVehicle());
    final readings = _FakeReadings();

    final result = await _refresher(
      cache: cache,
      host: host,
      readings: readings,
    ).refresh();

    expect(result.status, WidgetReadingRefreshStatus.refreshed);
    expect(result.message, isEmpty);
    expect(host.clicks, ['imgDefaultRefresh']);
    expect(readings.submitted, hasLength(1));
    expect(readings.submitted.single.batteryPercent, 76);
    expect(readings.submitted.single.rangeKm, 343);
  });

  test('小组件仍在刷新时返回提示且不上报', () async {
    final cache = _FakeCache(_pack);
    final host = _FakeHost()
      ..bound.add(_boundVehicle())
      ..loadingSnapshotsLeft = 99;
    final readings = _FakeReadings();

    final result = await _refresher(
      cache: cache,
      host: host,
      readings: readings,
    ).refresh();

    expect(result.status, WidgetReadingRefreshStatus.stale);
    expect(result.message, '小组件正在刷新，请稍后再读');
    expect(readings.submitted, isEmpty);
  });

  test('原生桥抛错时转为失败结果，不向首页抛异常', () async {
    final cache = _FakeCache(_pack);
    final host = _FakeHost()
      ..bound.add(_boundVehicle())
      ..snapshotError = PlatformException(
        code: 'snapshot_failed',
        message: '读取小组件没有返回快照',
      );
    final readings = _FakeReadings();

    final result = await _refresher(
      cache: cache,
      host: host,
      readings: readings,
    ).refresh();

    expect(result.status, WidgetReadingRefreshStatus.failed);
    expect(result.message, '刷新小组件失败：读取小组件没有返回快照');
    expect(readings.submitted, isEmpty);
  });
}
