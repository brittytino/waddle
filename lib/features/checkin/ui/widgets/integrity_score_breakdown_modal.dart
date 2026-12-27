import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/services/haptic_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/calculations.dart';

class IntegrityScoreBreakdownModal extends StatelessWidget {
  final CheckInCalcData data;

  const IntegrityScoreBreakdownModal({super.key, required this.data});

  static void show(BuildContext context, CheckInCalcData data) {
    AppHaptics.lightImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => IntegrityScoreBreakdownModal(data: data),
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = AppCalculations.calculateIntegrityScoreDetailed(
      gymAttended: data.workoutDone || data.gymAttended == 'yes',
      avoidedSugar: data.avoidedSugar,
      avoidedJunk: data.avoidedJunk,
      avoidedBiryaniFastFood: data.avoidedBiryaniFastFood,
      avoidedPorno: data.avoidedPorno,
      sleepHours: data.sleepHours,
      studyHours: data.studyHours,
      leetcodeCompleted: data.leetcodeCompleted,
      inRecoveryMode: data.inRecoveryMode,
    );

    final scoreColor = result.totalScore >= 80
        ? AppColors.accent
        : result.totalScore >= 60
            ? const Color(0xFF00E5FF)
            : const Color(0xFFFF5252);

    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        MediaQuery.of(context).padding.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF131620),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: Color(0xFF2E3240))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.getBorder(context),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Header & Score Badge
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'INTEGRITY SCORE ENGINE',
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Daily Pillar Breakdown',
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: scoreColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: scoreColor.withOpacity(0.5)),
                ),
                child: Column(
                  children: [
                    Text(
                      '${result.totalScore}',
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: scoreColor,
                        height: 1.0,
                      ),
                    ),
                    Text(
                      '/ 100 PTS',
                      style: TextStyle(fontFamily: 'Inter', fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: scoreColor.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Tier Badge & Summary
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1E2C),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF282D3E)),
            ),
            child: Row(
              children: [
                Icon(
                  result.totalScore >= 80
                      ? LucideIcons.award
                      : result.totalScore >= 60
                          ? LucideIcons.shieldCheck
                          : LucideIcons.alertTriangle,
                  size: 16,
                  color: scoreColor,
                ),
                const SizedBox(width: 8),
                Text(
                  result.tierLabel,
                  style: TextStyle(fontFamily: 'Outfit', fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: scoreColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    result.summaryDescription,
                    style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                      color: AppColors.getTextSecondary(context),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Categories list
          ...result.categories.map((cat) => _buildScoreRow(context, cat)),
          const SizedBox(height: 20),
          // Footer note
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0F111A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.getSurface(context)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded, color: Color(0xFF8E93A0), size: 16),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '100% Deterministic Engine. Each pillar independently rewards consistency and accountability.',
                    style: TextStyle(fontFamily: 'Inter', fontSize: 10,
                      color: AppColors.getTextSecondary(context),
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Close button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.getSurfaceElevated(context),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Close Breakdown',
                style: TextStyle(fontFamily: 'Outfit', fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreRow(BuildContext context, IntegrityCategoryScore cat) {
    final color = cat.isMet ? AppColors.accent : const Color(0xFF636878);
    final icon = cat.isMet ? Icons.check_circle_rounded : Icons.cancel_outlined;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: cat.isMet ? const Color(0xFF1E212D) : AppColors.getBackground(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: cat.isMet ? AppColors.accent.withOpacity(0.3) : AppColors.getSurface(context),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cat.category,
                    style: TextStyle(fontFamily: 'Outfit', fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: cat.isMet ? Colors.white : AppColors.getTextSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    cat.description,
                    style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                      color: AppColors.getTextSecondary(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: cat.isMet ? AppColors.accent.withOpacity(0.15) : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: cat.isMet ? AppColors.accent : AppColors.getBorder(context),
                ),
              ),
              child: Text(
                '${cat.earned} / ${cat.possible}',
                style: TextStyle(fontFamily: 'Outfit', fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
