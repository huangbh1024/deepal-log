import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import 'login_field_box.dart';

/// 密码登录：登录密码输入 + 忘记密码入口 + 密码显隐切换。
class LoginPasswordSection extends StatefulWidget {
  const LoginPasswordSection({
    super.key,
    required this.controller,
    required this.onForgotPassword,
    this.enabled = true,
  });

  final TextEditingController controller;
  final VoidCallback onForgotPassword;
  final bool enabled;

  @override
  State<LoginPasswordSection> createState() => _LoginPasswordSectionState();
}

class _LoginPasswordSectionState extends State<LoginPasswordSection> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '登录密码',
              style: textTheme.labelMedium?.copyWith(
                color: palette.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            InkWell(
              key: const ValueKey('login-forgot-password-button'),
              onTap: widget.onForgotPassword,
              borderRadius: BorderRadius.circular(tokens.radiusTiny),
              child: Text(
                '忘记密码？',
                style: textTheme.labelMedium?.copyWith(color: palette.primary),
              ),
            ),
          ],
        ),
        SizedBox(height: tokens.spaceXs),
        LoginFieldBox(
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  key: const ValueKey('login-password-field'),
                  controller: widget.controller,
                  enabled: widget.enabled,
                  obscureText: _obscured,
                  textInputAction: TextInputAction.done,
                  style: textTheme.bodyLarge?.copyWith(
                    color: palette.onSurface,
                  ),
                  cursorColor: palette.primary,
                  decoration: InputDecoration.collapsed(
                    hintText: '请输入登录密码',
                    hintStyle: textTheme.bodyLarge?.copyWith(
                      color: palette.outline,
                    ),
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey('login-password-visibility-button'),
                onPressed: () => setState(() => _obscured = !_obscured),
                tooltip: _obscured ? '显示密码' : '隐藏密码',
                icon: Icon(
                  _obscured
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 18,
                  color: palette.onSurfaceVariant,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
