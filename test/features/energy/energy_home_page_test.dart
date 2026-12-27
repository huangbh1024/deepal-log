import 'package:deepal_log/app/app.dart';
import 'package:deepal_log/features/energy/data/energy_repository.dart';
import 'package:deepal_log/features/energy/data/mock_energy_repository.dart';
import 'package:deepal_log/features/energy/domain/energy_models.dart';
import 'package:deepal_log/features/energy/domain/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FailingEnergyRepository implements EnergyRepository {
  @override
  Future<EnergyOverview> fetchOverview() async {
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

Future<void> _pumpApp(
  WidgetTester tester, {
  EnergyRepository? repository,
}) async {
  _usePhoneViewport(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        energyRepositoryProvider.overrideWithValue(
          repository ?? MockEnergyRepository(delay: Duration.zero),
        ),
      ],
      child: const App(),
    ),
  );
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

  testWidgets('记能耗按钮打开底部弹层，保存后回传结果', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('记能耗'));
    await tester.pumpAndSettle();

    expect(find.text('记录本次补能'), findsOneWidget);
    expect(find.text('充电量 (kWh)'), findsOneWidget);
    expect(find.text('费用 (元)'), findsOneWidget);
    expect(find.text('保存本次能耗记录'), findsOneWidget);

    await tester.tap(find.text('保存本次能耗记录'));
    await tester.pumpAndSettle();

    expect(find.text('记录本次补能'), findsNothing);
    expect(find.text('已记录 32.4 kWh · ¥38.90'), findsOneWidget);
  });

  testWidgets('底部导航中央按钮同样可以打开记录弹层', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pumpAndSettle();

    expect(find.text('记录本次补能'), findsOneWidget);
  });

  testWidgets('底部导航切换到未实现的 Tab 显示占位页', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('账单'));
    await tester.pumpAndSettle();

    expect(find.text('账单页建设中'), findsOneWidget);
    expect(find.text('智行能耗'), findsNothing);
  });

  testWidgets('加载失败展示错误提示与重试按钮', (tester) async {
    await _pumpApp(tester, repository: _FailingEnergyRepository());

    expect(find.textContaining('能耗数据加载失败'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);
  });
}
