import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/format/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/stats_models.dart';
import '../../domain/stats_presenter.dart';

/// 补能结构与峰谷分析卡：谷电占比 + 三种补能方式 + 错峰家充省钱条。
class ChargingStructureCard extends StatelessWidget {
  const ChargingStructureCard({
    super.key,
    required this.charging,
    required this.period,
  });

  final ChargingStructure charging;
  final StatsPeriod period;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: EdgeInsets.all(tokens.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('补能结构与峰谷分析', style: textTheme.titleMedium)),
              SizedBox(width: tokens.spaceSm),
              _ValleyShareBadge(percent: valleySharePercent(charging)),
            ],
          ),
          SizedBox(height: tokens.spaceMd),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < charging.items.length; i++) ...[
                  if (i > 0) SizedBox(width: tokens.spaceSm),
                  Expanded(child: _ChargingMethodTile(item: charging.items[i])),
                ],
              ],
            ),
          ),
          SizedBox(height: tokens.spaceMd),
          _SavingsBanner(
            title: formatSavingsTitle(period),
            savedCents: charging.savedCents,
          ),
        ],
      ),
    );
  }
}

class _ValleyShareBadge extends StatelessWidget {
  const _ValleyShareBadge({required this.percent});

  final int percent;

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
        color: palette.secondarySoft,
        borderRadius: BorderRadius.circular(tokens.radiusPill),
      ),
      child: Text(
        formatValleyShareLabel(percent),
        style: textTheme.labelMedium?.copyWith(color: palette.secondary),
      ),
    );
  }
}

class _ChargingMethodTile extends StatelessWidget {
  const _ChargingMethodTile({required this.item});

  final ChargingMethodItem item;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final highlighted = item.kind == ChargingMethodKind.homeValley;
    return Container(
      padding: EdgeInsets.all(tokens.spaceSm),
      decoration: BoxDecoration(
        color: highlighted
            ? palette.primarySoftStrong.withValues(alpha: 0.7)
            : palette.surfaceContainerLow,
        borderRadius: BorderRadius.circular(tokens.radiusLarge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelMedium?.copyWith(
              color: highlighted ? palette.primary : palette.onSurfaceVariant,
            ),
          ),
          SizedBox(height: tokens.spaceXs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: formatChargingKwh(item.kwh),
                    style: textTheme.titleMedium?.copyWith(
                      color: palette.onSurface,
                    ),
                  ),
                  TextSpan(
                    text: ' kWh',
                    style: textTheme.labelMedium?.copyWith(
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              maxLines: 1,
            ),
          ),
          SizedBox(height: tokens.spaceXs),
          Text(
            formatPricePerKwh(item.priceCentsPerKwh),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelMedium?.copyWith(
              color: palette.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SavingsBanner extends StatelessWidget {
  const _SavingsBanner({required this.title, required this.savedCents});

  final String title;
  final int savedCents;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spaceMd,
        vertical: tokens.spaceSm,
      ),
      decoration: BoxDecoration(
        color: palette.primarySoft.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(tokens.radiusSmall),
        border: Border.all(color: palette.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.savings_rounded, size: 18, color: palette.primary),
          SizedBox(width: tokens.spaceXs),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium?.copyWith(color: palette.onSurface),
            ),
          ),
          SizedBox(width: tokens.spaceSm),
          Text(
            formatYuanDetail(savedCents),
            style: textTheme.titleMedium?.copyWith(color: palette.primary),
          ),
        ],
      ),
    );
  }
}
