import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/stats_models.dart';
import '../../domain/stats_presenter.dart';

/// 场景与系统能耗拆解卡：每个场景的数值 + 占周期总能耗的进度条。
class EnergySplitCard extends StatelessWidget {
  const EnergySplitCard({
    super.key,
    required this.items,
    required this.totalKwh,
  });

  final List<EnergySplitItem> items;
  final double totalKwh;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: EdgeInsets.all(tokens.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('场景与系统能耗拆解', style: textTheme.titleMedium)),
              SizedBox(width: tokens.spaceSm),
              Text(
                formatTotalEnergyLabel(totalKwh),
                style: textTheme.labelMedium?.copyWith(
                  color: palette.onSurfaceVariant,
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.spaceMd),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) SizedBox(height: tokens.spaceMd),
            _EnergySplitRow(item: items[i]),
          ],
        ],
      ),
    );
  }
}

class _EnergySplitRow extends StatelessWidget {
  const _EnergySplitRow({required this.item});

  final EnergySplitItem item;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final accent = _splitColor(palette, item.kind);
    final percent = item.percent.clamp(0, 100);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(_splitIcon(item.kind), size: 16, color: accent),
            SizedBox(width: tokens.spaceXs),
            Expanded(
              child: Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyLarge?.copyWith(color: palette.onSurface),
              ),
            ),
            SizedBox(width: tokens.spaceSm),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${formatSplitMetric(item)} · ',
                    style: textTheme.bodyMedium?.copyWith(
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                  TextSpan(
                    text: '$percent%',
                    style: textTheme.bodyMedium?.copyWith(
                      color: palette.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: tokens.spaceXs),
        Container(
          height: 8,
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
            color: palette.surfaceContainerLow,
            borderRadius: BorderRadius.circular(tokens.radiusPill),
          ),
          child: FractionallySizedBox(
            widthFactor: percent / 100,
            heightFactor: 1,
            child: Container(
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(tokens.radiusPill),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

Color _splitColor(AppPalette palette, EnergySplitKind kind) => switch (kind) {
  EnergySplitKind.commute => palette.primary,
  EnergySplitKind.highway => palette.primaryContainer,
  EnergySplitKind.climate => palette.tertiary,
  EnergySplitKind.sentry => palette.secondary,
};

IconData _splitIcon(EnergySplitKind kind) => switch (kind) {
  EnergySplitKind.commute => Icons.directions_car_rounded,
  EnergySplitKind.highway => Icons.speed_rounded,
  EnergySplitKind.climate => Icons.ac_unit_rounded,
  EnergySplitKind.sentry => Icons.visibility_rounded,
};
