import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/services/insights_engine.dart';
import '../../../../core/theme/app_colors.dart';

class DailyReportCard extends StatelessWidget {
  final DeterministicDailyReport report;

  const DailyReportCard({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final bg = AppColors.getSurface(context);
    final border = AppColors.getBorder(context);
    final primary = AppColors.getTextPrimary(context);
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
                    const Icon(LucideIcons.calendar, color: AppColors.accent, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      'DAILY FACTUAL REPORT',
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
                report.dateIso,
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
            label: 'Weight',
            value: report.todayWeightKg != null
                ? '${report.todayWeightKg!.toStringAsFixed(1)} kg'
                : 'Not logged',
            subValue: report.diffFromYesterdayKg != 0
                ? '(${report.diffFromYesterdayKg >= 0 ? "+" : ""}${report.diffFromYesterdayKg.toStringAsFixed(1)} kg vs yesterday)'
                : null,
            subValueColor: report.diffFromYesterdayKg < 0
                ? AppColors.success
                : (report.diffFromYesterdayKg > 0 ? AppColors.error : secondary),
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Workout Status',
            value: report.workoutStatus,
            valueColor: report.workoutStatus == 'Completed'
                ? AppColors.success
                : (report.workoutStatus == 'Emergency Rest'
                    ? AppColors.warning
                    : primary),
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Water Intake',
            value: '${report.waterLitres.toStringAsFixed(1)} L',
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Sleep Duration',
            value: '${report.sleepHours.toStringAsFixed(1)} h',
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Integrity Score',
            value: '${report.integrityScore} / 100',
            valueColor: report.integrityScore >= 90
                ? AppColors.success
                : (report.integrityScore >= 75 ? AppColors.accent : AppColors.error),
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Current Streak',
            value: '${report.currentStreak} days',
            valueColor: AppColors.accent,
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Most Improved Habit',
            value: report.mostImprovedHabit,
          ),
          const Divider(height: 28),
          _buildMetricRow(
            context,
            label: 'Needs Attention Tomorrow',
            value: report.needsAttentionTomorrow,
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
