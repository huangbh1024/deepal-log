import 'package:deepal_log/app/app.dart';
import 'package:deepal_log/features/bills/data/bill_repository.dart';
import 'package:deepal_log/features/bills/data/mock_bill_repository.dart';
import 'package:deepal_log/features/bills/domain/bill_models.dart';
import 'package:deepal_log/features/bills/domain/providers.dart';
import 'package:deepal_log/features/energy/data/mock_energy_repository.dart';
import 'package:deepal_log/features/energy/domain/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FailingBillRepository implements BillRepository {
  @override
  Future<BillsOverview> fetchOverview() async {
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

Future<void> _pumpBillsPage(
  WidgetTester tester, {
  BillRepository? repository,
}) async {
  _usePhoneViewport(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        billRepositoryProvider.overrideWithValue(
          repository ?? MockBillRepository(delay: Duration.zero),
        ),
        energyRepositoryProvider.overrideWithValue(
          MockEnergyRepository(delay: Duration.zero),
        ),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('账单'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('账单页展示设计稿的汇总卡、筛选与分组明细', (tester) async {
    await _pumpBillsPage(tester);

    expect(find.text('智行能耗'), findsOneWidget);
    expect(find.text('纯电 · 在线'), findsOneWidget);
    expect(find.text('扫小票'), findsOneWidget);
    expect(find.text('2026年6月账单'), findsOneWidget);
    expect(find.text('共 14 笔'), findsOneWidget);
    expect(find.text('¥896.00'), findsOneWidget);
    expect(find.text('本月总支出'), findsOneWidget);
    expect(find.text('日均 ¥29.87'), findsOneWidget);
    expect(find.text('充电补能'), findsOneWidget);
    expect(find.text('¥256'), findsOneWidget);
    expect(find.text('维保检测'), findsOneWidget);
    expect(find.text('¥280'), findsOneWidget);
    expect(find.text('停车/高速'), findsOneWidget);
    expect(find.text('¥360'), findsOneWidget);

    for (final label in ['全部 (7)', '充电 (3)', '停车 (1)', '保养 (1)', '高速/洗车 (2)']) {
      expect(find.text(label), findsOneWidget);
    }

    expect(find.text('今天 · 6月27日'), findsOneWidget);
    expect(find.text('支出 ¥80.56'), findsOneWidget);
    expect(find.text('昨天 · 6月26日'), findsOneWidget);
    expect(find.text('支出 ¥75.10'), findsOneWidget);
    expect(find.text('本月更早记录'), findsOneWidget);
    expect(find.text('支出 ¥388.00'), findsOneWidget);

    expect(find.text('超充 · 南山科技园超充站'), findsOneWidget);
    expect(find.text('OCR'), findsOneWidget);
    expect(find.text('17:30 · 54.2 kWh · 极氪超充'), findsOneWidget);
    expect(find.text('-¥68.40'), findsOneWidget);
    expect(find.text('¥1.26/度'), findsOneWidget);
    expect(find.text('家充谷电 · 地下车库慢充'), findsOneWidget);
    expect(find.text('02:15 · 38.0 kWh · 谷电预约'), findsOneWidget);
    expect(find.text('-¥12.16'), findsOneWidget);
    expect(find.text('¥0.32/度'), findsOneWidget);
    expect(find.text('充电 · 特来电科技园站'), findsOneWidget);
    expect(find.text('08:42 · 42.6 kWh · 快充桩'), findsOneWidget);
    expect(find.text('-¥51.10'), findsOneWidget);
    expect(find.text('¥1.20/度'), findsOneWidget);
    expect(find.text('停车费 · 万象城 B2'), findsOneWidget);
    expect(find.text('21:15 · 3 小时 · 微信免密'), findsOneWidget);
    expect(find.text('-¥24.00'), findsOneWidget);
    expect(find.text('临停'), findsOneWidget);
    expect(find.text('保养 · 极氪家常规检测'), findsOneWidget);
    expect(find.text('6月12日 · 空调滤芯 + 制动液'), findsOneWidget);
    expect(find.text('-¥280.00'), findsOneWidget);
    expect(find.text('维保'), findsOneWidget);
    expect(find.text('过路费 · 广深沿江高速'), findsOneWidget);
    expect(find.text('6月10日 · 宝安 → 南沙 · ETC'), findsOneWidget);
    expect(find.text('-¥38.00'), findsOneWidget);
    expect(find.text('ETC'), findsOneWidget);
    expect(find.text('洗车 · 精洗打蜡'), findsOneWidget);
    expect(find.text('6月08日 · 车友会合作门店'), findsOneWidget);
    expect(find.text('-¥70.00'), findsOneWidget);
    expect(find.text('洗美'), findsOneWidget);
  });

  testWidgets('点选分类会过滤明细并更新分组小计', (tester) async {
    await _pumpBillsPage(tester);

    await tester.ensureVisible(find.text('保养 (1)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('保养 (1)'));
    await tester.pumpAndSettle();

    expect(find.text('保养 · 极氪家常规检测'), findsOneWidget);
    expect(find.text('本月更早记录'), findsOneWidget);
    expect(find.text('支出 ¥280.00'), findsOneWidget);
    expect(find.text('超充 · 南山科技园超充站'), findsNothing);
    expect(find.text('停车费 · 万象城 B2'), findsNothing);
    expect(find.text('今天 · 6月27日'), findsNothing);
    expect(find.text('昨天 · 6月26日'), findsNothing);

    await tester.ensureVisible(find.text('全部 (7)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('全部 (7)'));
    await tester.pumpAndSettle();

    expect(find.text('超充 · 南山科技园超充站'), findsOneWidget);
    expect(find.text('支出 ¥80.56'), findsOneWidget);
  });

  testWidgets('月份切换按钮给出提示且不改变当前月份', (tester) async {
    await _pumpBillsPage(tester);

    await tester.tap(find.byKey(const ValueKey('bill-prev-month')));
    await tester.pumpAndSettle();

    expect(find.text('暂无上月账单'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('bill-next-month')));
    await tester.pumpAndSettle();

    expect(find.text('已是最新月份'), findsOneWidget);
    expect(find.text('2026年6月账单'), findsOneWidget);
  });

  testWidgets('扫小票按钮打开记一笔弹层', (tester) async {
    await _pumpBillsPage(tester);

    await tester.tap(find.text('扫小票'));
    await tester.pumpAndSettle();

    expect(find.text('记一笔能耗 / 账单'), findsOneWidget);
  });

  testWidgets('加载失败展示错误提示与重试按钮', (tester) async {
    await _pumpBillsPage(tester, repository: _FailingBillRepository());

    expect(find.textContaining('账单数据加载失败'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);
  });
}
