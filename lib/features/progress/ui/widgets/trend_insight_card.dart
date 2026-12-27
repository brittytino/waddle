import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/calculations.dart';
import '../../../../shared/widgets/p70_card.dart';

class TrendInsightCard extends StatelessWidget {
  final WeightTrendAnalysis trend;
  final double startWeightKg;
  final double currentWeightKg;
  final double targetWeightKg;

  const TrendInsightCard({
    super.key,
    required this.trend,
    required this.startWeightKg,
    required this.currentWeightKg,
    required this.targetWeightKg,
  });

  @override
  Widget build(BuildContext context) {
    String headline;
    String detail;
    Color color;
    IconData icon;

    if (!trend.hasSufficientData) {
      headline = 'Insufficient Data for Trend Regression';
      detail = 'Log at least 2 daily weights across different dates to calculate linear regression trend direction.';
      color = AppColors.textSecondary;
      icon = LucideIcons.helpCircle;
    } else if (trend.direction == 'losing') {
      headline = 'Consistent Weight Reduction Trend';
      detail =
          'Linear regression shows a downward trajectory of approx. ${(trend.weeklyAvgLossKg ?? 0).toStringAsFixed(2)} kg per week toward ${targetWeightKg.toStringAsFixed(1)} kg.';
      color = AppColors.success;
      icon = LucideIcons.trendingDown;
    } else if (trend.direction == 'gaining') {
      headline = 'Upward Weight Trend Detected';
      detail =
          'Recent weights are trending upward. Review sugar, junk food, and workout consistency.';
      color = AppColors.error;
      icon = LucideIcons.trendingUp;
    } else {
      headline = 'Stable Weight Plateau';
      detail = 'Weight trend is flat. Stay disciplined with daily workouts and water intake to resume progress.';
      color = AppColors.warning;
      icon = LucideIcons.minus;
    }

    return P70Card(
      padding: const EdgeInsets.all(18),
      borderColor: color.withValues(alpha:0.3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha:0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  headline,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  detail,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
