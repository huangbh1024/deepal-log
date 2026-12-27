import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/stats_models.dart';
import '../../domain/stats_presenter.dart';

/// 主卡：平均百公里电耗 + WLTP 续航达成率 + 总用电量 / 统计里程 / 动能回收。
class EfficiencyScoreCard extends StatelessWidget {
  const EfficiencyScoreCard({super.key, required this.score});

  final EfficiencyScore score;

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
              Icon(Icons.analytics_rounded, size: 18, color: palette.onPrimary),
              SizedBox(width: tokens.spaceXs),
              Expanded(
                child: Text(
                  '平均百公里电耗',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: palette.onPrimary,
                  ),
                ),
              ),
              SizedBox(width: tokens.spaceSm),
              _RankBadge(percent: score.betterThanPercent),
            ],
          ),
          SizedBox(height: tokens.spaceMd),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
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
                        formatConsumptionValue(score.kwhPer100Km),
                        style: textTheme.displaySmall?.copyWith(
                          color: palette.onPrimary,
                          height: 1,
                        ),
                      ),
                      SizedBox(width: tokens.spaceXs),
                      Text(
                        'kWh/100km',
                        style: textTheme.bodyMedium?.copyWith(
                          color: softOnPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: tokens.spaceMd),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'WLTP 续航达成率',
                    style: textTheme.labelMedium?.copyWith(
                      color: softOnPrimary,
                    ),
                  ),
                  Text(
                    formatAchievementValue(score.wltpAchievementPercent),
                    style: textTheme.titleLarge?.copyWith(
                      color: palette.onPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: tokens.spaceMd),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: tokens.spaceMd,
              vertical: tokens.spaceSm,
            ),
            decoration: BoxDecoration(
              color: palette.onPrimary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(tokens.radiusMedium),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _HeroMetric(
                    label: '总用电量',
                    value: formatTotalKwhValue(score.totalKwh),
                    unit: 'kWh',
                  ),
                ),
                const _MetricDivider(),
                Expanded(
                  child: _HeroMetric(
                    label: '统计里程',
                    value: formatTotalKmValue(score.totalKm),
                    unit: 'km',
                  ),
                ),
                const _MetricDivider(),
                Expanded(
                  child: _HeroMetric(
                    label: '动能回收',
                    value: formatRegenValue(score.regenKwh),
                    unit: 'kWh',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RankBadge extends StatelessWidget {
  const _RankBadge({required this.percent});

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
        color: palette.onPrimary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(tokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.emoji_events_rounded, size: 12, color: palette.onPrimary),
          SizedBox(width: tokens.spaceXs),
          Text(
            formatBetterThanLabel(percent),
            style: textTheme.labelMedium?.copyWith(color: palette.onPrimary),
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({
    required this.label,
    required this.value,
    required this.unit,
  });

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.labelMedium?.copyWith(
            color: palette.onPrimary.withValues(alpha: 0.8),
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
                  text: value,
                  style: textTheme.titleMedium?.copyWith(
                    color: palette.onPrimary,
                  ),
                ),
                TextSpan(
                  text: ' $unit',
                  style: textTheme.labelMedium?.copyWith(
                    color: palette.onPrimary.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
            maxLines: 1,
          ),
        ),
      ],
    );
  }
}

class _MetricDivider extends StatelessWidget {
  const _MetricDivider();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    return Container(
      width: 1,
      height: 36,
      margin: EdgeInsets.symmetric(horizontal: tokens.spaceSm),
      color: palette.onPrimary.withValues(alpha: 0.2),
    );
  }
}
