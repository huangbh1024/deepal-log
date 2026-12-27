import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/profile_models.dart';
import '../../domain/profile_presenter.dart';

/// 车辆标定与数据管理：三条可点击的设置项。
class VehicleManagementCard extends StatelessWidget {
  const VehicleManagementCard({
    super.key,
    required this.items,
    required this.calibration,
    required this.ocrAutoClassify,
    required this.onTapItem,
  });

  final List<ManagementItem> items;
  final VehicleCalibration calibration;
  final bool ocrAutoClassify;
  final ValueChanged<ManagementItem> onTapItem;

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
          Text('车辆标定与数据管理', style: textTheme.titleMedium),
          SizedBox(height: tokens.spaceSm),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                color: palette.outlineVariant.withValues(alpha: 0.25),
              ),
            _ManagementRow(
              item: items[i],
              subtitle: _subtitleFor(items[i]),
              ocrAutoClassify: ocrAutoClassify,
              onTap: () => onTapItem(items[i]),
            ),
          ],
        ],
      ),
    );
  }

  String _subtitleFor(ManagementItem item) =>
      item.kind == ManagementItemKind.calibration
      ? formatCalibrationSubtitle(calibration)
      : item.subtitle;
}

class _ManagementRow extends StatelessWidget {
  const _ManagementRow({
    required this.item,
    required this.subtitle,
    required this.ocrAutoClassify,
    required this.onTap,
  });

  final ManagementItem item;
  final String subtitle;
  final bool ocrAutoClassify;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final (icon, color, iconBackground) = _iconStyle(palette, item.kind);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(tokens.radiusMedium),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.spaceXs,
          vertical: tokens.spaceSm,
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: iconBackground,
                borderRadius: BorderRadius.circular(tokens.radiusMedium),
              ),
              child: Icon(icon, size: 16, color: color),
            ),
            SizedBox(width: tokens.spaceSm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyLarge?.copyWith(
                      color: palette.onSurface,
                    ),
                  ),
                  SizedBox(height: tokens.spaceXs / 2),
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
            if (item.kind == ManagementItemKind.ocrClassify)
              _OcrBadge(enabled: ocrAutoClassify)
            else
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: palette.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }

  (IconData, Color, Color) _iconStyle(
    AppPalette palette,
    ManagementItemKind kind,
  ) => switch (kind) {
    ManagementItemKind.calibration => (
      Icons.battery_charging_full_rounded,
      palette.primary,
      palette.primarySoft,
    ),
    ManagementItemKind.ocrClassify => (
      Icons.document_scanner_rounded,
      palette.secondary,
      palette.secondarySoft,
    ),
    ManagementItemKind.backup => (
      Icons.download_rounded,
      palette.tertiary,
      palette.tertiarySoft,
    ),
  };
}

class _OcrBadge extends StatelessWidget {
  const _OcrBadge({required this.enabled});

  final bool enabled;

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
        color: enabled ? palette.secondarySoft : palette.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(tokens.radiusPill),
      ),
      child: Text(
        formatOcrBadge(enabled),
        style: textTheme.labelMedium?.copyWith(
          color: enabled ? palette.secondary : palette.onSurfaceVariant,
        ),
      ),
    );
  }
}
