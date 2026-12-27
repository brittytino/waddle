import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

enum MetricBadgeType { defaultType, success, warning, accent }

class MetricBadge extends StatelessWidget {
  final String label;
  final IconData? icon;
  final MetricBadgeType type;

  const MetricBadge({
    super.key,
    required this.label,
    this.icon,
    this.type = MetricBadgeType.defaultType,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    Color border;

    switch (type) {
      case MetricBadgeType.success:
        bg = AppColors.successMuted;
        fg = AppColors.success;
        border = AppColors.success.withValues(alpha:0.4);
        break;
      case MetricBadgeType.warning:
        bg = AppColors.warningMuted;
        fg = AppColors.warning;
        border = AppColors.warning.withValues(alpha:0.4);
        break;
      case MetricBadgeType.accent:
        bg = AppColors.accentMuted;
        fg = AppColors.accentLight;
        border = AppColors.accent.withValues(alpha:0.4);
        break;
      case MetricBadgeType.defaultType:
        bg = AppColors.surfaceElevated;
        fg = AppColors.textSecondary;
        border = AppColors.surfaceBorder;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
