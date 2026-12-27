import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../domain/energy_models.dart';
import 'soft_pill_button.dart';

/// 顶部栏：标题 + 车辆在线状态 + 记能耗 / 通知入口。
///
/// 固定在页面顶部，背后用模糊玻璃承接滚动内容，对应设计稿的 sticky header。
class EnergyHeader extends StatelessWidget {
  const EnergyHeader({
    super.key,
    required this.onRecord,
    required this.onNotifications,
    this.vehicle,
  });

  final VehicleStatus? vehicle;
  final VoidCallback onRecord;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: ColoredBox(
          color: palette.surface.withValues(alpha: 0.78),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              tokens.pagePadding,
              tokens.spaceLg,
              tokens.pagePadding,
              tokens.spaceSm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          '智行能耗',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.headlineSmall,
                        ),
                      ),
                      if (vehicle != null) ...[
                        SizedBox(width: tokens.spaceSm),
                        Flexible(
                          child: _StatusBadge(label: vehicle!.statusLabel),
                        ),
                      ],
                    ],
                  ),
                ),
                SoftPillButton(
                  label: '记能耗',
                  icon: Icons.add_circle_outline_rounded,
                  onPressed: onRecord,
                ),
                SizedBox(width: tokens.spaceSm),
                _NotificationButton(
                  count: vehicle?.unreadNotifications ?? 0,
                  onPressed: onNotifications,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label});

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
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: palette.secondary,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: tokens.spaceXs),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelMedium?.copyWith(color: palette.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton({required this.count, required this.onPressed});

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final badgeLabel = count > 99 ? '99+' : '$count';
    return SizedBox(
      width: 36,
      height: 36,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Material(
              color: palette.surfaceLowest.withValues(alpha: 0.9),
              shape: CircleBorder(
                side: BorderSide(
                  color: palette.outlineVariant.withValues(alpha: 0.4),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                customBorder: const CircleBorder(),
                child: Icon(
                  Icons.notifications_none_rounded,
                  size: 16,
                  color: palette.onSurface,
                ),
              ),
            ),
          ),
          if (count > 0)
            Positioned(
              top: -4,
              right: -4,
              child: Container(
                height: 20,
                constraints: const BoxConstraints(minWidth: 20),
                padding: EdgeInsets.symmetric(horizontal: tokens.spaceXs),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.error,
                  borderRadius: BorderRadius.circular(tokens.radiusPill),
                ),
                child: Text(
                  badgeLabel,
                  style: textTheme.labelSmall?.copyWith(
                    color: palette.onError,
                    height: 1,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
