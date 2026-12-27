import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/energy_models.dart';
import '../../domain/energy_presenter.dart';

/// 最近记录：3 条能耗 / 停车支出，附「全部」入口。
class RecentRecordsSection extends StatelessWidget {
  const RecentRecordsSection({
    super.key,
    required this.records,
    required this.onViewAll,
  });

  final List<RecentRecord> records;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('最近记录', style: textTheme.titleMedium)),
            InkWell(
              onTap: onViewAll,
              borderRadius: BorderRadius.circular(tokens.radiusSmall),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: tokens.spaceXs,
                  vertical: 2,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '全部',
                      style: textTheme.bodyMedium?.copyWith(
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: palette.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: tokens.spaceSm),
        if (records.isEmpty)
          const EmptyState(icon: Icons.receipt_long_rounded, title: '暂无记录')
        else
          AppCard(
            padding: EdgeInsets.all(tokens.spaceMd),
            child: Column(
              children: [
                for (var i = 0; i < records.length; i++) ...[
                  if (i > 0) const Divider(),
                  Padding(
                    padding: EdgeInsets.only(
                      top: i == 0 ? 0 : tokens.spaceSm,
                      bottom: i == records.length - 1 ? 0 : tokens.spaceSm,
                    ),
                    child: _RecordRow(record: records[i]),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({required this.record});

  final RecentRecord record;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final style = _styleFor(palette, record.kind);
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: style.background,
            shape: BoxShape.circle,
          ),
          child: Icon(style.icon, size: 16, color: style.foreground),
        ),
        SizedBox(width: tokens.spaceSm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                record.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelLarge,
              ),
              SizedBox(height: tokens.spaceXs),
              Text(
                '${record.occurredLabel} · ${record.detail}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelMedium?.copyWith(
                  color: palette.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: tokens.spaceSm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              formatExpenseAmount(record.amountCents),
              style: textTheme.titleMedium,
            ),
            if (record.unitPriceLabel != null) ...[
              SizedBox(height: tokens.spaceXs),
              Text(
                record.unitPriceLabel!,
                style: textTheme.labelMedium?.copyWith(color: style.unitColor),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

({IconData icon, Color foreground, Color background, Color unitColor})
_styleFor(AppPalette palette, EnergyRecordKind kind) => switch (kind) {
  EnergyRecordKind.supercharge => (
    icon: Icons.ev_station_rounded,
    foreground: palette.primary,
    background: palette.primarySoft,
    unitColor: palette.primary,
  ),
  EnergyRecordKind.charging => (
    icon: Icons.bolt_rounded,
    foreground: palette.secondary,
    background: palette.secondarySoft.withValues(alpha: 0.6),
    unitColor: palette.secondary,
  ),
  EnergyRecordKind.parking => (
    icon: Icons.local_parking_rounded,
    foreground: palette.primary,
    background: palette.primarySoft,
    unitColor: palette.primary,
  ),
};
