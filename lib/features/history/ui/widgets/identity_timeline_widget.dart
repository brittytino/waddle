import 'package:flutter/material.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_utils.dart';

class IdentityTimelineWidget extends StatelessWidget {
  final List<CheckIn> checkIns;
  final Function(CheckIn?) onDaySelected;

  const IdentityTimelineWidget({
    super.key,
    required this.checkIns,
    required this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    // Build lookup map: YYYY-MM-DD -> CheckIn
    final Map<String, CheckIn> map = {
      for (final c in checkIns) c.date: c,
    };

    // Calculate 16 weeks (112 cells) snapped to Monday for clean grid alignment
    final nowRaw = DateTime.now();
    final now = DateTime(nowRaw.year, nowRaw.month, nowRaw.day);
    final int daysToSubtract = 105 + (now.weekday - 1); // 15 full weeks + days since Monday
    final DateTime startDate = now.subtract(Duration(days: daysToSubtract));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primaryAccent.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryAccent.withOpacity(0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.grid_view_rounded, color: AppColors.primaryAccent, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'IDENTITY TIMELINE',
                    style: TextStyle(fontFamily: 'Outfit', fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2,
                      color: AppColors.primaryAccent,
                    ),
                  ),
                ],
              ),
              Text(
                'Last 16 Weeks',
                style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkTextSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // GitHub Heatmap Grid
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            reverse: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Weekday labels
                Padding(
                  padding: const EdgeInsets.only(right: 10, top: 2),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildWeekdayLabel('M'),
                      const SizedBox(height: 6),
                      _buildWeekdayLabel('W'),
                      const SizedBox(height: 6),
                      _buildWeekdayLabel('F'),
                      const SizedBox(height: 6),
                      _buildWeekdayLabel('S'),
                    ],
                  ),
                ),

                // Weeks columns (16 columns)
                ...List.generate(16, (colIndex) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Column(
                      children: List.generate(7, (rowIndex) {
                        final int dayOffset = colIndex * 7 + rowIndex;
                        final DateTime dayDate = startDate.add(Duration(days: dayOffset));
                        if (dayDate.isAfter(now)) {
                          return _buildEmptyFutureCell();
                        }

                        final String iso = AppDateUtils.toIsoDate(dayDate);
                        final CheckIn? checkIn = map[iso];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: _buildDayCell(context, dayDate, checkIn),
                        );
                      }),
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Heatmap Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text('Less', style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: AppColors.darkTextMuted)),
              const SizedBox(width: 6),
              _buildLegendBox(AppColors.darkBackground),
              const SizedBox(width: 4),
              _buildLegendBox(const Color(0xFFFF1744)), // < 50
              const SizedBox(width: 4),
              _buildLegendBox(const Color(0xFFFFB300)), // 50 - 74
              const SizedBox(width: 4),
              _buildLegendBox(const Color(0xFF00C853)), // 75 - 89
              const SizedBox(width: 4),
              _buildLegendBox(const Color(0xFF00E676)), // 90+
              const SizedBox(width: 6),
              Text('More', style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: AppColors.darkTextMuted)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeekdayLabel(String text) {
    return SizedBox(
      height: 16,
      child: Text(
        text,
        style: TextStyle(fontFamily: 'Outfit', fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AppColors.darkTextMuted,
        ),
      ),
    );
  }

  Widget _buildEmptyFutureCell() {
    return Container(
      width: 16,
      height: 16,
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }

  Widget _buildLegendBox(Color color) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  Widget _buildDayCell(BuildContext context, DateTime date, CheckIn? checkIn) {
    Color color = AppColors.getSurface(context); // Empty / default dark grey cell
    if (checkIn != null) {
      final score = checkIn.integrityScore;
      if (score >= 90) {
        color = const Color(0xFF00E676); // Vibrant neon green
      } else if (score >= 75) {
        color = const Color(0xFF00C853); // Medium green
      } else if (score >= 60) {
        color = AppColors.accent; // Bright Yellow
      } else if (score >= 40) {
        color = const Color(0xFFFF9100); // Orange
      } else {
        color = const Color(0xFFFF1744); // Dark Red
      }
    }

    final isToday = AppDateUtils.toIsoDate(date) == AppDateUtils.todayIso;

    return InkWell(
      onTap: () {
        AppHaptics.selectionClick();
        onDaySelected(checkIn);
      },
      borderRadius: BorderRadius.circular(4),
      child: Container(
        width: 15,
        height: 15,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
          border: isToday
              ? Border.all(color: AppColors.accent, width: 1.8)
              : Border.all(color: AppColors.getBorder(context), width: 0.6),
        ),
      ),
    );
  }
}
