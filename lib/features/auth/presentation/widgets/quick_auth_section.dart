import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';

/// 其他登录方式：分割标题 + 微信一键登录 / 车企账号授权。
class QuickAuthSection extends StatelessWidget {
  const QuickAuthSection({
    super.key,
    required this.onWeChat,
    required this.onVehicleAccount,
    this.enabled = true,
  });

  final VoidCallback onWeChat;
  final VoidCallback onVehicleAccount;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final hairline = palette.outlineVariant.withValues(alpha: 0.4);
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Container(height: 1, color: hairline)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: tokens.spaceMd),
              child: Text(
                '其他登录方式',
                style: textTheme.labelMedium?.copyWith(
                  color: palette.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(child: Container(height: 1, color: hairline)),
          ],
        ),
        SizedBox(height: tokens.spaceLg),
        Row(
          children: [
            Expanded(
              child: _QuickAuthButton(
                key: const ValueKey('login-wechat-button'),
                icon: Icons.chat_bubble_outline_rounded,
                iconColor: palette.secondary,
                label: '微信一键登录',
                onTap: enabled ? onWeChat : null,
              ),
            ),
            SizedBox(width: tokens.spaceSm),
            Expanded(
              child: _QuickAuthButton(
                key: const ValueKey('login-vehicle-button'),
                icon: Icons.electric_car_outlined,
                iconColor: palette.primary,
                label: '车企账号授权',
                onTap: enabled ? onVehicleAccount : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickAuthButton extends StatelessWidget {
  const _QuickAuthButton({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(tokens.radiusPill);
    return Container(
      decoration: BoxDecoration(
        color: palette.surfaceContainerLow,
        borderRadius: radius,
        border: Border.all(
          color: palette.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: tokens.spaceMd,
              vertical: tokens.spaceSm,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 16, color: iconColor),
                SizedBox(width: tokens.spaceXs),
                Text(
                  label,
                  style: textTheme.labelMedium?.copyWith(
                    color: palette.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
