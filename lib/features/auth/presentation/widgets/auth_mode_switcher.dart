import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../domain/auth_models.dart';

/// 登录方式分段切换：验证码登录 / 密码登录。
class AuthModeSwitcher extends StatelessWidget {
  const AuthModeSwitcher({
    super.key,
    required this.mode,
    required this.onChanged,
    this.enabled = true,
  });

  final AuthMode mode;
  final ValueChanged<AuthMode> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    return Container(
      padding: EdgeInsets.all(tokens.spaceXs),
      decoration: BoxDecoration(
        color: palette.surfaceContainerLow,
        borderRadius: BorderRadius.circular(tokens.radiusPill),
        border: Border.all(color: palette.cardBorder),
      ),
      child: Row(
        children: [
          for (final item in AuthMode.values)
            Expanded(
              child: _ModeTab(
                label: item.label,
                selected: item == mode,
                onTap: enabled ? () => onChanged(item) : null,
              ),
            ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(tokens.radiusPill);
    return Semantics(
      button: true,
      selected: selected,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: selected ? tokens.cardShadow : null,
        ),
        child: Material(
          color: selected ? palette.primary : Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: tokens.spaceXs),
              child: Center(
                child: Text(
                  label,
                  style: textTheme.labelMedium?.copyWith(
                    color: selected
                        ? palette.onPrimary
                        : palette.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
