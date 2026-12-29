import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';

/// 输入框外壳：设计稿的圆角描边容器，内部 TextField 不再画边框。
///
/// 获得焦点时描边变成主色；[Focus] 的 `hasFocus` 覆盖子孙节点，
/// 所以包住内部 TextField 就能感知焦点变化。
class LoginFieldBox extends StatefulWidget {
  const LoginFieldBox({super.key, required this.child});

  final Widget child;

  @override
  State<LoginFieldBox> createState() => _LoginFieldBoxState();
}

class _LoginFieldBoxState extends State<LoginFieldBox> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (focused) => setState(() => _focused = focused),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: EdgeInsets.symmetric(
          horizontal: tokens.spaceMd,
          vertical: tokens.spaceSm,
        ),
        decoration: BoxDecoration(
          color: palette.surfaceContainerLow,
          borderRadius: BorderRadius.circular(tokens.radiusMedium),
          border: Border.all(
            color: _focused ? palette.primary : palette.outlineVariant,
          ),
        ),
        child: widget.child,
      ),
    );
  }
}
