import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/bill_models.dart';
import '../../domain/bill_presenter.dart';

/// 一个时间分组的账单：分组标题 + 组内小计 + 明细卡片。
class BillGroupSection extends StatelessWidget {
  const BillGroupSection({super.key, required this.group});

  final BillGroup group;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.spaceXs),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  group.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelLarge,
                ),
              ),
              SizedBox(width: tokens.spaceSm),
              Text(
                formatBillGroupExpense(group),
                style: textTheme.labelMedium?.copyWith(
                  color: palette.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: tokens.spaceSm),
        AppCard(
          padding: EdgeInsets.zero,
          color: palette.surfaceLowest.withValues(alpha: 0.9),
          child: Column(
            children: [
              for (var i = 0; i < group.records.length; i++) ...[
                if (i > 0) const Divider(),
                _BillRecordTile(record: group.records[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _BillRecordTile extends StatelessWidget {
  const _BillRecordTile({required this.record});

  final BillRecord record;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final style = _styleFor(palette, record.kind);
    return Padding(
      padding: EdgeInsets.all(tokens.spaceMd),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: style.background,
              borderRadius: BorderRadius.circular(tokens.radiusMedium),
            ),
            child: Icon(style.icon, size: 16, color: style.foreground),
          ),
          SizedBox(width: tokens.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        record.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (record.badge != null) ...[
                      SizedBox(width: tokens.spaceXs),
                      _RecordBadge(label: record.badge!),
                    ],
                  ],
                ),
                Text(
                  record.meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: tokens.spaceMd),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatBillAmount(record.amountCents),
                style: textTheme.titleMedium,
              ),
              if (record.note != null)
                Text(
                  record.note!,
                  style: textTheme.labelMedium?.copyWith(color: style.note),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecordBadge extends StatelessWidget {
  const _RecordBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: tokens.spaceXs),
      decoration: BoxDecoration(
        color: palette.primarySoft,
        borderRadius: BorderRadius.circular(tokens.radiusSmall),
      ),
      child: Text(
        label,
        style: textTheme.labelMedium?.copyWith(color: palette.primary),
      ),
    );
  }
}

({IconData icon, Color foreground, Color background, Color note}) _styleFor(
  AppPalette palette,
  BillKind kind,
) => switch (kind) {
  BillKind.supercharge => (
    icon: Icons.ev_station_rounded,
    foreground: palette.primary,
    background: palette.primarySoft,
    note: palette.primary,
  ),
  BillKind.charging => (
    icon: Icons.bolt_rounded,
    foreground: palette.secondary,
    background: palette.secondarySoft.withValues(alpha: 0.7),
    note: palette.secondary,
  ),
  BillKind.parking => (
    icon: Icons.local_parking_rounded,
    foreground: palette.primary,
    background: palette.primarySoft,
    note: palette.onSurfaceVariant,
  ),
  BillKind.maintenance => (
    icon: Icons.build_rounded,
    foreground: palette.tertiary,
    background: palette.tertiarySoft,
    note: palette.tertiary,
  ),
  BillKind.toll => (
    icon: Icons.toll_rounded,
    foreground: palette.primary,
    background: palette.primarySoft,
    note: palette.onSurfaceVariant,
  ),
  BillKind.carWash => (
    icon: Icons.local_car_wash_rounded,
    foreground: palette.onSurfaceVariant,
    background: palette.surfaceContainerLow,
    note: palette.onSurfaceVariant,
  ),
};
