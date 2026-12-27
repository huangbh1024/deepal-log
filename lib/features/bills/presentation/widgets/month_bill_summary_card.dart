import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/format/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/bill_models.dart';
import '../../domain/bill_presenter.dart';

/// 本月账单汇总卡：月份切换、笔数、总支出、日均与分类小计。
class MonthBillSummaryCard extends StatelessWidget {
  const MonthBillSummaryCard({
    super.key,
    required this.summary,
    required this.onPrevMonth,
    required this.onNextMonth,
  });

  final BillMonthSummary summary;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final softOnPrimary = palette.onPrimary.withValues(alpha: 0.8);
    return AppCard(
      color: palette.primary,
      borderColor: palette.primary,
      boxShadow: tokens.navShadow,
      padding: EdgeInsets.all(tokens.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    _MonthArrowButton(
                      key: const ValueKey('bill-prev-month'),
                      icon: Icons.chevron_left_rounded,
                      label: '上一月',
                      onTap: onPrevMonth,
                    ),
                    SizedBox(width: tokens.spaceXs),
                    Flexible(
                      child: Text(
                        formatBillMonthTitle(summary.month),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelLarge?.copyWith(
                          color: palette.onPrimary,
                        ),
                      ),
                    ),
                    SizedBox(width: tokens.spaceXs),
                    _MonthArrowButton(
                      key: const ValueKey('bill-next-month'),
                      icon: Icons.chevron_right_rounded,
                      label: '下一月',
                      onTap: onNextMonth,
                    ),
                  ],
                ),
              ),
              SizedBox(width: tokens.spaceSm),
              _BillCountBadge(count: summary.recordCount),
            ],
          ),
          SizedBox(height: tokens.spaceMd),
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        formatYuanDetail(summary.totalCents),
                        style: textTheme.displaySmall?.copyWith(
                          color: palette.onPrimary,
                          height: 1,
                        ),
                      ),
                      SizedBox(width: tokens.spaceXs),
                      Text(
                        '本月总支出',
                        style: textTheme.bodyMedium?.copyWith(
                          color: softOnPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: tokens.spaceMd),
              Text(
                formatBillDailyAverage(summary.totalCents, summary.month),
                style: textTheme.labelMedium?.copyWith(
                  color: palette.onPrimary.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.spaceMd),
          Container(
            padding: EdgeInsets.only(top: tokens.spaceSm),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: palette.onPrimary.withValues(alpha: 0.2),
                ),
              ),
            ),
            child: Row(
              children: [
                for (var i = 0; i < summary.categories.length; i++) ...[
                  if (i > 0) SizedBox(width: tokens.spaceSm),
                  Expanded(
                    child: _CategoryTotalBox(total: summary.categories[i]),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthArrowButton extends StatelessWidget {
  const _MonthArrowButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: palette.onPrimary.withValues(alpha: 0.15),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 28,
            height: 28,
            child: Icon(icon, size: 14, color: palette.onPrimary),
          ),
        ),
      ),
    );
  }
}

class _BillCountBadge extends StatelessWidget {
  const _BillCountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spaceSm,
        vertical: tokens.spaceXs,
      ),
      decoration: BoxDecoration(
        color: palette.onPrimary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(tokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.receipt_long_rounded, size: 12, color: palette.onPrimary),
          SizedBox(width: tokens.spaceXs),
          Text(
            formatBillCountLabel(count),
            style: textTheme.labelMedium?.copyWith(color: palette.onPrimary),
          ),
        ],
      ),
    );
  }
}

class _CategoryTotalBox extends StatelessWidget {
  const _CategoryTotalBox({required this.total});

  final BillCategoryTotal total;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spaceSm,
        vertical: tokens.spaceXs,
      ),
      decoration: BoxDecoration(
        color: palette.onPrimary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(tokens.radiusMedium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            total.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelMedium?.copyWith(
              color: palette.onPrimary.withValues(alpha: 0.8),
              height: 1.2,
            ),
          ),
          SizedBox(height: tokens.spaceXs),
          Text(
            formatYuanCompact(total.amountCents),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleMedium?.copyWith(color: palette.onPrimary),
          ),
        ],
      ),
    );
  }
}
