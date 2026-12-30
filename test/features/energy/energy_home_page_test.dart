import 'package:deepal_log/app/app.dart';
import 'package:deepal_log/core/network/api_exception.dart';
import 'package:deepal_log/features/energy/data/energy_repository.dart';
import 'package:deepal_log/features/energy/data/mock_energy_repository.dart';
import 'package:deepal_log/features/energy/domain/energy_models.dart';
import 'package:deepal_log/features/energy/domain/record_energy_models.dart';
import 'package:deepal_log/features/energy/presentation/energy_home_page.dart';
import 'package:deepal_log/features/widget_reading/data/widget_reading_refresher.dart';
import 'package:deepal_log/features/widget_reading/domain/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/app_overrides.dart';

class _FailingEnergyRepository implements EnergyRepository {
  @override
  Future<EnergyOverview> fetchOverview() async {
    throw StateError('离线');
  }
}

/// 返回带可替换电量 / 续航的总览，并记录每次请求。
class _WidgetDrivenEnergyRepository implements EnergyRepository {
  _WidgetDrivenEnergyRepository(this.events);

  final List<String> events;
  final _mock = MockEnergyRepository(delay: Duration.zero);
  int calls = 0;
  int? batteryPercent;
  int? rangeKm;

  @override
  Future<EnergyOverview> fetchOverview() async {
    calls++;
    events.add('overview-fetch');
    final base = await _mock.fetchOverview();
    final vehicle = base.vehicle;
    return EnergyOverview(
      vehicle: VehicleStatus(
        name: vehicle.name,
        powertrain: vehicle.powertrain,
        online: vehicle.online,
        rangeKm: rangeKm ?? vehicle.rangeKm,
        batteryPercent: batteryPercent ?? vehicle.batteryPercent,
        updatedAt: vehicle.updatedAt,
        modeLabel: vehicle.modeLabel,
        location: vehicle.location,
        maintenanceDaysLeft: vehicle.maintenanceDaysLeft,
        maintenanceKmLeft: vehicle.maintenanceKmLeft,
        unreadNotifications: vehicle.unreadNotifications,
      ),
      cost: base.cost,
      quickMetrics: base.quickMetrics,
      trendPeriods: base.trendPeriods,
      expenses: base.expenses,
      recentRecords: base.recentRecords,
    );
  }
}

/// 替身只验证首页编排：何时同步小组件、何时重拉总览。真实读取见
/// widget_reading_refresher_test.dart。
class _FakeWidgetRefresher implements WidgetReadingRefresher {
  _FakeWidgetRefresher({
    required this.events,
    this.result = const WidgetReadingRefreshResult(
      WidgetReadingRefreshStatus.refreshed,
    ),
    this.onRefresh,
  });

  final List<String> events;
  final WidgetReadingRefreshResult result;
  final VoidCallback? onRefresh;

  @override
  Future<WidgetReadingRefreshResult> refresh() async {
    events.add('widget-start');
    onRefresh?.call();
    events.add('widget-done');
    return result;
  }
}

/// 固定为设计稿的 390 宽手机视口，避免宽松宽度掩盖布局溢出。
void _usePhoneViewport(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 1600);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// 启动 App；返回记一笔的假仓库，便于断言提交了什么。
Future<FakeRecordRepository> _pumpApp(
  WidgetTester tester, {
  EnergyRepository? repository,
  FakeRecordRepository? record,
  List<Override> extraOverrides = const [],
}) async {
  _usePhoneViewport(tester);
  final recorder = record ?? FakeRecordRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...appOverrides(
          energy: repository ?? MockEnergyRepository(delay: Duration.zero),
          record: recorder,
        ),
        ...extraOverrides,
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
  return recorder;
}

Future<void> _pullToRefresh(WidgetTester tester) async {
  final scrollView = find.descendant(
    of: find.byType(EnergyHomePage),
    matching: find.byType(SingleChildScrollView),
  );
  await tester.drag(scrollView, const Offset(0, 400));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('能耗首页展示设计稿的全部区块与关键数据', (tester) async {
    await _pumpApp(tester);

    expect(find.text('智行能耗'), findsOneWidget);
    expect(find.text('纯电 · 在线'), findsOneWidget);
    expect(find.text('车辆信息'), findsOneWidget);
    expect(find.text('¥0.42'), findsOneWidget);
    expect(find.text('快捷数据'), findsOneWidget);
    expect(find.text('今日行程'), findsOneWidget);
    expect(find.text('花费趋势'), findsOneWidget);
    expect(find.text('开销构成'), findsOneWidget);
    expect(find.text('最近记录'), findsOneWidget);
    expect(find.text('行程回顾'), findsOneWidget);
    expect(find.text('续航达成率'), findsOneWidget);
    expect(find.byKey(const ValueKey('energy-trend-chart')), findsOneWidget);
    expect(find.byKey(const ValueKey('expense-donut')), findsOneWidget);
  });

  testWidgets('切换趋势周期会更新总额与环比文案', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('7天'));
    await tester.pumpAndSettle();

    expect(find.text('¥218'), findsOneWidget);
    expect(find.text('比上期少 ¥18'), findsOneWidget);

    await tester.tap(find.text('1年'));
    await tester.pumpAndSettle();

    expect(find.text('¥10,480'), findsOneWidget);
    expect(find.text('比上期少 ¥890'), findsOneWidget);
  });

  testWidgets('记能耗按钮打开记一笔弹层并展示设计稿内容', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('记能耗'));
    await tester.pumpAndSettle();

    expect(find.text('记一笔能耗 / 账单'), findsOneWidget);
    expect(find.text('支持 OCR 识别小票或手动录入'), findsOneWidget);
    for (final type in RecordType.values) {
      expect(
        find.descendant(
          of: find.byKey(ValueKey('record-type-${type.name}')),
          matching: find.text(type.label),
        ),
        findsOneWidget,
      );
    }
    expect(find.text('OCR 智能识别小票 / 截图'), findsOneWidget);
    expect(find.text('自动提取站点、电量、单价与金额'), findsOneWidget);
    expect(find.text('选图识别'), findsOneWidget);
    expect(find.text('已识别 · 极氪超充订单截图'), findsOneWidget);
    expect(find.text('置信度 98%'), findsOneWidget);
    expect(find.text('南山科技园超充站 · 54.2 kWh · ¥68.40'), findsOneWidget);
    expect(find.text('换一张测试'), findsOneWidget);
    for (final label in [
      '站点 / 商户名称',
      '充电量 (kWh)',
      '实付金额 (元)',
      '单价 (元/度)',
      '当前总里程 (km)',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('保存并写入账单'), findsOneWidget);
  });

  testWidgets('换一张测试会轮换 OCR 示例并回填表单', (tester) async {
    final recorder = await _pumpApp(tester);

    await tester.tap(find.text('记能耗'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('换一张测试'));
    await tester.pumpAndSettle();

    // 走的是 POST /api/ocr/receipt（假仓库计数），不是本地假数据。
    expect(recorder.ocrCalls, 1);
    expect(find.text('已识别 · 特来电充电账单'), findsOneWidget);
    expect(find.text('特来电科技园站 · 42.6 kWh · ¥51.10'), findsOneWidget);
    expect(find.widgetWithText(TextField, '42.6'), findsOneWidget);
    expect(find.widgetWithText(TextField, '51.10'), findsOneWidget);
  });

  testWidgets('保存后回传结果并提示已记账', (tester) async {
    final recorder = await _pumpApp(tester);

    await tester.tap(find.text('记能耗'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('保存并写入账单'));
    await tester.pumpAndSettle();

    expect(find.text('记一笔能耗 / 账单'), findsNothing);
    expect(find.text('已记一笔充电补能 · 54.2 kWh · ¥68.40'), findsOneWidget);
    final draft = recorder.created.single;
    expect(draft.type, RecordType.charge);
    expect(draft.station, '南山科技园超充站');
    expect(draft.kwh, 54.2);
    expect(draft.costCents, 6840);
    expect(draft.unitPriceCentsPerKwh, 126);
    expect(draft.odometerKm, 18480);
  });

  testWidgets('切换记录类型后按所选类型回传', (tester) async {
    final recorder = await _pumpApp(tester);

    await tester.tap(find.text('记能耗'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('record-type-parking')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('保存并写入账单'));
    await tester.pumpAndSettle();

    expect(find.text('已记一笔停车费 · ¥68.40'), findsOneWidget);
    final draft = recorder.created.single;
    expect(draft.type, RecordType.parking);
    // 服务端要求非充电类型的 kwh 为 0，单价也不应带上。
    expect(draft.kwh, 0);
    expect(draft.unitPriceCentsPerKwh, isNull);
  });

  testWidgets('选图识别会调用 OCR 接口并用返回结果回填表单', (tester) async {
    final recorder = await _pumpApp(tester);

    await tester.tap(find.text('记能耗'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('选图识别'));
    await tester.pumpAndSettle();

    expect(recorder.ocrCalls, 1);
    expect(find.text('已识别 · 极氪超充订单截图'), findsOneWidget);
    expect(find.widgetWithText(TextField, '54.2'), findsOneWidget);
  });

  testWidgets('OCR 接口失败时提示识别失败且保留原表单', (tester) async {
    final recorder = FakeRecordRepository()
      ..recognizeError = const ApiException('票据识别失败，请稍后重试');
    await _pumpApp(tester, record: recorder);

    await tester.tap(find.text('记能耗'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('换一张测试'));
    await tester.pumpAndSettle();

    expect(find.text('识别失败：票据识别失败，请稍后重试'), findsOneWidget);
    expect(find.text('已识别 · 极氪超充订单截图'), findsOneWidget);
  });

  testWidgets('保存失败时展示服务端返回的文案', (tester) async {
    final recorder = FakeRecordRepository()
      ..createError = const ApiException('请填写有效的实付金额');
    await _pumpApp(tester, record: recorder);

    await tester.tap(find.text('记能耗'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('保存并写入账单'));
    await tester.pumpAndSettle();

    expect(find.text('保存失败：请填写有效的实付金额'), findsOneWidget);
    expect(recorder.created, isEmpty);
  });

  testWidgets('记一笔分段 tab 与首页趋势 tab 同样式，切换不做阴影过渡', (tester) async {
    await _pumpApp(tester);

    final trendTab = find
        .ancestor(of: find.text('30天'), matching: find.byType(Container))
        .first;
    final trendDecoration = tester.widget<Container>(trendTab).decoration;
    final trendLabelStyle = tester.widget<Text>(find.text('30天')).style;

    await tester.tap(find.text('记能耗'));
    await tester.pumpAndSettle();

    BoxDecoration recordDecoration(Finder tabKey) {
      final container = tester.widget<Container>(
        find.descendant(of: tabKey, matching: find.byType(Container)),
      );
      return container.decoration! as BoxDecoration;
    }

    final chargeTab = find.byKey(const ValueKey('record-type-charge'));
    final selectedDecoration = recordDecoration(chargeTab);
    expect(
      selectedDecoration.borderRadius,
      (trendDecoration as BoxDecoration).borderRadius,
    );
    expect(selectedDecoration.color, trendDecoration.color);
    expect(selectedDecoration.boxShadow, trendDecoration.boxShadow);
    expect(
      tester
          .widget<Text>(
            find.descendant(of: chargeTab, matching: find.byType(Text)),
          )
          .style,
      trendLabelStyle,
    );

    await tester.tap(find.byKey(const ValueKey('record-type-parking')));
    await tester.pump();
    // 过渡中段：旧实现用 AnimatedContainer 插值阴影，这里会看到半透明残影。
    await tester.pump(const Duration(milliseconds: 60));

    expect(recordDecoration(chargeTab).boxShadow, isNull);
    expect(recordDecoration(chargeTab).color, Colors.transparent);
    expect(
      recordDecoration(find.byKey(const ValueKey('record-type-parking')))
          .boxShadow,
      isNotNull,
    );
  });

  testWidgets('金额无效时保存提示错误且不关闭弹层', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('记能耗'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, '68.40'), '');
    await tester.tap(find.text('保存并写入账单'));
    await tester.pumpAndSettle();

    expect(find.text('请填写有效的实付金额'), findsOneWidget);
    expect(find.text('记一笔能耗 / 账单'), findsOneWidget);
  });

  testWidgets('关闭按钮可以收起弹层', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('记能耗'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    expect(find.text('记一笔能耗 / 账单'), findsNothing);
  });

  testWidgets('底部导航中央按钮同样可以打开记一笔弹层', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();

    expect(find.text('记一笔能耗 / 账单'), findsOneWidget);
  });

  testWidgets('底部导航切换到账单页展示账单内容', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('账单'));
    await tester.pumpAndSettle();

    expect(find.text('2026年6月账单'), findsOneWidget);
    expect(find.text('账单页建设中'), findsNothing);
  });

  testWidgets('加载失败展示错误提示与重试按钮', (tester) async {
    await _pumpApp(tester, repository: _FailingEnergyRepository());

    expect(find.textContaining('能耗数据加载失败'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);
  });

  testWidgets('下拉刷新先同步小组件并上报，再重拉首页总览', (tester) async {
    final events = <String>[];
    final repository = _WidgetDrivenEnergyRepository(events);
    final refresher = _FakeWidgetRefresher(
      events: events,
      onRefresh: () {
        repository
          ..batteryPercent = 76
          ..rangeKm = 343;
      },
    );

    await _pumpApp(
      tester,
      repository: repository,
      extraOverrides: [
        widgetReadingRefresherProvider.overrideWithValue(refresher),
      ],
    );
    expect(find.text('82%'), findsOneWidget);

    await _pullToRefresh(tester);

    expect(repository.calls, 2);
    expect(events, [
      'overview-fetch',
      'widget-start',
      'widget-done',
      'overview-fetch',
    ]);
    expect(find.text('76%'), findsOneWidget);
    expect(find.text('343 km'), findsOneWidget);
  });

  testWidgets('小组件未更新时仍重拉首页，并提示原因', (tester) async {
    final events = <String>[];
    final repository = _WidgetDrivenEnergyRepository(events);
    final refresher = _FakeWidgetRefresher(
      events: events,
      result: const WidgetReadingRefreshResult(
        WidgetReadingRefreshStatus.stale,
        message: '小组件正在刷新，请稍后再读',
      ),
    );

    await _pumpApp(
      tester,
      repository: repository,
      extraOverrides: [
        widgetReadingRefresherProvider.overrideWithValue(refresher),
      ],
    );

    await _pullToRefresh(tester);

    expect(repository.calls, 2);
    expect(events, [
      'overview-fetch',
      'widget-start',
      'widget-done',
      'overview-fetch',
    ]);
    expect(find.text('小组件正在刷新，请稍后再读'), findsOneWidget);
  });
}
