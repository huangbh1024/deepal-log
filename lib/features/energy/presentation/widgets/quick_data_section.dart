import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/format/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/energy_models.dart';
import '../../domain/energy_presenter.dart';

/// 快捷数据：左侧今日行程大卡 + 右侧 2×2 指标小卡。
class QuickDataSection extends StatelessWidget {
  const QuickDataSection({
    super.key,
    required this.metrics,
    required this.onViewTrend,
  });

  final QuickMetrics metrics;
  final VoidCallback onViewTrend;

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
            Expanded(child: Text('快捷数据', style: textTheme.titleMedium)),
            Text(
              '今日实时与月度指标',
              style: textTheme.bodyMedium?.copyWith(
                color: palette.onSurfaceVariant,
              ),
            ),
          ],
        ),
        SizedBox(height: tokens.spaceMd),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _TodayTripCard(
                  metrics: metrics,
                  onViewTrend: onViewTrend,
                ),
              ),
              SizedBox(width: tokens.spaceSm),
              Expanded(child: _MiniMetricGrid(metrics: metrics)),
            ],
          ),
        ),
      ],
    );
  }
}

class _TodayTripCard extends StatelessWidget {
  const _TodayTripCard({required this.metrics, required this.onViewTrend});

  final QuickMetrics metrics;
  final VoidCallback onViewTrend;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(tokens.radiusPill);
    return AppCard(
      padding: EdgeInsets.all(tokens.spaceMd),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          palette.primarySoft.withValues(alpha: 0.7),
          palette.surfaceLowest,
          palette.primarySoftStrong.withValues(alpha: 0.4),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '今日行程',
                  style: textTheme.titleMedium?.copyWith(
                    color: palette.primary,
                  ),
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: palette.surfaceLowest,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: palette.outlineVariant.withValues(alpha: 0.3),
                  ),
                ),
                child: Icon(
                  Icons.bolt_rounded,
                  size: 14,
                  color: palette.primary,
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.spaceMd),
          Container(
            padding: EdgeInsets.all(tokens.spaceSm),
            decoration: BoxDecoration(
              color: palette.surfaceLowest.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(tokens.radiusMedium),
              border: Border.all(
                color: palette.outlineVariant.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _TripStat(
                    label: '行驶距离',
                    value: formatOneDecimal(metrics.todayDistanceKm),
                    unit: 'km',
                    valueColor: palette.onSurface,
                  ),
                ),
                SizedBox(width: tokens.spaceSm),
                Expanded(
                  child: _TripStat(
                    label: '纯电电耗',
                    value: formatOneDecimal(
                      metrics.todayConsumptionKwhPer100Km,
                    ),
                    valueColor: palette.primary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: tokens.spaceMd),
          Row(
            children: [
              Material(
                color: palette.primary,
                borderRadius: radius,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onViewTrend,
                  borderRadius: radius,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: tokens.spaceMd,
                      vertical: tokens.spaceXs,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '去看看',
                          style: textTheme.labelMedium?.copyWith(
                            color: palette.onPrimary,
                          ),
                        ),
                        SizedBox(width: tokens.spaceXs),
                        Icon(
                          Icons.arrow_circle_right_outlined,
                          size: 14,
                          color: palette.onPrimary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Spacer(),
              Icon(
                Icons.route_rounded,
                size: 20,
                color: palette.primary.withValues(alpha: 0.3),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TripStat extends StatelessWidget {
  const _TripStat({
    required this.label,
    required this.value,
    required this.valueColor,
    this.unit,
  });

  final String label;
  final String value;
  final String? unit;
  final Color valueColor;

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
          style: textTheme.labelMedium?.copyWith(
            color: palette.onSurfaceVariant,
          ),
        ),
        SizedBox(height: tokens.spaceXs),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text.rich(
            TextSpan(
              style: textTheme.titleLarge?.copyWith(color: valueColor),
              children: [
                TextSpan(text: value),
                if (unit != null)
                  TextSpan(
                    text: ' $unit',
                    style: textTheme.bodyMedium?.copyWith(
                      color: palette.onSurfaceVariant,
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

class _MiniMetricGrid extends StatelessWidget {
  const _MiniMetricGrid({required this.metrics});

  final QuickMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _MiniMetricCard(
                  title: '平均电耗',
                  titleColor: palette.primary,
                  accent: palette.primary,
                  icon: Icons.electric_bolt_rounded,
                  value: _RichValue.text(
                    context,
                    value: formatOneDecimal(
                      metrics.averageConsumptionKwhPer100Km,
                    ),
                    unit: 'kWh',
                    valueColor: palette.primary,
                  ),
                ),
              ),
              SizedBox(width: tokens.spaceSm),
              Expanded(
                child: _MiniMetricCard(
                  title: '补能次数',
                  titleColor: palette.tertiary,
                  accent: palette.tertiary,
                  icon: Icons.ev_station_rounded,
                  value: Text(
                    '本月 ${metrics.chargesThisMonth} 次',
                    style: textTheme.bodyMedium?.copyWith(
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: tokens.spaceSm),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _MiniMetricCard(
                  title: '车况胎压',
                  titleColor: palette.primary,
                  accent: palette.primary,
                  icon: Icons.tire_repair_rounded,
                  value: _RichValue.text(
                    context,
                    value: formatTirePressure(metrics.tirePressureBar),
                    unit: 'bar',
                    valueColor: palette.primary,
                  ),
                ),
              ),
              SizedBox(width: tokens.spaceSm),
              Expanded(
                child: _MiniMetricCard(
                  title: '下次保养',
                  titleColor: palette.onSurface,
                  accent: palette.tertiary,
                  icon: Icons.build_rounded,
                  value: Text(
                    '${formatCount(metrics.nextMaintenanceKm)} km',
                    style: textTheme.bodyMedium?.copyWith(
                      color: palette.tertiary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RichValue {
  const _RichValue._();

  static Widget text(
    BuildContext context, {
    required String value,
    required String unit,
    required Color valueColor,
  }) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Text.rich(
      TextSpan(
        style: textTheme.labelLarge?.copyWith(color: valueColor),
        children: [
          TextSpan(text: value),
          TextSpan(
            text: ' $unit',
            style: textTheme.bodyMedium?.copyWith(
              color: palette.onSurfaceVariant,
            ),
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _MiniMetricCard extends StatelessWidget {
  const _MiniMetricCard({
    required this.title,
    required this.titleColor,
    required this.accent,
    required this.icon,
    required this.value,
  });

  final String title;
  final Color titleColor;
  final Color accent;
  final IconData icon;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: EdgeInsets.all(tokens.spaceSm),
      radius: tokens.radiusLarge,
      color: palette.surfaceLowest.withValues(alpha: 0.95),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelLarge?.copyWith(color: titleColor),
              ),
              SizedBox(height: tokens.spaceXs),
              value,
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Icon(icon, size: 16, color: accent.withValues(alpha: 0.45)),
          ),
        ],
      ),
    );
  }
}
