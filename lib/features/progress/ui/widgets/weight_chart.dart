import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/p70_card.dart';
import '../../state/progress_notifier.dart';

class WeightChartWidget extends StatelessWidget {
  final List<ChartPointData> points;
  final double targetWeightKg;

  const WeightChartWidget({
    super.key,
    required this.points,
    required this.targetWeightKg,
  });

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return const P70Card(
        height: 260,
        child: Center(
          child: Text(
            'No weight data recorded yet.\nLog your first weight to display progress chart.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    // Determine min/max Y for chart scaling
    double minY = targetWeightKg - 2.0;
    double maxY = targetWeightKg + 5.0;
    for (final p in points) {
      if (p.weightKg < minY) minY = p.weightKg - 1.0;
      if (p.weightKg > maxY) maxY = p.weightKg + 2.0;
    }

    final flPoints = <FlSpot>[];
    for (int i = 0; i < points.length; i++) {
      flPoints.add(FlSpot(i.toDouble(), points[i].weightKg));
    }

    return P70Card(
      padding: const EdgeInsets.fromLTRB(16, 24, 20, 16),
      child: SizedBox(
        height: 240,
        child: LineChart(
          LineChartData(
            minY: minY,
            maxY: maxY,
            minX: 0,
            maxX: (points.length - 1).toDouble().clamp(0, double.infinity),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: 2.0,
              getDrawingHorizontalLine: (value) => const FlLine(
                color: AppColors.chartGrid,
                strokeWidth: 1,
              ),
            ),
            titlesData: FlTitlesData(
              show: true,
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 40,
                  interval: 2.0,
                  getTitlesWidget: (value, meta) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Text(
                        '${value.toInt()}k',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.textTertiary,
                            ),
                      ),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: (points.length / 4).clamp(1, 10).toDouble(),
                  getTitlesWidget: (value, meta) {
                    final index = value.toInt();
                    if (index < 0 || index >= points.length) {
                      return const SizedBox.shrink();
                    }
                    final date = points[index].date;
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        DateFormat('M/d').format(date),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.textTertiary,
                            ),
                      ),
                    );
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            extraLinesData: ExtraLinesData(
              horizontalLines: [
                HorizontalLine(
                  y: targetWeightKg,
                  color: AppColors.warning,
                  strokeWidth: 1.5,
                  dashArray: [6, 4],
                  label: HorizontalLineLabel(
                    show: true,
                    alignment: Alignment.topRight,
                    padding: const EdgeInsets.only(right: 6, bottom: 2),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.warning,
                          fontWeight: FontWeight.w600,
                        ),
                    labelResolver: (_) => 'Goal ${targetWeightKg}kg',
                  ),
                ),
              ],
            ),
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => AppColors.surfaceElevated,
                tooltipBorder: const BorderSide(color: AppColors.surfaceBorder),
                getTooltipItems: (touchedSpots) {
                  return touchedSpots.map((spot) {
                    final index = spot.spotIndex;
                    final date = index < points.length ? points[index].date : DateTime.now();
                    return LineTooltipItem(
                      '${spot.y.toStringAsFixed(1)} kg\n',
                      Theme.of(context).textTheme.titleMedium!.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                      children: [
                        TextSpan(
                          text: DateFormat('MMM d').format(date),
                          style: Theme.of(context).textTheme.labelSmall!.copyWith(
                                color: AppColors.textSecondary,
                              ),
                        ),
                      ],
                    );
                  }).toList();
                },
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: flPoints,
                isCurved: true,
                curveSmoothness: 0.25,
                color: AppColors.chartLine,
                barWidth: 3,
                isStrokeCapRound: true,
                dotData: FlDotData(
                  show: points.length < 15, // Only show dots when not crowded
                  getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                    radius: 4,
                    color: AppColors.chartLine,
                    strokeWidth: 2,
                    strokeColor: AppColors.surface,
                  ),
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    colors: [
                      AppColors.chartLine.withValues(alpha:0.3),
                      AppColors.chartLine.withValues(alpha:0.0),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
