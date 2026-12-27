import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/format/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/stats_models.dart';
import '../../domain/stats_presenter.dart';

/// 柱区总高、柱高上下限：取自设计稿 h-32（128）容器里 52% / 78% 的柱高。
const double _chartHeight = 128;
const double _minBarHeight = 64;
const double _maxBarHeight = 96;

/// 每日电耗波动卡：标题 + 官标参考线说明 + 最低值徽标 + 7 根柱子。
class DailyConsumptionCard extends StatelessWidget {
  const DailyConsumptionCard({
    super.key,
    required this.points,
    required this.referenceKwhPer100Km,
  });

  final List<DailyConsumptionPoint> points;
  final double referenceKwhPer100Km;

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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('每日电耗波动', style: textTheme.titleMedium),
                    SizedBox(height: tokens.spaceXs),
                    Text(
                      formatReferenceHint(referenceKwhPer100Km),
                      style: textTheme.bodyMedium?.copyWith(
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (points.isNotEmpty) ...[
                SizedBox(width: tokens.spaceSm),
                _MinConsumptionBadge(points: points),
              ],
            ],
          ),
          SizedBox(height: tokens.spaceMd),
          if (points.isNotEmpty)
            ConsumptionBarChart(
              points: points,
              referenceKwhPer100Km: referenceKwhPer100Km,
            ),
        ],
      ),
    );
  }
}

class _MinConsumptionBadge extends StatelessWidget {
  const _MinConsumptionBadge({required this.points});

  final List<DailyConsumptionPoint> points;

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
        formatMinConsumptionBadge(points),
        style: textTheme.labelMedium?.copyWith(color: palette.primary),
      ),
    );
  }
}

/// 每日电耗柱状图：柱高按周期内最低 / 最高电耗线性映射，虚线为官标参考值。
class ConsumptionBarChart extends StatelessWidget {
  const ConsumptionBarChart({
    super.key,
    required this.points,
    required this.referenceKwhPer100Km,
  });

  final List<DailyConsumptionPoint> points;
  final double referenceKwhPer100Km;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final tones = [
      for (final point in points)
        dailyBarTone(
          point: point,
          points: points,
          referenceKwhPer100Km: referenceKwhPer100Km,
        ),
    ];
    final fractions = [
      for (final point in points)
        consumptionFraction(point.kwhPer100Km, points),
    ];
    final referenceTop =
        _chartHeight -
        _barHeight(consumptionFraction(referenceKwhPer100Km, points));
    return Semantics(
      image: true,
      label:
          '每日电耗柱状图，${formatReferenceHint(referenceKwhPer100Km)}，'
          '${formatMinConsumptionBadge(points)}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: _chartHeight,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: referenceTop,
                  child: _DashedLine(
                    color: palette.primary.withValues(alpha: 0.4),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < points.length; i++)
                      Expanded(
                        child: _Bar(
                          point: points[i],
                          tone: tones[i],
                          fraction: fractions[i],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: tokens.spaceXs),
          Row(
            children: [
              for (var i = 0; i < points.length; i++)
                Expanded(
                  child: Center(
                    child: _DayLabel(label: points[i].label, tone: tones[i]),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

double _barHeight(double fraction) =>
    _minBarHeight + (_maxBarHeight - _minBarHeight) * fraction;

class _Bar extends StatelessWidget {
  const _Bar({required this.point, required this.tone, required this.fraction});

  final DailyConsumptionPoint point;
  final DailyBarTone tone;

  /// 归一化柱高：0 表示周期内最低，1 表示最高。
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final barColor = switch (tone) {
      DailyBarTone.best => palette.primary,
      DailyBarTone.above => palette.tertiarySoft,
      DailyBarTone.normal => palette.primarySoftStrong,
    };
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            formatOneDecimal(point.kwhPer100Km),
            style: textTheme.labelMedium?.copyWith(
              color: _toneColor(palette, tone),
              fontWeight: tone == DailyBarTone.best
                  ? FontWeight.w600
                  : FontWeight.w500,
            ),
          ),
        ),
        SizedBox(height: tokens.spaceXs),
        Container(
          height: _barHeight(fraction),
          width: 24,
          decoration: BoxDecoration(
            color: barColor,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(tokens.radiusMedium),
            ),
          ),
        ),
      ],
    );
  }
}

class _DayLabel extends StatelessWidget {
  const _DayLabel({required this.label, required this.tone});

  final String label;
  final DailyBarTone tone;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    return Text(
      label,
      style: textTheme.labelMedium?.copyWith(
        color: _toneColor(palette, tone),
        fontWeight: tone == DailyBarTone.best
            ? FontWeight.w600
            : FontWeight.w500,
      ),
    );
  }
}

Color _toneColor(AppPalette palette, DailyBarTone tone) => switch (tone) {
  DailyBarTone.best => palette.primary,
  DailyBarTone.above => palette.tertiary,
  DailyBarTone.normal => palette.onSurfaceVariant,
};

class _DashedLine extends StatelessWidget {
  const _DashedLine({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1,
      width: double.infinity,
      child: CustomPaint(painter: _DashedLinePainter(color: color)),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color});

  final Color color;

  static const _dash = 4.0;
  static const _gap = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    var x = 0.0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, 0.5),
        Offset(math.min(x + _dash, size.width), 0.5),
        paint,
      );
      x += _dash + _gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
