import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../domain/bill_models.dart';
import '../../domain/bill_presenter.dart';

/// 账单分类筛选 chips：横向滚动，选中项为主色实心胶囊。
class BillFilterBar extends StatelessWidget {
  const BillFilterBar({
    super.key,
    required this.filters,
    required this.selected,
    required this.onSelected,
  });

  final List<BillFilterOption> filters;

  /// 当前选中的分类；null 表示「全部」。
  final BillCategory? selected;
  final ValueChanged<BillCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.only(bottom: tokens.spaceXs),
      child: Row(
        children: [
          for (var i = 0; i < filters.length; i++) ...[
            if (i > 0) SizedBox(width: tokens.spaceSm),
            _BillFilterChip(
              key: ValueKey(
                'bill-filter-${filters[i].category?.name ?? 'all'}',
              ),
              option: filters[i],
              selected: filters[i].category == selected,
              onTap: () => onSelected(filters[i].category),
            ),
          ],
        ],
      ),
    );
  }
}

class _BillFilterChip extends StatelessWidget {
  const _BillFilterChip({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final BillFilterOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? palette.primary : palette.surfaceLowest,
        shape: StadiumBorder(
          side: selected
              ? BorderSide.none
              : BorderSide(
                  color: palette.outlineVariant.withValues(alpha: 0.4),
                ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: tokens.spaceMd,
              vertical: tokens.spaceXs,
            ),
            child: Text(
              formatBillFilterLabel(option),
              style: textTheme.labelMedium?.copyWith(
                color: selected ? palette.onPrimary : palette.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
