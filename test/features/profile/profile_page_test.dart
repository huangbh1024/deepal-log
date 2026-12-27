import 'package:deepal_log/app/app.dart';
import 'package:deepal_log/core/network/api_exception.dart';
import 'package:deepal_log/features/profile/data/mock_profile_repository.dart';
import 'package:deepal_log/features/profile/data/profile_repository.dart';
import 'package:deepal_log/features/profile/domain/profile_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/app_overrides.dart';

class _FailingProfileRepository implements ProfileRepository {
  @override
  Future<ProfileOverview> fetchOverview() async {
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

Future<FakeProfilePreferencesRepository> _pumpProfilePage(
  WidgetTester tester, {
  ProfileRepository? repository,
  FakeProfilePreferencesRepository? preferences,
}) async {
  _usePhoneViewport(tester);
  final preferencesRepository =
      preferences ?? FakeProfilePreferencesRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: appOverrides(
        profile: repository ?? MockProfileRepository(delay: Duration.zero),
        preferences: preferencesRepository,
      ),
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('我的'));
  await tester.pumpAndSettle();
  return preferencesRepository;
}

/// 读取开关当前的语义状态（与无障碍读屏一致）。
bool _switchValue(WidgetTester tester, String key) {
  final semantics = tester.widget<Semantics>(
    find
        .descendant(
          of: find.byKey(ValueKey('profile-switch-$key')),
          matching: find.byType(Semantics),
        )
        .first,
  );
  return semantics.properties.toggled!;
}

void main() {
  testWidgets('我的页展示设计稿的全部区块与关键数据', (tester) async {
    await _pumpProfilePage(tester);

    expect(find.text('智行能耗'), findsOneWidget);
    expect(find.text('纯电 · 在线'), findsOneWidget);
    expect(find.text('记能耗'), findsOneWidget);

    expect(find.text('陈先生'), findsOneWidget);
    expect(find.text('连续记录 128 天'), findsOneWidget);
    expect(find.text('智界 S7 Pro · 纯电 · 粤B·D89216'), findsOneWidget);
    expect(find.text('累计里程'), findsOneWidget);
    expect(find.text('25,190 km'), findsOneWidget);
    expect(find.text('累计省钱'), findsOneWidget);
    expect(find.text('¥4,820'), findsOneWidget);
    expect(find.text('减碳排放'), findsOneWidget);
    expect(find.text('3,140 kg'), findsOneWidget);

    expect(find.text('月度电费预算与电价'), findsOneWidget);
    expect(find.text('本月已使用 ¥896.00 / 预算 ¥1,200.00'), findsOneWidget);
    expect(find.text('74.7%'), findsOneWidget);
    expect(find.text('家充谷电'), findsOneWidget);
    expect(find.text('¥0.32 / 度'), findsOneWidget);
    expect(find.text('23:00 – 07:00'), findsOneWidget);
    expect(find.text('平峰电价'), findsOneWidget);
    expect(find.text('¥0.68 / 度'), findsOneWidget);
    expect(find.text('07:00 – 23:00'), findsOneWidget);
    expect(find.text('家充谷电时段自动识别'), findsOneWidget);
    expect(find.text('超充高电价异常提醒'), findsOneWidget);

    expect(find.text('车辆标定与数据管理'), findsOneWidget);
    expect(find.text('电池容量与 WLTP 标定'), findsOneWidget);
    expect(find.text('82 kWh · 官标 14.5 kWh/100km'), findsOneWidget);
    expect(find.text('OCR 票据自动归类'), findsOneWidget);
    expect(find.text('充电截图、停车电子发票自动识别'), findsOneWidget);
    expect(find.text('能耗与账单明细备份'), findsOneWidget);
    expect(find.text('支持云端同步与年度报表归档'), findsOneWidget);
    expect(find.text('已开启'), findsOneWidget);

    expect(find.text('智行能耗 · 纯电专版'), findsOneWidget);
    expect(find.text('版本 v2.4.0 · 数据已加密同步'), findsOneWidget);
    expect(find.text('最新版'), findsOneWidget);
  });

  testWidgets('两个提醒开关默认开启，点击后可以切换', (tester) async {
    final preferences = await _pumpProfilePage(tester);

    expect(_switchValue(tester, 'valley'), isTrue);
    expect(_switchValue(tester, 'alert'), isTrue);

    await tester.tap(find.byKey(const ValueKey('profile-switch-valley')));
    await tester.pumpAndSettle();

    expect(_switchValue(tester, 'valley'), isFalse);
    expect(_switchValue(tester, 'alert'), isTrue);
    // 只把改过的那一个开关发给 PATCH /api/profile/preferences。
    final patch = preferences.patches.single;
    expect(patch.autoValleyRecognition, isFalse);
    expect(patch.highPriceAlert, isNull);
    expect(patch.ocrAutoClassify, isNull);

    await tester.tap(find.byKey(const ValueKey('profile-switch-alert')));
    await tester.pumpAndSettle();

    expect(_switchValue(tester, 'valley'), isFalse);
    expect(_switchValue(tester, 'alert'), isFalse);

    await tester.tap(find.byKey(const ValueKey('profile-switch-valley')));
    await tester.pumpAndSettle();

    expect(_switchValue(tester, 'valley'), isTrue);
  });

  testWidgets('点击 OCR 票据自动归类会在已开启与已关闭之间切换', (tester) async {
    final preferences = await _pumpProfilePage(tester);

    expect(find.text('已开启'), findsOneWidget);

    await tester.tap(find.text('OCR 票据自动归类'));
    await tester.pumpAndSettle();

    expect(find.text('已关闭'), findsOneWidget);
    expect(find.text('已开启'), findsNothing);
    expect(preferences.patches.last.ocrAutoClassify, isFalse);

    await tester.tap(find.text('OCR 票据自动归类'));
    await tester.pumpAndSettle();

    expect(find.text('已开启'), findsOneWidget);
    expect(preferences.patches.last.ocrAutoClassify, isTrue);
  });

  testWidgets('开关保存失败时回滚并提示服务端文案', (tester) async {
    final preferences = await _pumpProfilePage(
      tester,
      preferences: FakeProfilePreferencesRepository()
        ..error = const ApiException('服务内部错误，请稍后重试'),
    );

    await tester.tap(find.byKey(const ValueKey('profile-switch-valley')));
    await tester.pumpAndSettle();

    expect(_switchValue(tester, 'valley'), isTrue);
    expect(find.text('设置保存失败：服务内部错误，请稍后重试'), findsOneWidget);
    expect(preferences.patches, isEmpty);
  });

  testWidgets('编辑档案与其它设置项给出开发中提示', (tester) async {
    await _pumpProfilePage(tester);

    await tester.tap(find.byIcon(Icons.edit_rounded));
    await tester.pumpAndSettle();
    expect(find.text('车辆档案编辑功能开发中'), findsOneWidget);

    await tester.tap(find.text('电池容量与 WLTP 标定'));
    await tester.pumpAndSettle();
    expect(find.text('电池容量与 WLTP 标定功能开发中'), findsOneWidget);

    await tester.tap(find.text('能耗与账单明细备份'));
    await tester.pumpAndSettle();
    expect(find.text('能耗与账单明细备份功能开发中'), findsOneWidget);
  });

  testWidgets('顶栏记能耗按钮打开记一笔弹层', (tester) async {
    await _pumpProfilePage(tester);

    await tester.tap(find.text('记能耗'));
    await tester.pumpAndSettle();

    expect(find.text('记一笔能耗 / 账单'), findsOneWidget);
  });

  testWidgets('加载失败展示错误提示与重试按钮', (tester) async {
    await _pumpProfilePage(tester, repository: _FailingProfileRepository());

    expect(find.textContaining('个人中心加载失败'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);
  });
}
