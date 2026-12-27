import 'package:flutter/material.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../state/progress_notifier.dart';

class TimelineSelector extends StatelessWidget {
  final TimelineFilter currentFilter;
  final ValueChanged<TimelineFilter> onSelected;

  const TimelineSelector({
    super.key,
    required this.currentFilter,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.surfaceBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSegment(context, 'Week', TimelineFilter.week),
          _buildSegment(context, 'Month', TimelineFilter.month),
          _buildSegment(context, 'All Time', TimelineFilter.all),
        ],
      ),
    );
  }

  Widget _buildSegment(BuildContext context, String label, TimelineFilter filter) {
    final isSelected = currentFilter == filter;

    return GestureDetector(
      onTap: () {
        AppHaptics.selectionClick();
        onSelected(filter);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
        ),
      ),
    );
  }
}
