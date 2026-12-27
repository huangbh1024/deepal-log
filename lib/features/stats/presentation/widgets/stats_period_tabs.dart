import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../domain/stats_models.dart';

/// 统计周期切换条：本周 / 本月 / 近半年 / 全年，选中项为主色实心胶囊。
class StatsPeriodTabs extends StatelessWidget {
  const StatsPeriodTabs({
    super.key,
    required this.periods,
    required this.selected,
    required this.onSelected,
  });

  final List<StatsPeriod> periods;
  final StatsPeriod selected;
  final ValueChanged<StatsPeriod> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final radius = BorderRadius.circular(tokens.radiusPill);
    return Container(
      padding: EdgeInsets.all(tokens.spaceXs),
      decoration: BoxDecoration(
        color: palette.surfaceLowest.withValues(alpha: 0.9),
        borderRadius: radius,
        border: Border.all(
          color: palette.outlineVariant.withValues(alpha: 0.3),
        ),
        boxShadow: tokens.cardShadow,
      ),
      child: Row(
        children: [
          for (final period in periods)
            Expanded(
              child: _PeriodTab(
                key: ValueKey('stats-period-${period.name}'),
                label: period.label,
                selected: period == selected,
                onTap: () => onSelected(period),
              ),
            ),
        ],
      ),
    );
  }
}

class _PeriodTab extends StatelessWidget {
  const _PeriodTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(tokens.radiusPill);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: tokens.spaceXs + 2),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? palette.primary : Colors.transparent,
            borderRadius: radius,
            boxShadow: selected ? tokens.cardShadow : null,
          ),
          child: Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: selected ? palette.onPrimary : palette.onSurfaceVariant,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
