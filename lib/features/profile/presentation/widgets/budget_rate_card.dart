import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/profile_models.dart';
import '../../domain/profile_presenter.dart';

/// 月度电费预算与峰谷电价卡：预算进度 + 两档电价 + 两个提醒开关。
class BudgetRateCard extends StatelessWidget {
  const BudgetRateCard({
    super.key,
    required this.budget,
    required this.rates,
    required this.preferences,
    required this.onToggle,
  });

  final MonthlyBudget budget;
  final List<ElectricityRate> rates;
  final ProfilePreferences preferences;
  final ValueChanged<ProfileSwitch> onToggle;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final usage = budgetUsagePercent(budget);
    return AppCard(
      padding: EdgeInsets.all(tokens.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('月度电费预算与电价', style: textTheme.titleMedium),
                    SizedBox(height: tokens.spaceXs),
                    Text(
                      formatBudgetSummary(budget),
                      style: textTheme.bodyMedium?.copyWith(
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: tokens.spaceSm),
              _UsageBadge(label: formatBudgetUsage(usage)),
            ],
          ),
          SizedBox(height: tokens.spaceMd),
          ClipRRect(
            borderRadius: BorderRadius.circular(tokens.radiusPill),
            child: SizedBox(
              height: 10,
              child: ColoredBox(
                color: palette.surfaceContainerLow,
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: budgetProgress(budget),
                  child: ColoredBox(
                    color: palette.primary,
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: tokens.spaceMd),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < rates.length; i++) ...[
                  if (i > 0) SizedBox(width: tokens.spaceSm),
                  Expanded(child: _RateTile(rate: rates[i])),
                ],
              ],
            ),
          ),
          SizedBox(height: tokens.spaceMd),
          Container(
            padding: EdgeInsets.only(top: tokens.spaceXs),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: palette.outlineVariant.withValues(alpha: 0.3),
                ),
              ),
            ),
            child: Column(
              children: [
                _SwitchRow(
                  switchKey: const ValueKey('profile-switch-valley'),
                  icon: Icons.bolt_rounded,
                  iconColor: palette.primary,
                  label: '家充谷电时段自动识别',
                  value: preferences.autoValleyRecognition,
                  onChanged: (_) =>
                      onToggle(ProfileSwitch.autoValleyRecognition),
                ),
                SizedBox(height: tokens.spaceSm),
                _SwitchRow(
                  switchKey: const ValueKey('profile-switch-alert'),
                  icon: Icons.notifications_active_rounded,
                  iconColor: palette.tertiary,
                  label: '超充高电价异常提醒',
                  value: preferences.highPriceAlert,
                  onChanged: (_) => onToggle(ProfileSwitch.highPriceAlert),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UsageBadge extends StatelessWidget {
  const _UsageBadge({required this.label});

  final String label;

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
        color: palette.primarySoft,
        borderRadius: BorderRadius.circular(tokens.radiusPill),
      ),
      child: Text(
        label,
        style: textTheme.labelMedium?.copyWith(color: palette.primary),
      ),
    );
  }
}

class _RateTile extends StatelessWidget {
  const _RateTile({required this.rate});

  final ElectricityRate rate;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final highlighted = rate.kind == ElectricityRateKind.valley;
    final accent = highlighted ? palette.primary : palette.onSurfaceVariant;
    return Container(
      padding: EdgeInsets.all(tokens.spaceMd),
      decoration: BoxDecoration(
        color: highlighted
            ? palette.primarySoftStrong.withValues(alpha: 0.7)
            : palette.surfaceContainerLow,
        borderRadius: BorderRadius.circular(tokens.radiusLarge),
        border: Border.all(
          color: highlighted
              ? palette.primarySoftStrong
              : palette.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  rate.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium?.copyWith(color: accent),
                ),
              ),
              SizedBox(width: tokens.spaceXs),
              Icon(
                highlighted
                    ? Icons.nights_stay_rounded
                    : Icons.wb_sunny_rounded,
                size: 14,
                color: accent,
              ),
            ],
          ),
          SizedBox(height: tokens.spaceXs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: formatRateValue(rate.priceCentsPerKwh),
                    style: textTheme.titleMedium?.copyWith(
                      color: palette.onSurface,
                    ),
                  ),
                  TextSpan(
                    text: ' / 度',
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
            rate.windowLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyMedium?.copyWith(
              color: palette.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.switchKey,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final Key switchKey;
  final IconData icon;
  final Color iconColor;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Icon(icon, size: 16, color: iconColor),
        SizedBox(width: tokens.spaceSm),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyLarge?.copyWith(color: palette.onSurface),
          ),
        ),
        SizedBox(width: tokens.spaceSm),
        _ProfileSwitch(
          key: switchKey,
          label: label,
          value: value,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

/// 设计稿的开关：宽 44 / 高 24，圆形滑块 20，开启时主色轨道。
class _ProfileSwitch extends StatelessWidget {
  const _ProfileSwitch({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final radius = BorderRadius.circular(tokens.radiusPill);
    return Semantics(
      button: true,
      toggled: value,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          width: 44,
          height: 24,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: value ? palette.primary : palette.outlineVariant,
            borderRadius: radius,
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOut,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: value ? palette.onPrimary : palette.surfaceLowest,
                shape: BoxShape.circle,
                boxShadow: tokens.cardShadow,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
