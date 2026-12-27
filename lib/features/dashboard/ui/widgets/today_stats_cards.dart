import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';

class TodayStatsCards extends StatelessWidget {
  final double bmi;
  final String healthyRangeFormatted;
  final int streak;
  final double consistency;
  final double? weeklyAvgLossKg;
  final double? currentWeightKg;
  final double? trend7DaysKg;
  final List<double> recentWeights;

  const TodayStatsCards({
    super.key,
    required this.bmi,
    required this.healthyRangeFormatted,
    required this.streak,
    required this.consistency,
    this.weeklyAvgLossKg,
    this.currentWeightKg,
    this.trend7DaysKg,
    this.recentWeights = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 1. Current Weight & Trend 7 Days 2-Column Cards
        Row(
          children: [
            // Card 1: CURRENT WEIGHT
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: AppColors.getBorder(context), width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CURRENT WEIGHT',
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        color: AppColors.getTextSecondary(context),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      currentWeightKg != null
                          ? '${currentWeightKg!.toStringAsFixed(1)} kg'
                          : '-- kg',
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF161922),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            LucideIcons.arrowDownRight,
                            size: 12,
                            color: AppColors.accent,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            currentWeightKg != null && trend7DaysKg != null
                                ? '${(currentWeightKg! - trend7DaysKg!).abs().toStringAsFixed(1)} kg vs 7d avg'
                                : 'Active trend tracking',
                            style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Sparkline illustration
                    CustomPaint(
                      size: const Size(double.infinity, 32),
                      painter: _SparklinePainter(weights: recentWeights),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Card 2: TREND (7 DAYS)
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: AppColors.getBorder(context), width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TREND (7 DAYS)',
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        color: AppColors.getTextSecondary(context),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      trend7DaysKg != null
                          ? '${trend7DaysKg!.toStringAsFixed(1)} kg'
                          : '-- kg',
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF161922),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        trend7DaysKg != null && currentWeightKg != null
                            ? '${(currentWeightKg! - trend7DaysKg!).abs().toStringAsFixed(1)} kg ${currentWeightKg! <= trend7DaysKg! ? "down" : "up"}'
                            : 'Collecting 7d data',
                        style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.getTextSecondary(context),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 32,
                      child: CustomPaint(
                        size: const Size(double.infinity, 32),
                        painter: _Trend7DaysPainter(weights: recentWeights),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '7D AVG',
                          style: TextStyle(fontFamily: 'Outfit', fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.getTextSecondary(context),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.getSurfaceElevated(context),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(LucideIcons.areaChart, size: 14, color: Color(0xFF8E93A0)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // 2. 3-Metric Row (BMI, STREAK, HABITS SCORE)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: AppColors.getBorder(context), width: 1),
          ),
          child: Row(
            children: [
              // Metric 1: BMI
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(LucideIcons.activity, size: 16, color: AppColors.accent),
                        const SizedBox(width: 6),
                        Text(
                          'BMI',
                          style: TextStyle(fontFamily: 'Outfit', fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                            color: AppColors.getTextSecondary(context),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      bmi.toStringAsFixed(1),
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Overweight',
                      style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 42, color: AppColors.getBorder(context)),

              // Metric 2: STREAK
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(LucideIcons.flame, size: 16, color: Color(0xFFFF7A00)),
                          const SizedBox(width: 6),
                          Text(
                            'STREAK',
                            style: TextStyle(fontFamily: 'Outfit', fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                              color: AppColors.getTextSecondary(context),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$streak Day',
                        style: TextStyle(fontFamily: 'Outfit', fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Discipline active',
                        style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(width: 1, height: 42, color: AppColors.getBorder(context)),

              // Metric 3: HABITS SCORE
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(LucideIcons.target, size: 16, color: AppColors.accent),
                          const SizedBox(width: 6),
                          Text(
                            'HABITS SCORE',
                            style: TextStyle(fontFamily: 'Outfit', fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                              color: AppColors.getTextSecondary(context),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${consistency.round()}%',
                        style: TextStyle(fontFamily: 'Outfit', fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        weeklyAvgLossKg != null
                            ? '${weeklyAvgLossKg!.toStringAsFixed(2)} kg/wk'
                            : '0.70 kg/wk',
                        style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> weights;

  _SparklinePainter({required this.weights});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accent
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;

    if (weights.length < 2) {
      canvas.drawLine(Offset(0, size.height / 2), Offset(size.width, size.height / 2), paint);
      return;
    }

    final minW = weights.reduce((a, b) => a < b ? a : b);
    final maxW = weights.reduce((a, b) => a > b ? a : b);
    final range = (maxW - minW) == 0 ? 1.0 : (maxW - minW);

    final path = Path();
    for (int i = 0; i < weights.length; i++) {
      final x = (size.width / (weights.length - 1)) * i;
      final normalized = (weights[i] - minW) / range;
      final y = size.height * (0.85 - (0.7 * normalized));

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    canvas.drawPath(path, paint);

    final lastX = size.width;
    final lastNorm = (weights.last - minW) / range;
    final lastY = size.height * (0.85 - (0.7 * lastNorm));

    final dotPaint = Paint()..color = AppColors.accent;
    final glowPaint = Paint()
      ..color = AppColors.accent.withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    canvas.drawCircle(Offset(lastX, lastY), 6, glowPaint);
    canvas.drawCircle(Offset(lastX, lastY), 4, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) => oldDelegate.weights != weights;
}

class _Trend7DaysPainter extends CustomPainter {
  final List<double> weights;

  _Trend7DaysPainter({required this.weights});

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = AppColors.accent
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()..color = AppColors.accent;

    if (weights.length < 2) {
      canvas.drawLine(Offset(0, size.height / 2), Offset(size.width, size.height / 2), linePaint);
      canvas.drawCircle(Offset(size.width / 2, size.height / 2), 3.5, dotPaint);
      return;
    }

    final minW = weights.reduce((a, b) => a < b ? a : b);
    final maxW = weights.reduce((a, b) => a > b ? a : b);
    final range = (maxW - minW) == 0 ? 1.0 : (maxW - minW);

    final List<Offset> points = [];
    for (int i = 0; i < weights.length; i++) {
      final x = (size.width / (weights.length - 1)) * i;
      final normalized = (weights[i] - minW) / range;
      final y = size.height * (0.85 - (0.7 * normalized));
      points.add(Offset(x, y));
    }

    final path = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(path, linePaint);

    for (final pt in points) {
      canvas.drawCircle(pt, 3.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _Trend7DaysPainter oldDelegate) => oldDelegate.weights != weights;
}
