import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/services/insights_engine.dart';
import '../../../../core/theme/app_colors.dart';

class TodayInsightCard extends StatelessWidget {
  final DeterministicInsight insight;
  final VoidCallback onTap;

  const TodayInsightCard({
    super.key,
    required this.insight,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = AppColors.getSurface(context);
    final border = AppColors.getBorder(context);
    final primary = AppColors.getTextPrimary(context);
    final secondary = AppColors.getTextSecondary(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(26),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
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
                    border: Border.all(color: AppColors.accentBorder, width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        LucideIcons.barChart2,
                        color: AppColors.accent,
                        size: 13,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'MATHEMATICAL EVIDENCE',
                        style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.6,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Icon(
                  LucideIcons.chevronRight,
                  color: secondary,
                  size: 18,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              insight.title,
              style: TextStyle(fontFamily: 'Inter', fontSize: 18,
                fontWeight: FontWeight.w600,
                color: primary,
                height: 1.3,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              insight.subtitle,
              style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                fontWeight: FontWeight.w400,
                color: secondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(
                  LucideIcons.checkCircle2,
                  color: AppColors.accent,
                  size: 14,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    insight.primaryRecommendation,
                    style: TextStyle(fontFamily: 'Inter', fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
