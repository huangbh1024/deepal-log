import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_tokens.dart';
import 'soft_pill_button.dart';

/// 顶部栏：标题 + 车辆状态胶囊 + 主动作按钮 + 通知入口。
///
/// 固定在页面顶部，背后用模糊玻璃承接滚动内容，对应设计稿的 sticky header。
/// 能耗首页与账单页共用同一版式，仅主动作的文案 / 图标不同。
class AppTopHeader extends StatelessWidget {
  const AppTopHeader({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.actionIcon,
    required this.onAction,
    required this.unreadCount,
    required this.onNotifications,
    this.statusLabel,
  });

  final String title;

  /// 车辆状态文案，例如「纯电 · 在线」；数据未加载时为 null。
  final String? statusLabel;
  final String actionLabel;
  final IconData actionIcon;
  final VoidCallback onAction;
  final int unreadCount;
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
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.headlineSmall,
                        ),
                      ),
                      if (statusLabel != null) ...[
                        SizedBox(width: tokens.spaceSm),
                        Flexible(child: _StatusBadge(label: statusLabel!)),
                      ],
                    ],
                  ),
                ),
                SoftPillButton(
                  label: actionLabel,
                  icon: actionIcon,
                  onPressed: onAction,
                ),
                SizedBox(width: tokens.spaceSm),
                _NotificationButton(
                  count: unreadCount,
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
