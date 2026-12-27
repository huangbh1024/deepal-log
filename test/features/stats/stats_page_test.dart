import 'package:deepal_log/app/app.dart';
import 'package:deepal_log/features/bills/data/mock_bill_repository.dart';
import 'package:deepal_log/features/bills/domain/providers.dart';
import 'package:deepal_log/features/energy/data/mock_energy_repository.dart';
import 'package:deepal_log/features/energy/domain/providers.dart';
import 'package:deepal_log/features/stats/data/mock_stats_repository.dart';
import 'package:deepal_log/features/stats/data/stats_repository.dart';
import 'package:deepal_log/features/stats/domain/providers.dart';
import 'package:deepal_log/features/stats/domain/stats_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FailingStatsRepository implements StatsRepository {
  @override
  Future<StatsOverview> fetchOverview() async {
    throw StateError('离线');
  }
}

/// 固定为设计稿的 390 宽手机视口，避免宽松宽度掩盖布局溢出。
void _usePhoneViewport(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 1600);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpStatsPage(
  WidgetTester tester, {
  StatsRepository? repository,
}) async {
  _usePhoneViewport(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        statsRepositoryProvider.overrideWithValue(
          repository ?? MockStatsRepository(delay: Duration.zero),
        ),
        energyRepositoryProvider.overrideWithValue(
          MockEnergyRepository(delay: Duration.zero),
        ),
        billRepositoryProvider.overrideWithValue(
          MockBillRepository(delay: Duration.zero),
        ),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('统计'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('统计页展示设计稿的周期切换、电耗主卡、每日波动、拆解与补能结构', (tester) async {
    await _pumpStatsPage(tester);

    expect(find.text('智行能耗'), findsOneWidget);
    expect(find.text('纯电 · 在线'), findsOneWidget);
    expect(find.text('记能耗'), findsOneWidget);

    for (final label in ['本周', '本月', '近半年', '全年']) {
      expect(find.text(label), findsOneWidget);
    }

    expect(find.text('平均百公里电耗'), findsOneWidget);
    expect(find.text('优于 82% 同车型'), findsOneWidget);
    expect(find.text('13.8'), findsOneWidget);
    expect(find.text('kWh/100km'), findsOneWidget);
    expect(find.text('WLTP 续航达成率'), findsOneWidget);
    expect(find.text('91.4%'), findsOneWidget);
    expect(find.text('总用电量'), findsOneWidget);
    expect(find.text('295.3 kWh'), findsOneWidget);
    expect(find.text('统计里程'), findsOneWidget);
    expect(find.text('2,140 km'), findsOneWidget);
    expect(find.text('动能回收'), findsOneWidget);
    expect(find.text('+42.6 kWh'), findsOneWidget);

    expect(find.text('每日电耗波动'), findsOneWidget);
    expect(find.text('虚线为官标参考值 14.5 kWh/100km'), findsOneWidget);
    expect(find.text('最低 12.1'), findsOneWidget);
    for (final value in [
      '13.2',
      '12.8',
      '15.4',
      '12.1',
      '13.9',
      '15.1',
      '14.0',
    ]) {
      expect(find.text(value), findsOneWidget);
    }
    for (final label in ['一', '二', '三', '四', '五', '六', '日']) {
      expect(find.text(label), findsOneWidget);
    }

    expect(find.text('场景与系统能耗拆解'), findsOneWidget);
    expect(find.text('总计 295.3 kWh'), findsOneWidget);
    expect(find.text('城市通勤驱动'), findsOneWidget);
    expect(find.text('12.4 kWh/100km · 58%'), findsOneWidget);
    expect(find.text('高速巡航驱动'), findsOneWidget);
    expect(find.text('16.2 kWh/100km · 29%'), findsOneWidget);
    expect(find.text('空调与座舱温控'), findsOneWidget);
    expect(find.text('26.6 kWh · 9%'), findsOneWidget);
    expect(find.text('哨兵与驻车待机'), findsOneWidget);
    expect(find.text('11.8 kWh · 4%'), findsOneWidget);

    expect(find.text('补能结构与峰谷分析'), findsOneWidget);
    expect(find.text('谷电占比 50%'), findsOneWidget);
    expect(find.text('家充谷电'), findsOneWidget);
    expect(find.text('148 kWh'), findsOneWidget);
    expect(find.text('¥0.32/度'), findsOneWidget);
    expect(find.text('公共超充'), findsOneWidget);
    expect(find.text('105 kWh'), findsOneWidget);
    expect(find.text('¥1.26/度'), findsOneWidget);
    expect(find.text('目的地慢充'), findsOneWidget);
    expect(find.text('42 kWh'), findsOneWidget);
    expect(find.text('¥0.85/度'), findsOneWidget);
    expect(find.text('夜间错峰家充本月已为您节省'), findsOneWidget);
    expect(find.text('¥118.40'), findsOneWidget);
  });

  testWidgets('切换周期会更新主卡、拆解与省钱条', (tester) async {
    await _pumpStatsPage(tester);

    await tester.tap(find.text('本周'));
    await tester.pumpAndSettle();

    expect(find.text('13.5'), findsOneWidget);
    expect(find.text('92.8%'), findsOneWidget);
    expect(find.text('68.4 kWh'), findsOneWidget);
    expect(find.text('506 km'), findsOneWidget);
    expect(find.text('+10.2 kWh'), findsOneWidget);
    expect(find.text('优于 88% 同车型'), findsOneWidget);
    expect(find.text('总计 68.4 kWh'), findsOneWidget);
    expect(find.text('6.2 kWh · 9%'), findsOneWidget);
    expect(find.text('2.7 kWh · 4%'), findsOneWidget);
    expect(find.text('34.3 kWh'), findsOneWidget);
    expect(find.text('24.3 kWh'), findsOneWidget);
    expect(find.text('9.8 kWh'), findsOneWidget);
    expect(find.text('¥27.42'), findsOneWidget);
    expect(find.text('夜间错峰家充本周已为您节省'), findsOneWidget);
    expect(find.text('13.8'), findsNothing);
    expect(find.text('91.4%'), findsNothing);

    await tester.tap(find.text('全年'));
    await tester.pumpAndSettle();

    expect(find.text('14.4'), findsOneWidget);
    expect(find.text('87.6%'), findsOneWidget);
    expect(find.text('3,628 kWh'), findsOneWidget);
    expect(find.text('25,190 km'), findsOneWidget);
    expect(find.text('+512 kWh'), findsOneWidget);
    expect(find.text('优于 71% 同车型'), findsOneWidget);
    expect(find.text('总计 3,628 kWh'), findsOneWidget);
    expect(find.text('¥1,454.80'), findsOneWidget);
    expect(find.text('夜间错峰家充全年已为您节省'), findsOneWidget);
    expect(find.text('最低 14.0'), findsOneWidget);

    await tester.tap(find.text('本月'));
    await tester.pumpAndSettle();

    expect(find.text('13.8'), findsOneWidget);
    expect(find.text('¥118.40'), findsOneWidget);
  });

  testWidgets('记能耗按钮打开记一笔弹层', (tester) async {
    await _pumpStatsPage(tester);

    await tester.tap(find.text('记能耗'));
    await tester.pumpAndSettle();

    expect(find.text('记一笔能耗 / 账单'), findsOneWidget);
  });

  testWidgets('加载失败展示错误提示与重试按钮', (tester) async {
    await _pumpStatsPage(tester, repository: _FailingStatsRepository());

    expect(find.textContaining('统计数据加载失败'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);
  });
}
