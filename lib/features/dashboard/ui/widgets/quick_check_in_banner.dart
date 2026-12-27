import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/services/haptic_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../checkin/state/checkin_notifier.dart';
import '../../../checkin/ui/widgets/night_reflection_modal.dart';
import '../../../settings/state/settings_notifier.dart';

class QuickCheckInBanner extends ConsumerWidget {
  final bool isCheckedInToday;
  final VoidCallback onCheckInTap;

  const QuickCheckInBanner({
    super.key,
    required this.isCheckedInToday,
    required this.onCheckInTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayIso = AppDateUtils.todayIso;
    final state = ref.watch(checkinProvider(todayIso));
    final notifier = ref.read(checkinProvider(todayIso).notifier);
    final settingsAsync = ref.watch(settingsProvider);
    final settings = settingsAsync.value;
    final startWeight = settings?.startWeightKg ?? 80.0;
    final targetWeight = settings?.targetWeightKg ?? 70.0;

    final hour = DateTime.now().hour;
    final timeOfDayPrefix = hour < 12
        ? 'Good Morning,'
        : hour < 17
            ? 'Good Afternoon,'
            : 'Good Evening,';

    final weight = state.weightKg ?? startWeight;
    final remainingKg = (weight - targetWeight).clamp(0.0, 100.0);
    final totalToLose = (startWeight - targetWeight).clamp(0.1, 100.0);
    final lostKg = (startWeight - weight).clamp(0.0, totalToLose);
    final progressPct = (lostKg / totalToLose * 100).clamp(0.0, 100.0);

    // Count habits done
    int completedHabits = 0;
    if (state.gymAttended == 'yes' || state.gymAttended == 'emergency') completedHabits++;
    if (state.avoidedSugar) completedHabits++;
    if (state.avoidedJunk && state.avoidedBiryaniFastFood) completedHabits++;
    if (state.leetcodeCompleted) completedHabits++;
    if (state.ddiaMins > 0) completedHabits++;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Top Card: Greeting, Progress Bar, & Integrity Ring
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.getBorder(context), width: 1),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Left Info & Progress Bar
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: TextStyle(fontFamily: 'Outfit', fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                        children: [
                          TextSpan(text: '$timeOfDayPrefix '),
                          TextSpan(
                            text: '${settings?.userName ?? 'User'}.',
                            style: TextStyle(color: AppColors.accent),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    RichText(
                      text: TextSpan(
                        style: TextStyle(fontFamily: 'Inter', fontSize: 13,
                          color: AppColors.getTextSecondary(context),
                        ),
                        children: [
                          TextSpan(
                            text: '${remainingKg.toStringAsFixed(1)} kg',
                            style: TextStyle(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const TextSpan(text: ' remaining to reach your goal'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Stack(
                        children: [
                          Container(
                            height: 10,
                            width: double.infinity,
                            color: AppColors.getSurfaceElevated(context),
                          ),
                          FractionallySizedBox(
                            widthFactor: (progressPct / 100).clamp(0.05, 1.0),
                            child: Container(
                              height: 10,
                              decoration: BoxDecoration(
                                color: AppColors.accent,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${progressPct.toStringAsFixed(1)}% Progress',
                          style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.accent,
                          ),
                        ),
                        Text(
                          '70.0 kg Target',
                          style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                            color: const Color(0xFF717786),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),

              // Right Circular Integrity Ring
              SizedBox(
                width: 80,
                height: 80,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: CircularProgressIndicator(
                        value: (state.integrityScore / 100).clamp(0.0, 1.0),
                        strokeWidth: 4,
                        backgroundColor: AppColors.getSurfaceElevated(context),
                        color: AppColors.accent,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${state.integrityScore}',
                          style: TextStyle(fontFamily: 'Outfit', fontSize: 26,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            height: 1.0,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'INTEGRITY',
                          style: TextStyle(fontFamily: 'Outfit', fontSize: 8,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                            color: const Color(0xFF9EA3B0),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // 2. TODAY'S MISSION Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(LucideIcons.target, color: AppColors.accent, size: 18),
                const SizedBox(width: 8),
                Text(
                  'TODAY\'S MISSION',
                  style: TextStyle(fontFamily: 'Outfit', fontSize: 13,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                    color: const Color(0xFF9EA3B0),
                  ),
                ),
              ],
            ),
            RichText(
              text: TextSpan(
                style: TextStyle(fontFamily: 'Outfit', fontSize: 13, fontWeight: FontWeight.w600),
                children: [
                  TextSpan(text: '$completedHabits/5', style: TextStyle(color: AppColors.accent)),
                  const TextSpan(text: ' Completed', style: TextStyle(color: Color(0xFF717786))),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 3. Habit Chips Row / Wrap
        Wrap(
          spacing: 8,
          runSpacing: 10,
          children: [
            _buildHabitChip(
              label: 'Gym Done',
              icon: Icons.fitness_center_rounded,
              isActive: state.gymAttended == 'yes' || state.gymAttended == 'emergency',
              onTap: () {
                AppHaptics.lightImpact();
                notifier.quickToggleGym();
              },
            ),
            _buildHabitChip(
              label: 'Sugar Free',
              icon: Icons.grid_view_rounded,
              isActive: state.avoidedSugar,
              onTap: () {
                AppHaptics.lightImpact();
                notifier.quickToggleSugar();
              },
            ),
            _buildHabitChip(
              label: 'No Fast Food',
              icon: Icons.fastfood_outlined,
              isActive: state.avoidedJunk && state.avoidedBiryaniFastFood,
              onTap: () {
                AppHaptics.lightImpact();
                notifier.quickToggleJunk();
              },
            ),
            _buildHabitChip(
              label: 'LeetCode POTD',
              icon: Icons.code_rounded,
              isActive: state.leetcodeCompleted,
              onTap: () {
                AppHaptics.lightImpact();
                notifier.quickToggleLeetcode();
              },
            ),
            _buildHabitChip(
              label: '+15m DDIA (${state.ddiaMins > 0 ? '${state.ddiaMins}m' : '30m'})',
              icon: Icons.menu_book_rounded,
              isActive: state.ddiaMins > 0,
              onTap: () {
                AppHaptics.lightImpact();
                notifier.quickAddDdia15();
              },
            ),
          ],
        ),
        const SizedBox(height: 14),

        // 4. Night Reflection Banner Button
        GestureDetector(
          onTap: () {
            AppHaptics.mediumImpact();
            showDialog(
              context: context,
              builder: (_) => NightReflectionModal(dateIso: todayIso),
            );
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.getBackground(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.accent.withOpacity(0.6), width: 1.2),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: AppColors.accentMuted,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.nightlight_round, color: AppColors.accent, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Night Reflection – Finish Today',
                    style: TextStyle(fontFamily: 'Outfit', fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.accent, size: 22),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHabitChip({
    required String label,
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF1D190C) : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isActive ? AppColors.accent : const Color(0xFF252834),
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isActive) ...[
              Container(
                width: 18,
                height: 18,
                decoration: const BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, size: 13, color: Colors.black),
              ),
              const SizedBox(width: 6),
            ],
            Icon(
              icon,
              size: 16,
              color: isActive ? AppColors.accent : const Color(0xFF9EA3B0),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(fontFamily: 'Outfit', fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isActive ? Colors.white : const Color(0xFFD0D4E0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
