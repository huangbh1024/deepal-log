import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';

/// 协议勾选行：勾选后才允许提交登录。
class LoginAgreementRow extends StatelessWidget {
  const LoginAgreementRow({
    super.key,
    required this.agreed,
    required this.onChanged,
    this.enabled = true,
  });

  final bool agreed;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      checked: agreed,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onChanged(!agreed) : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              key: const ValueKey('login-agreement-checkbox'),
              duration: const Duration(milliseconds: 120),
              width: 18,
              height: 18,
              margin: EdgeInsets.only(top: tokens.spaceXs / 2),
              decoration: BoxDecoration(
                color: agreed ? palette.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(tokens.radiusTiny),
                border: Border.all(
                  color: agreed ? palette.primary : palette.outlineVariant,
                  width: 1.5,
                ),
              ),
              child: agreed
                  ? Icon(Icons.check, size: 13, color: palette.onPrimary)
                  : null,
            ),
            SizedBox(width: tokens.spaceSm),
            Expanded(
              child: Text(
                '我已阅读并同意《智行能耗用户协议》与《隐私保护政策》',
                style: textTheme.bodyMedium?.copyWith(
                  color: palette.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
