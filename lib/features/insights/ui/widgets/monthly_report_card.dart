import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/services/insights_engine.dart';
import '../../../../core/theme/app_colors.dart';

class MonthlyReportCard extends StatelessWidget {
  final DeterministicMonthlyReport report;

  const MonthlyReportCard({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final bg = AppColors.getSurface(context);
    final border = AppColors.getBorder(context);
    final secondary = AppColors.getTextSecondary(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.accentMuted,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(LucideIcons.calendarDays, color: AppColors.accent, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      'MONTH-OVER-MONTH COMPARISON',
                      style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                '${report.monthLabel} vs ${report.previousMonthLabel}',
                style: TextStyle(fontFamily: 'Inter', fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildMetricRow(
            context,
            label: 'Current Month Avg Weight',
            value: '${report.currentAvgWeightKg.toStringAsFixed(1)} kg',
            subValue: '(vs ${report.previousAvgWeightKg.toStringAsFixed(1)} kg prev month)',
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Weight Velocity (Regression)',
            value: '${report.weightVelocityKgPerWeek.toStringAsFixed(2)} kg / week',
            valueColor: report.weightVelocityKgPerWeek < 0 ? AppColors.success : AppColors.error,
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Projected Completion (70 kg)',
            value: report.projectedCompletionDateFormatted,
            valueColor: AppColors.accent,
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'BMI Change',
            value: '${report.bmiChange >= 0 ? "+" : ""}${report.bmiChange.toStringAsFixed(2)}',
            valueColor: report.bmiChange < 0 ? AppColors.success : AppColors.warning,
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Total Gym Workouts Logged',
            value: '${report.totalWorkouts} sessions',
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Habit Consistency',
            value: '${report.habitConsistencyPercent.toStringAsFixed(0)}%',
            valueColor: report.habitConsistencyPercent >= 80 ? AppColors.success : AppColors.warning,
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Improvement Summary',
            value: report.improvementSummary,
            valueColor: AppColors.success,
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Regression Summary',
            value: report.regressionSummary,
            valueColor: AppColors.error,
          ),
        ],
      ),
    );
  }

  Widget _buildMetricRow(
    BuildContext context, {
    required String label,
    required String value,
    Color? valueColor,
    String? subValue,
  }) {
    final primary = AppColors.getTextPrimary(context);
    final secondary = AppColors.getTextSecondary(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          flex: 4,
          child: Text(
            label,
            style: TextStyle(fontFamily: 'Inter', fontSize: 14,
              fontWeight: FontWeight.w500,
              color: secondary,
            ),
          ),
        ),
        Expanded(
          flex: 6,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: valueColor ?? primary,
                  ),
                ),
              ),
              if (subValue != null) ...[
                const SizedBox(width: 4),
                Text(
                  subValue,
                  style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: secondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
