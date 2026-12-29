import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page_background.dart';
import '../domain/auth_models.dart';
import '../domain/auth_presenter.dart';
import '../domain/providers.dart';
import 'widgets/auth_mode_switcher.dart';
import 'widgets/login_agreement_row.dart';
import 'widgets/login_brand_header.dart';
import 'widgets/login_otp_section.dart';
import 'widgets/login_password_section.dart';
import 'widgets/login_phone_field.dart';
import 'widgets/quick_auth_section.dart';

/// 登录页：品牌头 + 验证码 / 密码登录卡片 + 快捷登录 + 底部说明。
///
/// 登录成功后写入 [authSessionProvider]，App 根组件据此切到主壳（总览首页）。
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  /// 重发验证码倒计时秒数，与设计稿一致。
  static const _resendSeconds = 60;

  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();

  AuthMode _mode = AuthMode.otp;
  bool _agreed = false;
  bool _submitting = false;
  int _otpCountdown = 0;
  Timer? _otpTimer;

  @override
  void dispose() {
    _otpTimer?.cancel();
    _phoneController.dispose();
    _otpController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  void _switchMode(AuthMode mode) {
    if (_mode == mode || _submitting) {
      return;
    }
    setState(() => _mode = mode);
  }

  Future<void> _sendOtp() async {
    if (_otpCountdown > 0 || _submitting) {
      return;
    }
    final error = validatePhone(_phoneController.text);
    if (error != null) {
      _showMessage(error);
      return;
    }
    final phone = normalizePhone(_phoneController.text);
    try {
      await ref.read(authRepositoryProvider).requestOtp(phone);
    } catch (failure) {
      if (mounted) {
        _showMessage('验证码发送失败：$failure');
      }
      return;
    }
    if (!mounted) {
      return;
    }
    _startCountdown();
    _showMessage('验证码已发送至 ${maskPhone(phone)}');
  }

  void _startCountdown() {
    _otpTimer?.cancel();
    setState(() => _otpCountdown = _resendSeconds);
    _otpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _otpCountdown -= 1;
        if (_otpCountdown <= 0) {
          _otpCountdown = 0;
          timer.cancel();
          _otpTimer = null;
        }
      });
    });
  }

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }
    final phoneError = validatePhone(_phoneController.text);
    if (phoneError != null) {
      _showMessage(phoneError);
      return;
    }
    final credentialError = _mode == AuthMode.otp
        ? validateOtp(_otpController.text)
        : validatePassword(_passwordController.text);
    if (credentialError != null) {
      _showMessage(credentialError);
      return;
    }
    if (!_agreed) {
      _showMessage('请先阅读并同意《智行能耗用户协议》与《隐私保护政策》');
      return;
    }
    final phone = normalizePhone(_phoneController.text);
    await _runLogin(() {
      final repository = ref.read(authRepositoryProvider);
      return _mode == AuthMode.otp
          ? repository.signInWithOtp(phone: phone, code: _otpController.text)
          : repository.signInWithPassword(
              phone: phone,
              password: _passwordController.text,
            );
    });
  }

  Future<void> _quickSignIn(AuthMethod method) => _runLogin(() {
    final repository = ref.read(authRepositoryProvider);
    return method == AuthMethod.wechat
        ? repository.signInWithWeChat()
        : repository.signInWithVehicleAccount();
  });

  Future<void> _runLogin(Future<AuthSession> Function() action) async {
    if (_submitting) {
      return;
    }
    setState(() => _submitting = true);
    try {
      final session = await action();
      if (!mounted) {
        return;
      }
      // 写入会话后 App 根组件切到主壳，本页面随即销毁，不再 setState。
      ref.read(authSessionProvider.notifier).signIn(session);
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _submitting = false);
      _showMessage('登录失败：$error');
    }
  }

  void _forgotPassword() => _showMessage('忘记密码功能开发中');

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: palette.background,
      body: AppPageBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: tokens.pagePadding,
                  vertical: tokens.spaceXl,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - tokens.spaceXl * 2,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        SizedBox(height: tokens.spaceLg),
                        const LoginBrandHeader(),
                        Expanded(
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: tokens.spaceLg,
                              ),
                              child: _buildAuthCard(context),
                            ),
                          ),
                        ),
                        Text(
                          '未注册手机号验证后将自动创建纯电车辆档案',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: palette.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildAuthCard(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    return AppCard(
      color: palette.surfaceLowest.withValues(alpha: 0.9),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthModeSwitcher(
            mode: _mode,
            onChanged: _switchMode,
            enabled: !_submitting,
          ),
          SizedBox(height: tokens.spaceLg),
          LoginPhoneField(controller: _phoneController, enabled: !_submitting),
          SizedBox(height: tokens.spaceMd),
          if (_mode == AuthMode.otp)
            LoginOtpSection(
              controller: _otpController,
              countdown: _otpCountdown,
              onSendOtp: _sendOtp,
              enabled: !_submitting,
            )
          else
            LoginPasswordSection(
              controller: _passwordController,
              onForgotPassword: _forgotPassword,
              enabled: !_submitting,
            ),
          SizedBox(height: tokens.spaceMd),
          Padding(
            padding: EdgeInsets.only(top: tokens.spaceXs),
            child: LoginAgreementRow(
              agreed: _agreed,
              onChanged: (value) => setState(() => _agreed = value),
              enabled: !_submitting,
            ),
          ),
          SizedBox(height: tokens.spaceMd),
          _SubmitButton(submitting: _submitting, onPressed: _submit),
          SizedBox(height: tokens.spaceLg),
          QuickAuthSection(
            onWeChat: () => _quickSignIn(AuthMethod.wechat),
            onVehicleAccount: () => _quickSignIn(AuthMethod.vehicleAccount),
            enabled: !_submitting,
          ),
        ],
      ),
    );
  }
}

class _SubmitButton extends StatelessWidget {
  const _SubmitButton({required this.submitting, required this.onPressed});

  final bool submitting;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return FilledButton(
      key: const ValueKey('login-submit-button'),
      onPressed: submitting ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: palette.primary,
        foregroundColor: palette.onPrimary,
        disabledBackgroundColor: palette.primary.withValues(alpha: 0.6),
        disabledForegroundColor: palette.onPrimary,
        minimumSize: const Size.fromHeight(44),
        padding: EdgeInsets.symmetric(vertical: tokens.spaceMd),
        shape: const StadiumBorder(),
        textStyle: textTheme.labelLarge,
        elevation: 2,
      ),
      child: submitting
          ? SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: palette.onPrimary,
              ),
            )
          : const Text('登录智行能耗'),
    );
  }
}
