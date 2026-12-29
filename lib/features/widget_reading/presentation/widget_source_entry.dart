import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import 'widget_source_page.dart';

/// 「我的」页的车况数据源入口：进入小组件读取页。
class WidgetSourceEntryCard extends StatelessWidget {
  const WidgetSourceEntryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spaceLg,
        vertical: tokens.spaceSm,
      ),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const WidgetSourcePage()),
        ),
        borderRadius: BorderRadius.circular(tokens.radiusMedium),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: tokens.spaceSm),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: palette.primarySoft,
                  borderRadius: BorderRadius.circular(tokens.radiusMedium),
                ),
                child: Icon(
                  Icons.widgets_rounded,
                  size: 16,
                  color: palette.primary,
                ),
              ),
              SizedBox(width: tokens.spaceSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '车况数据源',
                      style: textTheme.bodyLarge?.copyWith(
                        color: palette.onSurface,
                      ),
                    ),
                    SizedBox(height: tokens.spaceXs / 2),
                    Text(
                      '读取深蓝官方桌面小组件（下载配置）',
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
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: palette.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
