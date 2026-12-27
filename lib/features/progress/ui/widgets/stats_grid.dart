import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/p70_card.dart';

class ProgressStatsGrid extends StatelessWidget {
  final double totalLostKg;
  final double remainingKg;
  final int streak;
  final double consistency;
  final double? weeklyAvgLossKg;
  final DateTime? projectedDate;

  const ProgressStatsGrid({
    super.key,
    required this.totalLostKg,
    required this.remainingKg,
    required this.streak,
    required this.consistency,
    this.weeklyAvgLossKg,
    this.projectedDate,
    this.targetWeightKg = 70.0,
  });

  final double targetWeightKg;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildCell(
          context,
          icon: LucideIcons.trendingDown,
          iconColor: AppColors.success,
          title: 'TOTAL LOST',
          value: '${totalLostKg > 0 ? "+" : ""}${totalLostKg.toStringAsFixed(1)} kg',
          subtitle: totalLostKg > 0 ? 'Since journey start' : 'Baseline weight',
        ),
        _buildCell(
          context,
          icon: LucideIcons.target,
          iconColor: AppColors.warning,
          title: 'REMAINING',
          value: '${remainingKg.toStringAsFixed(1)} kg',
          subtitle: remainingKg > 0 ? 'To reach ${targetWeightKg.toStringAsFixed(1)} kg' : 'Goal completed 🎉',
        ),
        _buildCell(
          context,
          icon: LucideIcons.flame,
          iconColor: AppColors.accentLight,
          title: 'CURRENT STREAK',
          value: '$streak days',
          subtitle: 'Consecutive logging',
        ),
        _buildCell(
          context,
          icon: LucideIcons.checkSquare,
          iconColor: AppColors.success,
          title: 'CONSISTENCY',
          value: '${consistency.round()}%',
          subtitle: 'Discipline rate',
        ),
        _buildCell(
          context,
          icon: LucideIcons.activity,
          iconColor: AppColors.accentLight,
          title: 'WEEKLY AVG',
          value: weeklyAvgLossKg != null
              ? '${weeklyAvgLossKg!.toStringAsFixed(2)} kg'
              : 'N/A',
          subtitle: weeklyAvgLossKg != null ? 'Loss per week' : 'Need 7+ days data',
        ),
        _buildCell(
          context,
          icon: LucideIcons.calendar,
          iconColor: AppColors.warning,
          title: 'PROJECTED GOAL',
          value: projectedDate != null
              ? DateFormat('MMM yyyy').format(projectedDate!)
              : 'N/A',
          subtitle: projectedDate != null ? 'At current slope' : 'Need more data',
        ),
      ],
    );
  }

  Widget _buildCell(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required String subtitle,
  }) {
    return P70Card(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: iconColor),
              const SizedBox(width: 6),
              Text(
                title,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textTertiary,
                      letterSpacing: 0.6,
                    ),
              ),
            ],
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
          ),
          Text(
            subtitle,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.textTertiary,
                  fontSize: 10,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
