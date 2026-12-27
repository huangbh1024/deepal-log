import 'package:material_ui/material_ui.dart';

import 'theme/app_colors.dart';
import 'theme/app_tokens.dart';

/// 应用主导航的四个页面入口。中央「记能耗」是动作按钮，不是 Tab。
enum AppTab { home, bills, stats, profile }

extension AppTabPresentation on AppTab {
  String get label => switch (this) {
    AppTab.home => '首页',
    AppTab.bills => '账单',
    AppTab.stats => '统计',
    AppTab.profile => '我的',
  };

  IconData get icon => switch (this) {
    AppTab.home => Icons.home_outlined,
    AppTab.bills => Icons.receipt_long_outlined,
    AppTab.stats => Icons.pie_chart_outline_rounded,
    AppTab.profile => Icons.person_outline_rounded,
  };

  IconData get activeIcon => switch (this) {
    AppTab.home => Icons.home_rounded,
    AppTab.bills => Icons.receipt_long_rounded,
    AppTab.stats => Icons.pie_chart_rounded,
    AppTab.profile => Icons.person_rounded,
  };
}

/// 底部导航：四 Tab + 居中的凸起「记能耗」按钮，对应设计稿的 five-slot nav。
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.onAdd,
  });

  final AppTab selected;
  final ValueChanged<AppTab> onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surfaceLowest.withValues(alpha: 0.95),
        border: Border(
          top: BorderSide(color: palette.outlineVariant.withValues(alpha: 0.3)),
        ),
        boxShadow: tokens.navShadow,
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: tokens.spaceSm),
            child: Row(
              children: [
                Expanded(
                  child: _NavTabButton(
                    tab: AppTab.home,
                    selected: selected == AppTab.home,
                    onTap: () => onSelect(AppTab.home),
                  ),
                ),
                Expanded(
                  child: _NavTabButton(
                    tab: AppTab.bills,
                    selected: selected == AppTab.bills,
                    onTap: () => onSelect(AppTab.bills),
                  ),
                ),
                Expanded(child: _CenterAddButton(onTap: onAdd)),
                Expanded(
                  child: _NavTabButton(
                    tab: AppTab.stats,
                    selected: selected == AppTab.stats,
                    onTap: () => onSelect(AppTab.stats),
                  ),
                ),
                Expanded(
                  child: _NavTabButton(
                    tab: AppTab.profile,
                    selected: selected == AppTab.profile,
                    onTap: () => onSelect(AppTab.profile),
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

class _NavTabButton extends StatelessWidget {
  const _NavTabButton({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final AppTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final color = selected ? palette.primary : palette.onSurfaceVariant;
    return Semantics(
      selected: selected,
      button: true,
      label: tab.label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.radiusLarge),
        child: SizedBox(
          height: 64,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected ? tab.activeIcon : tab.icon,
                size: 16,
                color: color,
              ),
              SizedBox(height: tokens.spaceXs),
              Text(
                tab.label,
                style: textTheme.labelMedium?.copyWith(
                  color: color,
                  height: 1,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              if (selected) ...[
                SizedBox(height: tokens.spaceXs),
                Container(
                  width: 16,
                  height: 2,
                  decoration: BoxDecoration(
                    color: palette.primary,
                    borderRadius: BorderRadius.circular(tokens.radiusPill),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CenterAddButton extends StatelessWidget {
  const _CenterAddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Transform.translate(
      offset: const Offset(0, -12),
      child: Semantics(
        button: true,
        label: '记能耗',
        child: Material(
          color: palette.surfaceLowest,
          shape: const CircleBorder(),
          elevation: 6,
          shadowColor: palette.shadow.withValues(alpha: 0.35),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Material(
              color: palette.primary,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: 56,
                  height: 56,
                  child: Icon(
                    Icons.add_rounded,
                    size: 20,
                    color: palette.onPrimary,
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
