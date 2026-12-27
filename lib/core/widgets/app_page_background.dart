import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// 页面渐变底色：顶部浅主色 → 表面 → 浅容器色，对应设计稿的页面背景。
class AppPageBackground extends StatelessWidget {
  const AppPageBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            palette.primarySoft.withValues(alpha: 0.7),
            palette.surface,
            palette.surfaceContainerLow,
          ],
          stops: const [0, 0.45, 1],
        ),
      ),
      child: child,
    );
  }
}
