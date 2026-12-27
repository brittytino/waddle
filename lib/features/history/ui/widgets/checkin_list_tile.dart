import 'package:flutter/material.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_utils.dart';

class CheckInListTile extends StatelessWidget {
  final CheckIn checkIn;
  final VoidCallback onTap;

  const CheckInListTile({
    super.key,
    required this.checkIn,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final displayDate = AppDateUtils.formatRelative(checkIn.date);
    final dayOfWeek = AppDateUtils.getDayOfWeek(checkIn.date).substring(0, 3).toUpperCase();
    final dayNum = checkIn.date.split('-').last;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.getBorder(context), width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            // Date Badge Block with Gold Border
            Container(
              width: 50,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF1B190E),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.accent, width: 1.2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    dayOfWeek,
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dayNum,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),

            // Content Column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        displayDate,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.habitActiveBg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.accent, width: 1),
                            ),
                            child: Text(
                              '${checkIn.integrityScore} PTS',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.accent,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            checkIn.weightKg != null
                                ? '${checkIn.weightKg!.toStringAsFixed(1)} kg'
                                : 'Weight: N/A',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: checkIn.weightKg != null ? FontWeight.w600 : FontWeight.w500,
                              color: checkIn.weightKg != null ? Colors.white : AppColors.getTextSecondary(context),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Habit Icons & Metrics Row
                  Row(
                    children: [
                      _buildHabitChipIcon(context, Icons.fitness_center_rounded, checkIn.workoutDone),
                      const SizedBox(width: 6),
                      _buildHabitChipIcon(context, Icons.block_rounded, checkIn.avoidedSugar),
                      const SizedBox(width: 6),
                      _buildHabitChipIcon(context, Icons.shield_outlined, checkIn.avoidedJunk),
                      const SizedBox(width: 6),
                      _buildHabitChipIcon(context, Icons.lock_outline, checkIn.avoidedPorno),
                      const Spacer(),
                      const Icon(Icons.water_drop_outlined, size: 12, color: Color(0xFF64B5F6)),
                      const SizedBox(width: 3),
                      Text(
                        '${checkIn.waterLitres.toStringAsFixed(1)} L',
                        style: const TextStyle(fontSize: 11, color: Color(0xFF9EA3B0), fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.sentiment_satisfied_alt_outlined, size: 12, color: AppColors.accent),
                      const SizedBox(width: 3),
                      Text(
                        '${checkIn.mood}/5',
                        style: const TextStyle(fontSize: 11, color: Color(0xFF9EA3B0), fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF8E93A0), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHabitChipIcon(BuildContext context, IconData icon, bool active) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: active ? AppColors.habitActiveBg : AppColors.getSurfaceElevated(context),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: active ? AppColors.accent : Colors.transparent,
          width: 1,
        ),
      ),
      child: Icon(
        icon,
        size: 13,
        color: active ? AppColors.accent : const Color(0xFF636978),
      ),
    );
  }
}
