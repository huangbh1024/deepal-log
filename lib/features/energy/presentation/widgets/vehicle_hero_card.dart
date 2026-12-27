import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/app_typography.dart';
import '../../../../core/format/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/soft_pill_button.dart';
import '../../domain/energy_models.dart';
import '../../domain/energy_presenter.dart';

/// 融合主卡：车辆状态 + 本月综合成本 + 车辆切换。
class VehicleHeroCard extends StatelessWidget {
  const VehicleHeroCard({
    super.key,
    required this.vehicle,
    required this.cost,
    required this.onSwitchVehicle,
  });

  final VehicleStatus vehicle;
  final CostSummary cost;
  final VoidCallback onSwitchVehicle;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    return AppCard(
      borderColor: palette.surfaceLowest,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          palette.primarySoftStrong.withValues(alpha: 0.65),
          palette.surfaceLowest,
          palette.primarySoft.withValues(alpha: 0.9),
        ],
        stops: const [0, 0.5, 1],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _VehicleStatusBlock(vehicle: vehicle),
          SizedBox(height: tokens.spaceMd),
          _CostBanner(cost: cost),
          SizedBox(height: tokens.spaceMd),
          _VehicleFooter(vehicle: vehicle, onSwitchVehicle: onSwitchVehicle),
        ],
      ),
    );
  }
}

class _VehicleStatusBlock extends StatelessWidget {
  const _VehicleStatusBlock({required this.vehicle});

  final VehicleStatus vehicle;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text('车辆信息', style: textTheme.titleMedium)),
            _MetricChip(
              icon: Icons.bolt_rounded,
              label: '${formatCount(vehicle.rangeKm)} km',
              color: palette.primary,
            ),
            SizedBox(width: tokens.spaceMd),
            _MetricChip(
              icon: Icons.battery_charging_full_rounded,
              label: '${vehicle.batteryPercent}%',
              color: palette.secondary,
            ),
          ],
        ),
        SizedBox(height: tokens.spaceXs),
        Text(
          '更新于 ${formatDateTimeMinute(vehicle.updatedAt)} · '
          '${vehicle.modeLabel} · ${vehicle.location}',
          style: AppTypography.monoSmall.copyWith(
            color: palette.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        SizedBox(width: tokens.spaceXs),
        Text(label, style: textTheme.labelMedium?.copyWith(color: color)),
      ],
    );
  }
}

class _CostBanner extends StatelessWidget {
  const _CostBanner({required this.cost});

  final CostSummary cost;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final softOnPrimary = palette.onPrimary.withValues(alpha: 0.8);
    return Container(
      padding: EdgeInsets.all(tokens.spaceMd),
      decoration: BoxDecoration(
        color: palette.primary,
        borderRadius: BorderRadius.circular(tokens.radiusLarge),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
                        '综合成本',
                        style: textTheme.labelMedium?.copyWith(
                          color: softOnPrimary,
                        ),
                      ),
                      SizedBox(width: tokens.spaceXs),
                      Text(
                        formatYuanPerKm(cost.costPerKmCents),
                        style: textTheme.headlineSmall?.copyWith(
                          color: palette.onPrimary,
                        ),
                      ),
                      SizedBox(width: tokens.spaceXs),
                      Text(
                        '/km',
                        style: textTheme.labelMedium?.copyWith(
                          color: softOnPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: tokens.spaceSm),
              _DeltaBadge(percent: cost.monthOverMonthPercent),
            ],
          ),
          SizedBox(height: tokens.spaceSm),
          Container(
            padding: EdgeInsets.only(top: tokens.spaceXs),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: palette.onPrimary.withValues(alpha: 0.2),
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _BannerStat(
                    label: '本月花费',
                    value: formatYuanCompact(cost.monthCostCents),
                  ),
                ),
                Expanded(
                  child: _BannerStat(
                    label: '本月里程',
                    value: '${formatCount(cost.monthKm)} km',
                  ),
                ),
                Expanded(
                  child: _BannerStat(
                    label: '纯电成本',
                    value:
                        '${formatYuanPerKm(cost.electricityCostPerKmCents)}/km',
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

class _DeltaBadge extends StatelessWidget {
  const _DeltaBadge({required this.percent});

  final double percent;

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
        color: palette.primaryContainer,
        borderRadius: BorderRadius.circular(tokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.trending_down_rounded,
            size: 14,
            color: palette.onPrimaryContainer,
          ),
          SizedBox(width: tokens.spaceXs),
          Text(
            '较上月 ${formatSignedPercent(percent)}',
            style: textTheme.labelMedium?.copyWith(
              color: palette.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerStat extends StatelessWidget {
  const _BannerStat({required this.label, required this.value});

  final String label;
  final String value;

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
            color: palette.onPrimary.withValues(alpha: 0.8),
          ),
        ),
        SizedBox(height: tokens.spaceXs),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            maxLines: 1,
            style: textTheme.labelLarge?.copyWith(color: palette.onPrimary),
          ),
        ),
      ],
    );
  }
}

class _VehicleFooter extends StatelessWidget {
  const _VehicleFooter({required this.vehicle, required this.onSwitchVehicle});

  final VehicleStatus vehicle;
  final VoidCallback onSwitchVehicle;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final baseStyle = textTheme.bodyMedium?.copyWith(
      color: palette.onSurfaceVariant,
    );
    final strongStyle = baseStyle?.copyWith(
      color: palette.onSurface,
      fontWeight: FontWeight.w600,
    );
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spaceMd,
        vertical: tokens.spaceSm,
      ),
      decoration: BoxDecoration(
        color: palette.surfaceLowest.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(tokens.radiusMedium),
        border: Border.all(
          color: palette.outlineVariant.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                style: baseStyle,
                children: [
                  TextSpan(text: '${vehicle.name} · 保养剩余 '),
                  TextSpan(
                    text: '${vehicle.maintenanceDaysLeft}',
                    style: strongStyle,
                  ),
                  const TextSpan(text: ' 天 · '),
                  TextSpan(
                    text: '${vehicle.maintenanceKmLeft}',
                    style: strongStyle,
                  ),
                  const TextSpan(text: ' km'),
                ],
              ),
            ),
          ),
          SizedBox(width: tokens.spaceSm),
          SoftPillButton(label: '切换', onPressed: onSwitchVehicle),
        ],
      ),
    );
  }
}
