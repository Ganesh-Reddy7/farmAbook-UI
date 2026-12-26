import 'dart:math';

import 'package:farmabook/core/l10n/texts.dart';
import 'package:farmabook/core/utils/formatters.dart';
import 'package:farmabook/core/widgets/form_widgets.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/mandi_price.dart';

/// The average price per day as one line. The support price is a dashed line
/// when it is near enough to be read together.
class PriceTrendChart extends StatelessWidget {
  const PriceTrendChart({super.key, required this.days, this.msp});

  /// At least two, oldest first.
  final List<DayPrice> days;
  final double? msp;

  /// Days since the first one, so that days without a market leave room.
  double _x(DateTime date) => date.difference(days.first.date).inHours / 24;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    final prices = days.map((d) => d.average);
    var (low, high) = (prices.reduce(min), prices.reduce(max));
    final support =
        msp != null && msp! > low * 0.8 && msp! < high * 1.2 ? msp : null;
    if (support != null) (low, high) = (min(low, support), max(high, support));
    final step = _niceStep((high - low) / 3, high);
    final bottom = max(0.0, (low / step).floor() * step);
    final top = ((high / step).floor() + 1) * step;
    final last = max(1.0, _x(days.last.date));
    final small = TextStyle(fontSize: 11, color: colors.secondaryText);

    return Semantics(
      label: '${context.texts.mandiTrend}: '
          '${formatDate(days.first.date)} ${formatMoney(days.first.average)}, '
          '${formatDate(days.last.date)} ${formatMoney(days.last.average)}',
      child: ExcludeSemantics(
        child: SizedBox(
          height: 200,
          child: LineChart(LineChartData(
            minX: 0,
            maxX: last,
            minY: bottom,
            maxY: top,
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              drawVerticalLine: false,
              horizontalInterval: step,
              getDrawingHorizontalLine: (_) => FlLine(
                  color: colors.border.withValues(alpha: 0.35), strokeWidth: 1),
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 52,
                  interval: step,
                  getTitlesWidget: (value, _) =>
                      Text(formatMoney(value), style: small),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 24,
                  interval: last,
                  getTitlesWidget: (value, meta) => SideTitleWidget(
                    axisSide: meta.axisSide,
                    fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                    child: Text(
                        formatDate(
                            days.first.date.add(Duration(days: value.round()))),
                        style: small),
                  ),
                ),
              ),
            ),
            extraLinesData: ExtraLinesData(horizontalLines: [
              if (support != null)
                HorizontalLine(
                  y: support,
                  color: colors.secondaryText,
                  strokeWidth: 1,
                  dashArray: [5, 4],
                  label: HorizontalLineLabel(
                    show: true,
                    alignment: Alignment.topRight,
                    style: small,
                    labelResolver: (_) => 'MSP',
                  ),
                ),
            ]),
            lineTouchData: LineTouchData(
              touchSpotThreshold: 40,
              touchTooltipData: LineTouchTooltipData(
                fitInsideHorizontally: true,
                fitInsideVertically: true,
                getTooltipColor: (_) => colors.card,
                tooltipBorder: BorderSide(color: colors.border),
                getTooltipItems: (spots) => [
                  for (final spot in spots)
                    LineTooltipItem(
                      formatMoney(spot.y),
                      TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: colors.primaryText),
                      children: [
                        TextSpan(
                            text: '\n${formatDate(days[spot.spotIndex].date)}',
                            style: small)
                      ],
                    ),
                ],
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: [for (final d in days) FlSpot(_x(d.date), d.average)],
                color: colors.accent,
                barWidth: 2.5,
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      colors.accent.withValues(alpha: 0.28),
                      colors.accent.withValues(alpha: 0),
                    ],
                  ),
                ),
                isStrokeCapRound: true,
                dotData: FlDotData(
                  // Only the newest price, unless there are few
                  checkToShowDot: (spot, _) =>
                      days.length <= 8 || spot.x == _x(days.last.date),
                  getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                      radius: 4,
                      color: colors.accent,
                      strokeWidth: 2,
                      strokeColor: colors.card),
                ),
              ),
            ],
          )),
        ),
      ),
    );
  }

  /// 1, 2 or 5 times a power of ten, so that the axis has round numbers.
  static double _niceStep(double raw, double high) {
    final value = max(raw, max(high * 0.01, 1));
    final power = pow(10, (log(value) / ln10).floor()).toDouble();
    final part = value / power;
    return power *
        (part <= 1
            ? 1
            : part <= 2
                ? 2
                : part <= 5
                    ? 5
                    : 10);
  }
}
