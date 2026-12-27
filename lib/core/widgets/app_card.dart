import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_tokens.dart';

/// 卡片统一容器：圆角、内描边、柔和阴影。
///
/// 页面不要各自写 Container + BoxDecoration，避免圆角和阴影不一致。
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.radius,
    this.color,
    this.gradient,
    this.borderColor,
    this.boxShadow,
  });

  final Widget child;

  /// 默认使用 `context.tokens.spaceLg` 四周内边距。
  final EdgeInsetsGeometry? padding;

  /// 默认使用 `context.tokens.radiusCard`。
  final double? radius;
  final Color? color;

  /// 渐变背景；设置后优先于 [color]。
  final Gradient? gradient;

  /// 默认使用 `context.palette.cardBorder`。
  final Color? borderColor;

  /// 默认使用 `context.tokens.cardShadow`。
  final List<BoxShadow>? boxShadow;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    return Container(
      padding: padding ?? EdgeInsets.all(tokens.spaceLg),
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? palette.surface) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(radius ?? tokens.radiusCard),
        border: Border.all(color: borderColor ?? palette.cardBorder),
        boxShadow: boxShadow ?? tokens.cardShadow,
      ),
      child: child,
    );
  }
}
