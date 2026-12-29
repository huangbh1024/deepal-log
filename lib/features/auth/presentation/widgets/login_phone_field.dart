import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_typography.dart';
import '../../domain/auth_presenter.dart';
import 'login_field_box.dart';

/// 手机号输入：`+86` 前缀 + 11 位按 3-4-4 分组显示。
class LoginPhoneField extends StatelessWidget {
  const LoginPhoneField({
    super.key,
    required this.controller,
    this.enabled = true,
  });

  final TextEditingController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '手机号',
          style: textTheme.labelMedium?.copyWith(
            color: palette.onSurfaceVariant,
          ),
        ),
        SizedBox(height: tokens.spaceXs),
        LoginFieldBox(
          child: Row(
            children: [
              Text(
                '+86',
                style: AppTypography.monoSmall.copyWith(
                  color: palette.onSurfaceVariant,
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: tokens.spaceSm),
                child: Container(
                  width: 1,
                  height: 16,
                  color: palette.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              Expanded(
                child: TextField(
                  key: const ValueKey('login-phone-field'),
                  controller: controller,
                  enabled: enabled,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [_PhoneGroupFormatter()],
                  style: textTheme.bodyLarge?.copyWith(
                    color: palette.onSurface,
                  ),
                  cursorColor: palette.primary,
                  decoration: InputDecoration.collapsed(
                    hintText: '请输入 11 位手机号',
                    hintStyle: textTheme.bodyLarge?.copyWith(
                      color: palette.outline,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 边输入边按 3-4-4 分组，并丢弃非数字字符、最多保留 11 位。
class _PhoneGroupFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final formatted = formatPhoneGroups(newValue.text);
    if (formatted == newValue.text) {
      return newValue;
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
