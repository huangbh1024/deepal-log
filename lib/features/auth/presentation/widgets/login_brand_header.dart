import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';

/// 登录页品牌区：应用图标 + 「智行能耗」标题与专版胶囊 + 一句定位文案。
class LoginBrandHeader extends StatelessWidget {
  const LoginBrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: palette.primary,
            borderRadius: BorderRadius.circular(tokens.radiusCard),
            border: Border.all(
              color: palette.outlineVariant.withValues(alpha: 0.3),
            ),
            boxShadow: tokens.cardShadow,
          ),
          child: Icon(Icons.bolt_rounded, size: 32, color: palette.onPrimary),
        ),
        SizedBox(height: tokens.spaceMd),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('智行能耗', style: textTheme.displaySmall),
            SizedBox(width: tokens.spaceSm),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.spaceSm,
                vertical: tokens.spaceXs,
              ),
              decoration: BoxDecoration(
                color: palette.primarySoft,
                borderRadius: BorderRadius.circular(tokens.radiusPill),
              ),
              child: Text(
                '纯电专版',
                style: textTheme.labelMedium?.copyWith(color: palette.primary),
              ),
            ),
          ],
        ),
        SizedBox(height: tokens.spaceXs),
        Text(
          '精准记录每一度电与每一公里续航',
          textAlign: TextAlign.center,
          style: textTheme.bodyLarge?.copyWith(color: palette.onSurfaceVariant),
        ),
      ],
    );
  }
}
