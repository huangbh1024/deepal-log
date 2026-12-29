import 'package:deepal_log/features/widget_reading/domain/widget_pack.dart';
import 'package:deepal_log/features/widget_reading/domain/widget_reading_decoder.dart';
import 'package:deepal_log/features/widget_reading/domain/widget_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

const _vehicleProvider = 'deepal.com.cn.carwidget.CarAppWidgetMedium';
const _reportProvider = 'deepal.com.cn.carwidget.CarReportDataWidget';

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
    WidgetPackProvider(
      role: 'dailyReport',
      provider: _reportProvider,
      fields: {
        'yesterdayKm': 'car_report_day_total_kilo',
        'yesterdayKwhPer100Km': 'car_report_day_ava_power',
        'yesterdayFuelLPer100Km': 'car_report_day_ava_oil',
      },
      guards: WidgetPackGuards(
        blockIfVisible: ['carReport_flNotLoginView', 'carReport_noAuthView'],
        loadingIfVisible: ['car_report_refresh_progress'],
      ),
      refresh: ['car_report_refresh_img'],
    ),
  ],
);

WidgetNode _text(String id, String value, {bool visible = true}) =>
    WidgetNode(id: id, type: 'TextView', visible: visible, text: value);

WidgetSnapshot _vehicleSnapshot({
  String battery = '76',
  String range = '343',
  String time = '22:16',
  String status = '站岗中',
  bool loginBlocked = false,
  bool loading = false,
}) => WidgetSnapshot(
  widgetId: 13,
  provider: _vehicleProvider,
  packageName: 'deepal.com.cn.app',
  nodes: [
    WidgetNode(
      id: 'flNotLoginView',
      type: 'FrameLayout',
      visible: loginBlocked,
    ),
    WidgetNode(
      id: 'rlLoginView',
      type: 'RelativeLayout',
      visible: !loginBlocked,
    ),
    _text('tvWidgetPowerMileage', range),
    _text('tvWidgetPowerPercent', battery),
    _text('tvWidgetTime', time),
    _text('tvMainInfo', status),
    WidgetNode(
      id: 'pbWidgetProgress',
      type: 'ProgressBar',
      visible: loading,
      progress: 0,
      max: 100,
    ),
  ],
);

WidgetSnapshot _reportSnapshot({
  String km = '5.6',
  String kwh = '14.8',
  String fuel = '--',
  bool oilHidden = true,
  bool loading = false,
}) => WidgetSnapshot(
  widgetId: 16,
  provider: _reportProvider,
  packageName: 'deepal.com.cn.app',
  nodes: [
    WidgetNode(
      id: 'carReport_flNotLoginView',
      type: 'FrameLayout',
      visible: false,
    ),
    WidgetNode(
      id: 'carReport_noAuthView',
      type: 'LinearLayout',
      visible: false,
    ),
    _text('car_report_day_total_kilo', km),
    _text('car_report_day_ava_power', kwh),
    // 实测里油的 TextView 自身 VISIBLE，但父布局 GONE —— 原生算好的 visible 是 false。
    _text('car_report_day_ava_oil', fuel, visible: !oilHidden),
    WidgetNode(
      id: 'car_report_refresh_progress',
      type: 'ProgressBar',
      visible: loading,
    ),
  ],
);

void main() {
  final now = DateTime(2026, 12, 29, 22, 20);

  test('实测值：76% / 343km / 站岗中 / 22:16 + 昨日三项', () {
    final outcome = decodeWidgetReading(
      pack: _pack(),
      snapshots: [_vehicleSnapshot(), _reportSnapshot()],
      now: now,
    );

    expect(outcome.status, WidgetReadStatus.ok);
    final reading = outcome.reading!;
    expect(reading.batteryPercent, 76);
    expect(reading.rangeKm, 343);
    expect(reading.statusText, '站岗中');
    expect(reading.capturedAt, DateTime(2026, 12, 29, 22, 16));
    expect(reading.yesterdayKm, 5.6);
    expect(reading.yesterdayKwhPer100Km, 14.8);
    expect(reading.yesterdayFuelLPer100Km, isNull);
  });

  test('小组件时间是「昨天」的钟点时补成昨天', () {
    final outcome = decodeWidgetReading(
      pack: _pack(),
      snapshots: [_vehicleSnapshot(time: '22:16')],
      now: DateTime(2026, 12, 29, 8, 0),
    );
    expect(outcome.reading!.capturedAt, DateTime(2026, 12, 28, 22, 16));
  });

  test('未登录守卫：返回 blocked', () {
    final outcome = decodeWidgetReading(
      pack: _pack(),
      snapshots: [_vehicleSnapshot(loginBlocked: true)],
      now: now,
    );
    expect(outcome.status, WidgetReadStatus.blocked);
    expect(outcome.message, contains('未登录'));
    expect(outcome.reading, isNull);
  });

  test('刷新中守卫：返回 loading', () {
    final outcome = decodeWidgetReading(
      pack: _pack(),
      snapshots: [_vehicleSnapshot(loading: true)],
      now: now,
    );
    expect(outcome.status, WidgetReadStatus.loading);
  });

  test('没绑定小组件时返回 incomplete', () {
    final outcome = decodeWidgetReading(
      pack: _pack(),
      snapshots: const [],
      now: now,
    );
    expect(outcome.status, WidgetReadStatus.incomplete);
    expect(outcome.message, contains('CarAppWidgetMedium'));
  });

  test('占位符 -- 当作没读到', () {
    final outcome = decodeWidgetReading(
      pack: _pack(),
      snapshots: [_vehicleSnapshot(battery: '--')],
      now: now,
    );
    expect(outcome.status, WidgetReadStatus.incomplete);
    expect(outcome.message, contains('没有读到电量'));
  });

  test('电量越界算不合法', () {
    final outcome = decodeWidgetReading(
      pack: _pack(),
      snapshots: [_vehicleSnapshot(battery: '101')],
      now: now,
    );
    expect(outcome.status, WidgetReadStatus.incomplete);
    expect(outcome.message, contains('不合法'));
  });

  test('昨日报告未登录 / 无权限时昨日三项为 null，不影响主读数', () {
    final report = _reportSnapshot();
    final blocked = WidgetSnapshot(
      widgetId: report.widgetId,
      provider: report.provider,
      packageName: report.packageName,
      nodes: [
        WidgetNode(
          id: 'carReport_noAuthView',
          type: 'LinearLayout',
          visible: true,
        ),
        ...report.nodes.skip(1),
      ],
    );
    final outcome = decodeWidgetReading(
      pack: _pack(),
      snapshots: [_vehicleSnapshot(), blocked],
      now: now,
    );
    expect(outcome.status, WidgetReadStatus.ok);
    expect(outcome.reading!.yesterdayKm, isNull);
    expect(outcome.reading!.yesterdayKwhPer100Km, isNull);
  });

  test('没有昨日报告小组件也能读主读数', () {
    final outcome = decodeWidgetReading(
      pack: _pack(),
      snapshots: [_vehicleSnapshot()],
      now: now,
    );
    expect(outcome.status, WidgetReadStatus.ok);
    expect(outcome.reading!.yesterdayKm, isNull);
  });

  test('parseWidgetNumber 容忍单位后缀与占位符', () {
    expect(parseWidgetNumber('76'), 76);
    expect(parseWidgetNumber('76%'), 76);
    expect(parseWidgetNumber('343 km'), 343);
    expect(parseWidgetNumber('14.8'), 14.8);
    expect(parseWidgetNumber('--'), isNull);
    expect(parseWidgetNumber(''), isNull);
    expect(parseWidgetNumber(null), isNull);
  });

  test('parseWidgetTime 解析 HH:mm 与 HH:mm:ss', () {
    expect(parseWidgetTime('22:16', now), DateTime(2026, 12, 29, 22, 16));
    expect(parseWidgetTime('07:05:30', now), DateTime(2026, 12, 29, 7, 5, 30));
    expect(parseWidgetTime('--', now), isNull);
    expect(parseWidgetTime('25:00', now), isNull);
  });

  test('firstRefreshViewId 取第一个可见的刷新控件', () {
    final provider = _pack().providers.first;
    final snapshot = WidgetSnapshot(
      widgetId: 13,
      provider: _vehicleProvider,
      packageName: 'deepal.com.cn.app',
      nodes: [
        WidgetNode(id: 'imgDefaultRefresh', type: 'ImageView', visible: false),
        WidgetNode(id: 'tvWidgetTime', type: 'TextView', visible: true),
      ],
    );
    expect(firstRefreshViewId(provider, snapshot), 'tvWidgetTime');
  });
}
