import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/services/insights_engine.dart';
import '../../../../core/theme/app_colors.dart';

class WeeklyReportCard extends StatelessWidget {
  final DeterministicWeeklyReport report;

  const WeeklyReportCard({super.key, required this.report});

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
                    const Icon(LucideIcons.barChart, color: AppColors.accent, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      'SUNDAY 7-DAY REPORT',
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
                report.weekLabel,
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
            label: 'Average Weight',
            value: '${report.averageWeightKg.toStringAsFixed(1)} kg',
            subValue: '(${report.netChangeKg >= 0 ? "+" : ""}${report.netChangeKg.toStringAsFixed(1)} kg net change)',
            subValueColor: report.netChangeKg < 0
                ? AppColors.success
                : (report.netChangeKg > 0 ? AppColors.error : secondary),
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Workout Consistency',
            value: '${report.workoutPercent.toStringAsFixed(0)}%',
            valueColor: report.workoutPercent >= 80 ? AppColors.success : AppColors.warning,
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Dietary Discipline',
            value: '${report.dietPercent.toStringAsFixed(0)}%',
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Digital Discipline',
            value: '${report.digitalDisciplinePercent.toStringAsFixed(0)}%',
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Average Sleep',
            value: '${report.averageSleepHours.toStringAsFixed(1)} h/night',
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Average Study Hours',
            value: '${report.averageStudyHours.toStringAsFixed(1)} h/day',
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Integrity Score Avg',
            value: '${report.integrityAverage} / 100',
            valueColor: report.integrityAverage >= 90 ? AppColors.success : AppColors.accent,
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Best Day (Highest Integrity)',
            value: report.bestDay,
            valueColor: AppColors.accent,
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Worst Day (Lowest Integrity)',
            value: report.worstDay,
            valueColor: AppColors.error,
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Most Missed Habit',
            value: report.mostCommonMissedHabit,
            valueColor: AppColors.warning,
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
    Color? subValueColor,
  }) {
    final primary = AppColors.getTextPrimary(context);
    final secondary = AppColors.getTextSecondary(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontFamily: 'Inter', fontSize: 14,
            fontWeight: FontWeight.w500,
            color: secondary,
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: TextStyle(fontFamily: 'Inter', fontSize: 15,
                fontWeight: FontWeight.w600,
                color: valueColor ?? primary,
              ),
            ),
            if (subValue != null) ...[
              const SizedBox(width: 6),
              Text(
                subValue,
                style: TextStyle(fontFamily: 'Inter', fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: subValueColor ?? secondary,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
