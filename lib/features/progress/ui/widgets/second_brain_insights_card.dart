import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class SecondBrainInsightsCard extends StatelessWidget {
  final String weightChangeReason;
  final String futureSelfDate;
  final int averageIntegrityScore;
  final int totalCravingsResisted;

  const SecondBrainInsightsCard({
    super.key,
    required this.weightChangeReason,
    required this.futureSelfDate,
    required this.averageIntegrityScore,
    required this.totalCravingsResisted,
    this.targetWeightKg = 70.0,
  });

  final double targetWeightKg;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 1. Why Did My Weight Change? Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.getBorder(context), width: 1),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.habitActiveBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.accent, width: 1.2),
                ),
                child: const Icon(Icons.shield_outlined, color: AppColors.accent, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WHY DID MY WEIGHT CHANGE?',
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      weightChangeReason.isNotEmpty
                          ? weightChangeReason
                          : 'Metabolic trend stable and on target.',
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'AI Physiological Fluctuation Analyzer – separates water retention and sodium spikes from actual body fat.',
                      style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                        color: AppColors.getTextSecondary(context),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: Color(0xFF1E212B),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.chevron_right_rounded, color: Color(0xFF8E93A0), size: 20),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // 2. Future Self & Decision Journal 2-Column Row
        Row(
          children: [
            // Future Self Card
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                height: 140,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.getBorder(context), width: 1),
                ),
                child: Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2B1F3D),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.calendar_today_rounded, color: Color(0xFFB57EDC), size: 14),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'FUTURE SELF',
                              style: TextStyle(fontFamily: 'Outfit', fontSize: 10,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                                color: const Color(0xFFB57EDC),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          futureSelfDate.isNotEmpty ? futureSelfDate : 'November 21',
                          style: TextStyle(fontFamily: 'Outfit', fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        RichText(
                          text: TextSpan(
                            style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: AppColors.getTextSecondary(context)),
                            children: [
                              const TextSpan(text: 'Your target date to reach '),
                              TextSpan(text: '${targetWeightKg.toStringAsFixed(1)} kg', style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Decision Journal Card
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                height: 140,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.getBorder(context), width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.habitActiveBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.edit_outlined, color: AppColors.accent, size: 14),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'DECISION JOURNAL',
                          style: TextStyle(fontFamily: 'Outfit', fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '$totalCravingsResisted',
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Cravings resisted\nKeep making strong choices!',
                      style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                        color: AppColors.getTextSecondary(context),
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
