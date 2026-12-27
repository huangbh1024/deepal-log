import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../core/format/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/energy_models.dart';
import '../../domain/energy_presenter.dart';

/// 花费趋势卡：总额 / 环比 + 周期切换 + 双折线趋势图。
class TrendCard extends StatefulWidget {
  const TrendCard({super.key, required this.periods});

  final List<TrendPeriod> periods;

  @override
  State<TrendCard> createState() => _TrendCardState();
}

class _TrendCardState extends State<TrendCard> {
  late TrendRange _range;

  @override
  void initState() {
    super.initState();
    _range = widget.periods.isEmpty
        ? TrendRange.thirtyDays
        : initialTrendRange(widget.periods);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.periods.isEmpty) {
      return const SizedBox.shrink();
    }
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final period =
        trendPeriodFor(widget.periods, _range) ?? widget.periods.first;
    final saved = period.savedVsPreviousCents;
    final deltaColor = saved >= 0 ? palette.secondary : palette.error;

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
                    Text(
                      '花费趋势',
                      style: textTheme.labelLarge?.copyWith(
                        color: palette.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(height: tokens.spaceXs),
                    Text(
                      formatYuanCompact(period.totalCents),
                      style: textTheme.headlineSmall,
                    ),
                    SizedBox(height: tokens.spaceXs),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          saved >= 0
                              ? Icons.arrow_drop_down_rounded
                              : Icons.arrow_drop_up_rounded,
                          size: 16,
                          color: deltaColor,
                        ),
                        Flexible(
                          child: Text(
                            trendDeltaLabel(saved),
                            style: textTheme.labelMedium?.copyWith(
                              color: deltaColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: tokens.spaceSm),
              Padding(
                padding: EdgeInsets.only(top: tokens.spaceXs),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _LegendDot(label: '能源', color: palette.secondary),
                    SizedBox(width: tokens.spaceMd),
                    _LegendDot(label: '其他开销', color: palette.chartOther),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.spaceMd),
          _PeriodTabs(
            periods: widget.periods,
            selected: _range,
            onSelected: (range) => setState(() => _range = range),
          ),
          SizedBox(height: tokens.spaceMd),
          Padding(
            padding: EdgeInsets.only(top: tokens.spaceXs),
            child: const EnergyTrendChart(),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: tokens.spaceXs),
        Text(
          label,
          style: textTheme.labelMedium?.copyWith(
            color: palette.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _PeriodTabs extends StatelessWidget {
  const _PeriodTabs({
    required this.periods,
    required this.selected,
    required this.onSelected,
  });

  final List<TrendPeriod> periods;
  final TrendRange selected;
  final ValueChanged<TrendRange> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final radius = BorderRadius.circular(tokens.radiusPill);
    return Container(
      padding: EdgeInsets.all(tokens.spaceXs),
      decoration: BoxDecoration(
        color: palette.surfaceContainerLow,
        borderRadius: radius,
      ),
      child: Row(
        children: [
          for (final period in periods)
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 1),
                child: _PeriodTab(
                  label: period.range.label,
                  selected: period.range == selected,
                  onTap: () => onSelected(period.range),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PeriodTab extends StatelessWidget {
  const _PeriodTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tokens = context.tokens;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(tokens.radiusPill);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: tokens.spaceXs),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? palette.surfaceLowest : Colors.transparent,
            borderRadius: radius,
            boxShadow: selected ? tokens.cardShadow : null,
          ),
          child: Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: selected ? palette.onSurface : palette.onSurfaceVariant,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

/// 双折线趋势图，坐标与曲线取自设计稿的 SVG（viewBox 320×132）。
class EnergyTrendChart extends StatelessWidget {
  const EnergyTrendChart({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      image: true,
      label: '30天能源与其他开销趋势折线图',
      child: AspectRatio(
        aspectRatio: 320 / 132,
        child: CustomPaint(
          key: const ValueKey('energy-trend-chart'),
          painter: _TrendChartPainter(
            gridColor: palette.outlineVariant.withValues(alpha: 0.4),
            labelColor: palette.onSurfaceVariant,
            energyColor: palette.secondary,
            otherColor: palette.chartOther,
          ),
        ),
      ),
    );
  }
}

class _TrendChartPainter extends CustomPainter {
  _TrendChartPainter({
    required this.gridColor,
    required this.labelColor,
    required this.energyColor,
    required this.otherColor,
  });

  final Color gridColor;
  final Color labelColor;
  final Color energyColor;
  final Color otherColor;

  static const _gridYs = [14.0, 44.0, 74.0, 104.0];

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 320;
    canvas.save();
    canvas.scale(scale, scale);

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    for (final y in _gridYs) {
      _drawDashedLine(canvas, Offset(34, y), Offset(312, y), gridPaint);
    }

    _paintLabel(canvas, '¥600', 0, 17);
    _paintLabel(canvas, '¥400', 0, 47);
    _paintLabel(canvas, '¥200', 0, 77);
    _paintLabel(canvas, '¥0', 8, 107);

    const xLabels = <(String, double)>[
      ('6/1', 38),
      ('6/5', 83),
      ('6/10', 128),
      ('6/15', 173),
      ('6/20', 218),
      ('6/25', 263),
      ('6/30', 306),
    ];
    for (final (label, x) in xLabels) {
      _paintLabel(canvas, label, x, 124, centered: true);
    }

    final otherArea = Path()
      ..moveTo(38, 92)
      ..cubicTo(72, 92, 102, 98, 130, 90)
      ..cubicTo(154, 82, 168, 20, 188, 20)
      ..cubicTo(208, 20, 218, 82, 244, 86)
      ..cubicTo(270, 90, 290, 82, 308, 96)
      ..lineTo(308, 104)
      ..lineTo(38, 104)
      ..close();
    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          otherColor.withValues(alpha: 0.22),
          otherColor.withValues(alpha: 0.02),
        ],
      ).createShader(const Rect.fromLTWH(38, 20, 270, 84));
    canvas.drawPath(otherArea, areaPaint);

    final otherLine = Path()
      ..moveTo(38, 92)
      ..cubicTo(72, 92, 102, 98, 130, 90)
      ..cubicTo(154, 82, 168, 20, 188, 20)
      ..cubicTo(208, 20, 218, 82, 244, 86)
      ..cubicTo(270, 90, 290, 82, 308, 96);
    canvas.drawPath(
      otherLine,
      Paint()
        ..color = otherColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final energyLine = Path()
      ..moveTo(38, 99)
      ..cubicTo(95, 99, 145, 98, 195, 95)
      ..cubicTo(245, 93, 280, 94, 308, 98);
    canvas.drawPath(
      energyLine,
      Paint()
        ..color = energyColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  void _paintLabel(
    Canvas canvas,
    String text,
    double x,
    double baselineY, {
    bool centered = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: labelColor,
          fontSize: 10,
          fontWeight: FontWeight.w500,
          fontFamily: 'monospace',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final baseline = painter.computeDistanceToActualBaseline(
      TextBaseline.alphabetic,
    );
    final dx = centered ? x - painter.width / 2 : x;
    painter.paint(canvas, Offset(dx, baselineY - baseline));
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint, {
    double dash = 3,
    double gap = 3,
  }) {
    final delta = end - start;
    final total = delta.distance;
    if (total <= 0) {
      return;
    }
    final direction = delta / total;
    var distance = 0.0;
    while (distance < total) {
      final segmentEnd = math.min(distance + dash, total);
      canvas.drawLine(
        start + direction * distance,
        start + direction * segmentEnd,
        paint,
      );
      distance = segmentEnd + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _TrendChartPainter oldDelegate) =>
      oldDelegate.gridColor != gridColor ||
      oldDelegate.labelColor != labelColor ||
      oldDelegate.energyColor != energyColor ||
      oldDelegate.otherColor != otherColor;
}
