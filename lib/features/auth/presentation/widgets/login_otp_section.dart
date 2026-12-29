import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_typography.dart';
import 'login_field_box.dart';

/// 短信验证码：6 位验证码输入 + 「获取验证码 / 60s 后重发」按钮。
class LoginOtpSection extends StatelessWidget {
  const LoginOtpSection({
    super.key,
    required this.controller,
    required this.countdown,
    required this.onSendOtp,
    this.enabled = true,
  });

  final TextEditingController controller;

  /// 倒计时剩余秒数；0 表示可以重新获取。
  final int countdown;
  final VoidCallback onSendOtp;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final canSend = enabled && countdown == 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '短信验证码',
          style: textTheme.labelMedium?.copyWith(
            color: palette.onSurfaceVariant,
          ),
        ),
        SizedBox(height: tokens.spaceXs),
        Row(
          children: [
            Expanded(
              child: LoginFieldBox(
                child: TextField(
                  key: const ValueKey('login-otp-field'),
                  controller: controller,
                  enabled: enabled,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  style: AppTypography.monoSmall.copyWith(
                    color: palette.onSurface,
                  ),
                  cursorColor: palette.primary,
                  decoration: InputDecoration.collapsed(
                    hintText: '6 位验证码',
                    hintStyle: AppTypography.monoSmall.copyWith(
                      color: palette.outline,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: tokens.spaceSm),
            DecoratedBox(
              decoration: BoxDecoration(
                color: palette.primarySoft,
                borderRadius: BorderRadius.circular(tokens.radiusMedium),
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(tokens.radiusMedium),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: const ValueKey('login-send-otp-button'),
                  onTap: canSend ? onSendOtp : null,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: tokens.spaceMd,
                      vertical: tokens.spaceSm,
                    ),
                    child: Text(
                      countdown > 0 ? '${countdown}s 后重发' : '获取验证码',
                      style: textTheme.labelMedium?.copyWith(
                        color: canSend
                            ? palette.primary
                            : palette.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
