import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../domain/profile_models.dart';
import '../../domain/profile_presenter.dart';

/// 车主与纯电车辆身份卡：主色实心卡 + 三项累计数据。
class OwnerVehicleCard extends StatelessWidget {
  const OwnerVehicleCard({
    super.key,
    required this.owner,
    required this.onEdit,
  });

  final OwnerProfile owner;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final onPrimary = palette.onPrimary;
    return Container(
      padding: EdgeInsets.all(tokens.spaceLg),
      decoration: BoxDecoration(
        color: palette.primary,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
        boxShadow: tokens.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: onPrimary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: onPrimary.withValues(alpha: 0.25)),
                ),
                child: Icon(Icons.person_rounded, size: 20, color: onPrimary),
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
                            owner.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleLarge?.copyWith(
                              color: onPrimary,
                            ),
                          ),
                        ),
                        SizedBox(width: tokens.spaceSm),
                        _StreakBadge(days: owner.streakDays),
                      ],
                    ),
                    SizedBox(height: tokens.spaceXs),
                    Text(
                      formatVehicleSubtitle(owner),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        color: onPrimary.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: tokens.spaceSm),
              _EditProfileButton(onPressed: onEdit),
            ],
          ),
          SizedBox(height: tokens.spaceMd),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: tokens.spaceMd,
              vertical: tokens.spaceSm,
            ),
            decoration: BoxDecoration(
              color: onPrimary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(tokens.radiusMedium),
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _OwnerMetric(
                      label: '累计里程',
                      value: formatTotalKmLabel(owner.totalKm),
                    ),
                  ),
                  _MetricDivider(color: onPrimary.withValues(alpha: 0.2)),
                  Expanded(
                    child: _OwnerMetric(
                      label: '累计省钱',
                      value: formatSavedAmountLabel(owner.savedCents),
                    ),
                  ),
                  _MetricDivider(color: onPrimary.withValues(alpha: 0.2)),
                  Expanded(
                    child: _OwnerMetric(
                      label: '减碳排放',
                      value: formatCarbonLabel(owner.carbonReducedKg),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakBadge extends StatelessWidget {
  const _StreakBadge({required this.days});

  final int days;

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
      child: Text(
        formatStreakLabel(days),
        style: textTheme.labelMedium?.copyWith(color: palette.onPrimary),
      ),
    );
  }
}

class _EditProfileButton extends StatelessWidget {
  const _EditProfileButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = BorderRadius.circular(context.tokens.radiusPill);
    return Semantics(
      button: true,
      label: '编辑车辆档案',
      child: Material(
        color: palette.onPrimary.withValues(alpha: 0.15),
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(Icons.edit_rounded, size: 16, color: palette.onPrimary),
          ),
        ),
      ),
    );
  }
}

class _OwnerMetric extends StatelessWidget {
  const _OwnerMetric({required this.label, required this.value});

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
          child: Text(
            value,
            maxLines: 1,
            style: textTheme.titleMedium?.copyWith(color: palette.onPrimary),
          ),
        ),
      ],
    );
  }
}

class _MetricDivider extends StatelessWidget {
  const _MetricDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.tokens.spaceSm),
      child: SizedBox(width: 1, child: ColoredBox(color: color)),
    );
  }
}
