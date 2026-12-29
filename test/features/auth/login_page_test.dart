import 'package:deepal_log/app/app.dart';
import 'package:deepal_log/features/auth/data/mock_auth_repository.dart';
import 'package:deepal_log/features/auth/domain/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/app_overrides.dart';

const _phoneField = ValueKey('login-phone-field');
const _otpField = ValueKey('login-otp-field');
const _passwordField = ValueKey('login-password-field');
const _agreementBox = ValueKey('login-agreement-checkbox');
const _submitButton = ValueKey('login-submit-button');
const _sendOtpButton = ValueKey('login-send-otp-button');

/// 固定为设计稿的 390 宽手机视口，避免宽松宽度掩盖布局溢出。
void _usePhoneViewport(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 1600);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpLoginPage(WidgetTester tester) async {
  _usePhoneViewport(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...appOverrides(signedIn: false),
        authRepositoryProvider.overrideWithValue(
          MockAuthRepository(delay: Duration.zero),
        ),
      ],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
}

/// 填入合法的验证码登录表单并勾选协议（不点提交）。
Future<void> _fillOtpForm(WidgetTester tester) async {
  await tester.enterText(find.byKey(_phoneField), '13800138000');
  await tester.enterText(find.byKey(_otpField), '482910');
  await tester.pump();
  await tester.tap(find.byKey(_agreementBox));
  await tester.pump();
}

void main() {
  testWidgets('登录页展示设计稿的品牌区、登录卡片与底部说明', (tester) async {
    await _pumpLoginPage(tester);

    expect(find.text('智行能耗'), findsOneWidget);
    expect(find.text('纯电专版'), findsOneWidget);
    expect(find.text('精准记录每一度电与每一公里续航'), findsOneWidget);

    expect(find.text('验证码登录'), findsOneWidget);
    expect(find.text('密码登录'), findsOneWidget);
    expect(find.text('手机号'), findsOneWidget);
    expect(find.text('+86'), findsOneWidget);
    expect(find.text('短信验证码'), findsOneWidget);
    expect(find.text('获取验证码'), findsOneWidget);
    expect(find.text('我已阅读并同意《智行能耗用户协议》与《隐私保护政策》'), findsOneWidget);
    expect(find.text('登录智行能耗'), findsOneWidget);

    expect(find.text('其他登录方式'), findsOneWidget);
    expect(find.text('微信一键登录'), findsOneWidget);
    expect(find.text('车企账号授权'), findsOneWidget);
    expect(find.text('未注册手机号验证后将自动创建纯电车辆档案'), findsOneWidget);

    expect(find.byKey(_phoneField), findsOneWidget);
    expect(find.byKey(_otpField), findsOneWidget);
    expect(find.byKey(_passwordField), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('手机号输入按 3-4-4 分组，默认是验证码登录', (tester) async {
    await _pumpLoginPage(tester);

    await tester.enterText(find.byKey(_phoneField), '13800138000');
    await tester.pump();

    final phone = tester.widget<TextField>(find.byKey(_phoneField));
    expect(phone.controller?.text, '138 0013 8000');
  });

  testWidgets('切换到密码登录：显示忘记密码入口，密码可显隐切换', (tester) async {
    await _pumpLoginPage(tester);

    await tester.tap(find.text('密码登录'));
    await tester.pumpAndSettle();

    expect(find.text('登录密码'), findsOneWidget);
    expect(find.text('忘记密码？'), findsOneWidget);
    expect(find.byKey(_otpField), findsNothing);
    expect(find.byKey(_passwordField), findsOneWidget);

    expect(
      tester.widget<TextField>(find.byKey(_passwordField)).obscureText,
      isTrue,
    );
    await tester.tap(
      find.byKey(const ValueKey('login-password-visibility-button')),
    );
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byKey(_passwordField)).obscureText,
      isFalse,
    );

    await tester.tap(find.text('验证码登录'));
    await tester.pumpAndSettle();
    expect(find.byKey(_otpField), findsOneWidget);
    expect(find.byKey(_passwordField), findsNothing);
  });

  testWidgets('未勾选协议时提交给出提示且停留在登录页', (tester) async {
    await _pumpLoginPage(tester);

    await tester.enterText(find.byKey(_phoneField), '13800138000');
    await tester.enterText(find.byKey(_otpField), '482910');
    await tester.pump();
    await tester.tap(find.byKey(_submitButton));
    await tester.pump();

    expect(find.text('请先阅读并同意《智行能耗用户协议》与《隐私保护政策》'), findsOneWidget);
    expect(find.byKey(_phoneField), findsOneWidget);
  });

  testWidgets('手机号位数不足时提示文案', (tester) async {
    await _pumpLoginPage(tester);

    await tester.enterText(find.byKey(_phoneField), '1380013');
    await tester.tap(find.byKey(_submitButton));
    await tester.pump();

    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text('请输入 11 位手机号'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(_phoneField), findsOneWidget);
  });

  testWidgets('验证码登录成功后进入总览首页', (tester) async {
    await _pumpLoginPage(tester);
    await _fillOtpForm(tester);

    await tester.tap(find.byKey(_submitButton));
    await tester.pumpAndSettle();

    expect(find.byKey(_phoneField), findsNothing);
    expect(find.text('车辆信息'), findsOneWidget);
    expect(find.text('纯电 · 在线'), findsOneWidget);
  });

  testWidgets('获取验证码后 60s 倒计时，倒计时结束可重新获取', (tester) async {
    await _pumpLoginPage(tester);

    await tester.enterText(find.byKey(_phoneField), '13800138000');
    await tester.pump();
    await tester.tap(find.byKey(_sendOtpButton));
    await tester.pump();

    expect(find.text('60s 后重发'), findsOneWidget);
    expect(find.text('验证码已发送至 138****8000'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('59s 后重发'), findsOneWidget);

    await tester.pump(const Duration(seconds: 59));
    expect(find.text('获取验证码'), findsOneWidget);
  });

  testWidgets('快捷登录（微信一键登录）直接进入总览首页', (tester) async {
    await _pumpLoginPage(tester);

    await tester.tap(find.byKey(const ValueKey('login-wechat-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(_phoneField), findsNothing);
    expect(find.text('车辆信息'), findsOneWidget);
  });
}
