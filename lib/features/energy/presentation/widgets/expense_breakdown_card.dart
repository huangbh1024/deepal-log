import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/format/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/energy_models.dart';
import '../../domain/energy_presenter.dart';

/// 开销构成卡：环形图 + 分类金额 / 占比列表。
class ExpenseBreakdownCard extends StatelessWidget {
  const ExpenseBreakdownCard({super.key, required this.breakdown});

  final ExpenseBreakdown breakdown;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final percents = expensePercents(breakdown);
    final slices = <({double fraction, Color color})>[
      for (final item in breakdown.items)
        (
          fraction: expenseFraction(item, breakdown.totalCents),
          color: _categoryColor(palette, item.category),
        ),
    ];

    return AppCard(
      padding: EdgeInsets.all(tokens.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('开销构成', style: textTheme.titleMedium)),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: tokens.spaceSm,
                  vertical: tokens.spaceXs,
                ),
                decoration: BoxDecoration(
                  color: palette.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(tokens.radiusPill),
                ),
                child: Text(
                  '本月 · ${breakdown.items.length} 笔',
                  style: textTheme.labelMedium?.copyWith(
                    color: palette.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.spaceMd),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 112,
                height: 112,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      key: const ValueKey('expense-donut'),
                      size: const Size.square(112),
                      painter: _DonutPainter(
                        slices: slices,
                        trackColor: palette.surfaceContainerHigh,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '合计',
                          style: textTheme.labelMedium?.copyWith(
                            color: palette.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          formatYuanCompact(breakdown.totalCents),
                          style: textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: tokens.spaceMd),
              Expanded(
                child: Column(
                  children: [
                    for (var i = 0; i < breakdown.items.length; i++) ...[
                      if (i > 0) SizedBox(height: tokens.spaceXs),
                      _ExpenseLegendRow(
                        item: breakdown.items[i],
                        percent: percents[i],
                        color: slices[i].color,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Color _categoryColor(AppPalette palette, ExpenseCategory category) =>
    switch (category) {
      ExpenseCategory.charging => palette.secondary,
      ExpenseCategory.maintenance => palette.tertiary,
      ExpenseCategory.parking => palette.primaryContainer,
      ExpenseCategory.toll => palette.primary,
      ExpenseCategory.carWash => palette.error,
      ExpenseCategory.other => palette.outline,
    };

class _ExpenseLegendRow extends StatelessWidget {
  const _ExpenseLegendRow({
    required this.item,
    required this.percent,
    required this.color,
  });

  final ExpenseItem item;
  final int percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final baseStyle = textTheme.bodyMedium?.copyWith(color: palette.onSurface);
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: tokens.spaceXs),
        Expanded(
          child: Text(
            item.category.label,
            style: baseStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text.rich(
          TextSpan(
            style: baseStyle,
            children: [
              TextSpan(text: formatYuanCompact(item.amountCents)),
              TextSpan(
                text: ' $percent%',
                style: textTheme.bodyMedium?.copyWith(
                  color: palette.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({required this.slices, required this.trackColor});

  final List<({double fraction, Color color})> slices;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 120;
    canvas.save();
    canvas.scale(scale, scale);

    const center = Offset(60, 60);
    const radius = 44.0;
    const strokeWidth = 14.0;
    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, track);

    final total = slices.fold<double>(0, (sum, slice) => sum + slice.fraction);
    if (total <= 0) {
      canvas.restore();
      return;
    }

    final rect = Rect.fromCircle(center: center, radius: radius);
    var start = -math.pi / 2;
    for (final slice in slices) {
      if (slice.fraction <= 0) {
        continue;
      }
      final sweep = slice.fraction / total * 2 * math.pi;
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        Paint()
          ..color = slice.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth,
      );
      start += sweep;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) {
    if (oldDelegate.trackColor != trackColor ||
        oldDelegate.slices.length != slices.length) {
      return true;
    }
    for (var i = 0; i < slices.length; i++) {
      if (oldDelegate.slices[i].color != slices[i].color ||
          oldDelegate.slices[i].fraction != slices[i].fraction) {
        return true;
      }
    }
    return false;
  }
}
