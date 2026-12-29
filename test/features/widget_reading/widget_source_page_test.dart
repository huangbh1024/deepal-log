import 'package:deepal_log/app/theme/app_theme.dart';
import 'package:deepal_log/features/widget_reading/data/widget_host.dart';
import 'package:deepal_log/features/widget_reading/data/widget_pack_cache.dart';
import 'package:deepal_log/features/widget_reading/data/widget_pack_repository.dart';
import 'package:deepal_log/features/widget_reading/data/widget_reading_repository.dart';
import 'package:deepal_log/features/widget_reading/domain/providers.dart';
import 'package:deepal_log/features/widget_reading/domain/widget_pack.dart';
import 'package:deepal_log/features/widget_reading/domain/widget_reading.dart';
import 'package:deepal_log/features/widget_reading/domain/widget_snapshot.dart';
import 'package:deepal_log/features/widget_reading/presentation/widget_source_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _vehicleProvider = 'deepal.com.cn.carwidget.CarAppWidgetMedium';

const _pack = WidgetPack(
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
      refresh: ['imgDefaultRefresh'],
    ),
  ],
);

class _FakeCache implements WidgetPackCache {
  WidgetPack? pack;

  @override
  Future<WidgetPack?> read(String id) async => pack;

  @override
  Future<void> save(WidgetPack pack) async {
    this.pack = pack;
  }

  @override
  Future<void> clear(String id) async {
    pack = null;
  }
}

class _FakePackRepository implements WidgetPackRepository {
  @override
  Future<List<WidgetPackSummary>> listPacks() async => const [
    WidgetPackSummary(
      id: 'deepal',
      name: '深蓝汽车',
      version: 1,
      packageName: 'deepal.com.cn.app',
    ),
  ];

  @override
  Future<WidgetPack> downloadPack(String id) async => _pack;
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

class _FakeHost extends WidgetHost {
  _FakeHost() : super(channel: const MethodChannel('test/widget_host'));

  final List<BoundWidget> bound = [];

  @override
  Future<List<BoundWidget>> boundWidgets() async => [...bound];

  @override
  Future<BoundWidget> bind(String packageName, String providerClass) async {
    final widget = BoundWidget(
      widgetId: 13,
      provider: providerClass,
      packageName: packageName,
      label: '深蓝汽车',
    );
    bound.add(widget);
    return widget;
  }

  @override
  Future<WidgetSnapshot> snapshot(int widgetId) async => const WidgetSnapshot(
    widgetId: 13,
    provider: _vehicleProvider,
    packageName: 'deepal.com.cn.app',
    nodes: [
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
      WidgetNode(
        id: 'tvMainInfo',
        type: 'TextView',
        visible: true,
        text: '站岗中',
      ),
    ],
  );

  @override
  Future<bool> click(int widgetId, String viewId) async => true;
}

Future<void> _pump(
  WidgetTester tester, {
  required _FakeCache cache,
  required _FakeReadings readings,
  required _FakeHost host,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        widgetPackCacheProvider.overrideWithValue(cache),
        widgetPackRepositoryProvider.overrideWithValue(_FakePackRepository()),
        widgetReadingRepositoryProvider.overrideWithValue(readings),
        widgetHostProvider.overrideWithValue(host),
      ],
      child: MaterialApp(
        theme: AppTheme.light(),
        home: const WidgetSourcePage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('从本地缓存恢复适配包并列出要绑定的小组件', (tester) async {
    final cache = _FakeCache()..pack = _pack;
    await _pump(
      tester,
      cache: cache,
      readings: _FakeReadings(),
      host: _FakeHost(),
    );

    expect(find.text('深蓝汽车 · v1'), findsOneWidget);
    expect(find.textContaining('CarAppWidgetMedium'), findsOneWidget);
    expect(find.text('未绑定'), findsOneWidget);
  });

  testWidgets('点「读取并上报」后展示读数并上报服务端', (tester) async {
    final cache = _FakeCache()..pack = _pack;
    final readings = _FakeReadings();
    final host = _FakeHost();
    await _pump(tester, cache: cache, readings: readings, host: host);

    await tester.tap(find.text('读取并上报'));
    await tester.pumpAndSettle();

    expect(readings.submitted, hasLength(1));
    expect(readings.submitted.single.batteryPercent, 76);
    expect(find.text('电量'), findsOneWidget);
    expect(find.text('76%'), findsOneWidget);
    expect(find.text('343 km'), findsOneWidget);
    expect(find.text('站岗中'), findsOneWidget);
    expect(find.text('已绑定 #13'), findsOneWidget);
  });

  testWidgets('没下载配置时点读取给出提示', (tester) async {
    await _pump(
      tester,
      cache: _FakeCache(),
      readings: _FakeReadings(),
      host: _FakeHost(),
    );

    expect(find.textContaining('还没有下载配置'), findsOneWidget);
    await tester.tap(find.text('读取并上报'));
    await tester.pumpAndSettle();
    expect(find.text('请先下载小组件适配包'), findsOneWidget);
  });

  testWidgets('下载配置会写缓存并显示版本', (tester) async {
    final cache = _FakeCache();
    await _pump(
      tester,
      cache: cache,
      readings: _FakeReadings(),
      host: _FakeHost(),
    );

    await tester.tap(find.text('下载配置'));
    await tester.pumpAndSettle();

    expect(cache.pack?.id, 'deepal');
    expect(find.text('深蓝汽车 · v1'), findsOneWidget);
  });
}
