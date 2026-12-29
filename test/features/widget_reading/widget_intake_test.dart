import 'package:deepal_log/features/widget_reading/data/widget_host.dart';
import 'package:deepal_log/features/widget_reading/data/widget_intake.dart';
import 'package:deepal_log/features/widget_reading/data/widget_reading_repository.dart';
import 'package:deepal_log/features/widget_reading/domain/widget_pack.dart';
import 'package:deepal_log/features/widget_reading/domain/widget_reading.dart';
import 'package:deepal_log/features/widget_reading/domain/widget_reading_decoder.dart';
import 'package:deepal_log/features/widget_reading/domain/widget_snapshot.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _vehicleProvider = 'deepal.com.cn.carwidget.CarAppWidgetMedium';

WidgetPack _pack() => const WidgetPack(
  schema: 1,
  id: 'deepal',
  name: '深蓝汽车',
  version: 1,
  packageName: 'deepal.com.cn.app',
  providers: [
    WidgetPackProvider(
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
      refresh: ['imgDefaultRefresh', 'tvWidgetTime'],
    ),
  ],
);

WidgetSnapshot _snapshot({bool loading = false}) => WidgetSnapshot(
  widgetId: 13,
  provider: _vehicleProvider,
  packageName: 'deepal.com.cn.app',
  nodes: [
    WidgetNode(id: 'flNotLoginView', type: 'FrameLayout', visible: false),
    WidgetNode(
      id: 'tvWidgetPowerMileage',
      type: 'TextView',
      visible: true,
      text: '343',
    ),
    WidgetNode(
      id: 'tvWidgetPowerPercent',
      type: 'TextView',
      visible: true,
      text: '76',
    ),
    WidgetNode(
      id: 'tvWidgetTime',
      type: 'TextView',
      visible: true,
      text: '22:16',
    ),
    WidgetNode(id: 'tvMainInfo', type: 'TextView', visible: true, text: '站岗中'),
    WidgetNode(id: 'pbWidgetProgress', type: 'ProgressBar', visible: loading),
    WidgetNode(id: 'imgDefaultRefresh', type: 'ImageView', visible: true),
  ],
);

class _FakeWidgetHost extends WidgetHost {
  _FakeWidgetHost() : super(channel: const MethodChannel('test/widget_host'));

  final List<BoundWidget> bound = [];
  final List<String> clicks = [];
  int snapshotsTaken = 0;
  int loadingSnapshotsLeft = 0;
  int incompleteSnapshotsLeft = 0;

  @override
  Future<List<BoundWidget>> boundWidgets() async => [...bound];

  @override
  Future<BoundWidget> bind(String packageName, String providerClass) async {
    final widget = BoundWidget(
      widgetId: 13 + bound.length,
      provider: providerClass,
      packageName: packageName,
      label: '深蓝汽车',
    );
    bound.add(widget);
    return widget;
  }

  @override
  Future<WidgetSnapshot> snapshot(int widgetId) async {
    snapshotsTaken++;
    if (incompleteSnapshotsLeft > 0) {
      incompleteSnapshotsLeft--;
      // 刚绑定完官方 App 还没推 RemoteViews：View 树里没有电量 / 续航。
      return const WidgetSnapshot(
        widgetId: 13,
        provider: _vehicleProvider,
        packageName: 'deepal.com.cn.app',
        nodes: [],
      );
    }
    final loading = loadingSnapshotsLeft > 0;
    if (loading) {
      loadingSnapshotsLeft--;
    }
    return _snapshot(loading: loading);
  }

  @override
  Future<bool> click(int widgetId, String viewId) async {
    clicks.add(viewId);
    return true;
  }
}

class _FakeReadingRepository implements WidgetReadingRepository {
  final List<WidgetReading> submitted = [];

  @override
  Future<WidgetReading> submit(WidgetReading reading) async {
    submitted.add(reading);
    return reading;
  }

  @override
  Future<WidgetReading?> latest() async => null;
}

void main() {
  test('collect：自动绑定 → 拍快照 → 解码 → 上报', () async {
    final host = _FakeWidgetHost();
    final readings = _FakeReadingRepository();
    final intake = WidgetIntake(
      host: host,
      readings: readings,
      now: () => DateTime(2026, 12, 29, 22, 20),
    );

    final result = await intake.collect(_pack());

    expect(host.bound, hasLength(1));
    expect(host.bound.single.provider, _vehicleProvider);
    expect(result.outcome.status, WidgetReadStatus.ok);
    expect(result.bindings.single.widgetId, 13);
    expect(result.saved?.batteryPercent, 76);
    expect(readings.submitted, hasLength(1));
    expect(readings.submitted.single.rangeKm, 343);
    expect(
      readings.submitted.single.capturedAt,
      DateTime(2026, 12, 29, 22, 16),
    );
  });

  test('已绑定过的小组件不再重复绑定', () async {
    final host = _FakeWidgetHost()
      ..bound.add(
        const BoundWidget(
          widgetId: 5,
          provider: _vehicleProvider,
          packageName: 'deepal.com.cn.app',
          label: '深蓝汽车',
        ),
      );
    final intake = WidgetIntake(host: host, readings: _FakeReadingRepository());

    final result = await intake.collect(_pack());

    expect(host.bound, hasLength(1));
    expect(result.bindings.single.widgetId, 5);
  });

  test('解码失败（loading）时不上报', () async {
    final host = _FakeWidgetHost()..loadingSnapshotsLeft = 99;
    final readings = _FakeReadingRepository();
    final intake = WidgetIntake(host: host, readings: readings);

    final result = await intake.collect(_pack());

    expect(result.outcome.status, WidgetReadStatus.loading);
    expect(result.saved, isNull);
    expect(readings.submitted, isEmpty);
  });

  test('refresh=true 会先点刷新控件，并等 loading 结束再读', () async {
    final host = _FakeWidgetHost()..loadingSnapshotsLeft = 2;
    final intake = WidgetIntake(
      host: host,
      readings: _FakeReadingRepository(),
      refreshDelay: Duration.zero,
      pollInterval: Duration.zero,
      refreshPolls: 5,
    );

    final result = await intake.collect(_pack(), refresh: true);

    expect(host.clicks, ['imgDefaultRefresh']);
    expect(result.outcome.status, WidgetReadStatus.ok);
    expect(host.snapshotsTaken, greaterThanOrEqualTo(3));
  });

  test('刚绑定的组件第一份 RemoteViews 还没到时会重试', () async {
    final host = _FakeWidgetHost()..incompleteSnapshotsLeft = 2;
    final intake = WidgetIntake(
      host: host,
      readings: _FakeReadingRepository(),
      pollInterval: Duration.zero,
    );

    final result = await intake.collect(_pack());

    expect(result.outcome.status, WidgetReadStatus.ok);
    expect(host.snapshotsTaken, 3);
  });
}
