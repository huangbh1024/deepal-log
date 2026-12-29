import 'dart:convert';

import 'package:deepal_log/features/widget_reading/domain/widget_pack.dart';
import 'package:flutter_test/flutter_test.dart';

/// 与 `GET /api/widget-packs/deepal` 同构的最小样本。
Map<String, dynamic> _packJson({int schema = 1, int version = 1}) => {
  'schema': schema,
  'id': 'deepal',
  'name': '深蓝汽车',
  'version': version,
  'packageName': 'deepal.com.cn.app',
  'providers': [
    {
      'role': 'vehicle',
      'provider': 'deepal.com.cn.carwidget.CarAppWidgetMedium',
      'fields': {
        'rangeKm': 'tvWidgetPowerMileage',
        'batteryPercent': 'tvWidgetPowerPercent',
        'statusText': 'tvMainInfo',
        'updatedAt': 'tvWidgetTime',
      },
      'guards': {
        'blockIfVisible': ['flNotLoginView'],
        'loadingIfVisible': ['pbWidgetProgress'],
      },
      'refresh': ['imgDefaultRefresh', 'tvWidgetTime'],
    },
    {
      'role': 'dailyReport',
      'provider': 'deepal.com.cn.carwidget.CarReportDataWidget',
      'fields': {
        'yesterdayKm': 'car_report_day_total_kilo',
        'yesterdayKwhPer100Km': 'car_report_day_ava_power',
        'yesterdayFuelLPer100Km': 'car_report_day_ava_oil',
      },
      'guards': {
        'blockIfVisible': ['carReport_flNotLoginView', 'carReport_noAuthView'],
        'loadingIfVisible': ['car_report_refresh_progress'],
      },
      'refresh': ['car_report_refresh_img'],
    },
  ],
};

void main() {
  test('parseWidgetPack 解析 deepal 适配包', () {
    final pack = parseWidgetPack(jsonDecode(jsonEncode(_packJson())));

    expect(pack.id, 'deepal');
    expect(pack.name, '深蓝汽车');
    expect(pack.version, 1);
    expect(pack.packageName, 'deepal.com.cn.app');
    expect(pack.providers, hasLength(2));

    final vehicle = pack.providerForRole('vehicle')!;
    expect(vehicle.provider, 'deepal.com.cn.carwidget.CarAppWidgetMedium');
    expect(vehicle.fields['batteryPercent'], 'tvWidgetPowerPercent');
    expect(vehicle.fields['rangeKm'], 'tvWidgetPowerMileage');
    expect(vehicle.guards.blockIfVisible, ['flNotLoginView']);
    expect(vehicle.guards.loadingIfVisible, ['pbWidgetProgress']);
    expect(vehicle.refresh, ['imgDefaultRefresh', 'tvWidgetTime']);

    final report = pack.providerForRole('dailyReport')!;
    expect(report.fields['yesterdayKm'], 'car_report_day_total_kilo');
    expect(report.guards.blockIfVisible, contains('carReport_noAuthView'));

    expect(pack.providerForRole('nope'), isNull);
  });

  test('toJson 往返后字段不丢', () {
    final pack = parseWidgetPack(_packJson());
    final again = parseWidgetPack(
      jsonDecode(jsonEncode(pack.toJson())) as Map<String, dynamic>,
    );

    expect(again.packageName, pack.packageName);
    expect(again.providers.first.fields, pack.providers.first.fields);
    expect(again.providers.first.refresh, pack.providers.first.refresh);
    expect(again.providers.last.guards.loadingIfVisible, [
      'car_report_refresh_progress',
    ]);
  });

  test('schema 高于客户端支持时抛 FormatException', () {
    expect(
      () => parseWidgetPack(_packJson(schema: 2)),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('请先升级 App'),
        ),
      ),
    );
  });

  test('缺字段时抛 FormatException', () {
    final json = _packJson()..remove('packageName');
    expect(() => parseWidgetPack(json), throwsFormatException);
  });

  test('guards / refresh 缺省时按空数组处理', () {
    final json = _packJson();
    (json['providers'] as List).first['guards'] = <String, dynamic>{};
    (json['providers'] as List).first.remove('refresh');

    final provider = parseWidgetPack(json).providers.first;
    expect(provider.guards.blockIfVisible, isEmpty);
    expect(provider.guards.loadingIfVisible, isEmpty);
    expect(provider.refresh, isEmpty);
  });

  test('parseWidgetPackSummary 解析列表项', () {
    final summary = parseWidgetPackSummary({
      'id': 'deepal',
      'name': '深蓝汽车',
      'version': 1,
      'packageName': 'deepal.com.cn.app',
    });
    expect(summary.id, 'deepal');
    expect(summary.version, 1);
  });
}
