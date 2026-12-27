import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';

/// 常用工具：行程回顾 / 续航达成率 双入口。
class QuickToolsSection extends StatelessWidget {
  const QuickToolsSection({
    super.key,
    required this.onOpenTimeline,
    required this.onOpenRangeRate,
  });

  final VoidCallback onOpenTimeline;
  final VoidCallback onOpenRangeRate;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _ToolCard(
              title: '行程回顾',
              subtitle: '行程时间轴',
              icon: Icons.location_on_rounded,
              color: palette.primary,
              iconBackground: palette.primarySoft,
              onTap: onOpenTimeline,
            ),
          ),
          SizedBox(width: tokens.spaceSm),
          Expanded(
            child: _ToolCard(
              title: '续航达成率',
              subtitle: '达成率统计',
              icon: Icons.speed_rounded,
              color: palette.secondary,
              iconBackground: palette.secondarySoft.withValues(alpha: 0.6),
              onTap: onOpenRangeRate,
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolCard extends StatelessWidget {
  const _ToolCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.iconBackground,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color iconBackground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(tokens.radiusCard);
    return InkWell(
      onTap: onTap,
      borderRadius: radius,
      child: AppCard(
        padding: EdgeInsets.all(tokens.spaceMd),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelLarge?.copyWith(color: color),
                  ),
                  SizedBox(height: tokens.spaceXs),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      color: palette.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: tokens.spaceSm),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(tokens.radiusMedium),
              ),
              child: Icon(icon, size: 16, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
