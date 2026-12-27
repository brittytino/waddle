import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/services/haptic_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../shared/widgets/p70_app_bar.dart';
import '../../checkin/state/checkin_notifier.dart';
import '../../settings/state/settings_notifier.dart';
import '../../settings/ui/personal_profile_screen.dart';
import '../state/dashboard_notifier.dart';
import 'widgets/today_insight_card.dart';
import 'widgets/quick_check_in_banner.dart';
import 'widgets/today_stats_cards.dart';
import 'widgets/weight_ring_widget.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(dashboardProvider);
    final todayIso = AppDateUtils.todayIso;
    final checkinState = ref.watch(checkinProvider(todayIso));

    final settingsAsync = ref.watch(settingsProvider);
    ref.listen(settingsProvider, (previous, next) {
      final settings = next.asData?.value;
      if (settings != null && !settings.onboardingCompleted && context.mounted) {
        context.go('/onboarding');
      }
    });
    final currentSettings = settingsAsync.asData?.value;
    if (currentSettings != null && !currentSettings.onboardingCompleted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted &&
            GoRouter.of(context).routerDelegate.currentConfiguration.uri.toString() != '/onboarding') {
          context.go('/onboarding');
        }
      });
    }

    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: P70AppBar(
        title: 'Project 70',
        subtitle: AppDateUtils.formatFull(DateTime.now()),
        actions: [
          // Personal Profile Button
          IconButton(
            icon: const Icon(LucideIcons.user, color: AppColors.accent, size: 22),
            onPressed: () {
              AppHaptics.lightImpact();
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PersonalProfileScreen()),
              );
            },
            tooltip: 'My Profile & Manifesto',
          ),
          // Recovery Mode toggle
          IconButton(
            icon: Icon(
              checkinState.inRecoveryMode ? LucideIcons.heartOff : LucideIcons.heart,
              color: checkinState.inRecoveryMode ? AppColors.accent : AppColors.getTextSecondary(context),
              size: 22,
            ),
            onPressed: () async {
              AppHaptics.mediumImpact();
              final notifier = ref.read(checkinProvider(todayIso).notifier);
              final newState = !checkinState.inRecoveryMode;
              notifier.setRecoveryMode(newState, reason: newState ? 'exhaustion' : null);
              await notifier.save();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      newState
                          ? 'Recovery Mode Activated: Tiny wins keep momentum alive.'
                          : 'Recovery Mode Deactivated: Back to full mission intensity.',
                      style: TextStyle(fontFamily: 'Inter', color: AppColors.getTextPrimary(context)),
                    ),
                    backgroundColor: AppColors.getSurface(context),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
            tooltip: 'Recovery Mode',
          ),
          IconButton(
            icon: Icon(LucideIcons.refreshCw, color: AppColors.getTextSecondary(context), size: 20),
            onPressed: () => ref.read(dashboardProvider.notifier).refresh(),
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: Icon(LucideIcons.settings, color: AppColors.getTextSecondary(context), size: 22),
            onPressed: () => context.push('/settings'),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: stateAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
        error: (error, stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(LucideIcons.alertTriangle, color: AppColors.error, size: 36),
                const SizedBox(height: 12),
                Text(
                  'Could not load dashboard data',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.getTextPrimary(context),
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.getTextSecondary(context),
                      ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => ref.read(dashboardProvider.notifier).refresh(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (state) {
          final today = state.todayCheckIn;
          final gymDone = (today?.gymAttended == 'yes' || today?.gymAttended == 'emergency');
          final sugarDone = today?.avoidedSugar ?? false;
          final waterDone = (today?.waterLitres ?? 0.0) >= 2.5;
          final studyDone = (today?.studyHours ?? 0.0) >= 2.0;
          final leetDone = today?.leetcodeCompleted ?? false;
          final junkDone = today?.avoidedJunk ?? false;

          return RefreshIndicator(
            onRefresh: () => ref.read(dashboardProvider.notifier).refresh(),
            color: AppColors.accent,
            backgroundColor: AppColors.getSurface(context),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                // 1. Quick Check-in Banner
                QuickCheckInBanner(
                  isCheckedInToday: state.isCheckedInToday,
                  onCheckInTap: () => context.push('/checkin?date=$todayIso'),
                ),
                const SizedBox(height: 24),

                // 2. Center Weight Progress Ring
                Center(
                  child: WeightRingWidget(
                    currentWeightKg: state.currentWeightKg,
                    targetWeightKg: state.targetWeightKg,
                    progressPercentage: state.progressPercentage,
                    remainingKg: state.remainingKg,
                  ),
                ),
                const SizedBox(height: 24),

                // 3. Fast Interactive Mission Grid (1-tap daily habit toggles)
                Text(
                  'TODAY\'S MISSION BUTTONS (1-TAP ACTION)',
                  style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.45,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  children: [
                    _buildHabitToggle(
                      context,
                      ref,
                      label: 'Gym Done',
                      icon: LucideIcons.dumbbell,
                      isDone: gymDone,
                      habitKey: 'gym',
                    ),
                    _buildHabitToggle(
                      context,
                      ref,
                      label: 'Zero Sugar',
                      icon: LucideIcons.ban,
                      isDone: sugarDone,
                      habitKey: 'sugar',
                    ),
                    _buildHabitToggle(
                      context,
                      ref,
                      label: '2.5L Water',
                      icon: LucideIcons.droplet,
                      isDone: waterDone,
                      habitKey: 'water',
                    ),
                    _buildHabitToggle(
                      context,
                      ref,
                      label: '2h Study',
                      icon: LucideIcons.bookOpen,
                      isDone: studyDone,
                      habitKey: 'study',
                    ),
                    _buildHabitToggle(
                      context,
                      ref,
                      label: 'LeetCode',
                      icon: LucideIcons.code2,
                      isDone: leetDone,
                      habitKey: 'leetcode',
                    ),
                    _buildHabitToggle(
                      context,
                      ref,
                      label: 'No Junk',
                      icon: LucideIcons.shieldCheck,
                      isDone: junkDone,
                      habitKey: 'junk',
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 4. Today's Key Metrics Row
                TodayStatsCards(
                  bmi: state.bmi,
                  healthyRangeFormatted: state.healthyRangeFormatted,
                  streak: state.currentStreak,
                  consistency: state.habitConsistency,
                  weeklyAvgLossKg: state.weeklyAvgLossKg,
                  currentWeightKg: state.currentWeightKg,
                  trend7DaysKg: state.trend7DaysKg,
                  recentWeights: state.recent7Weights,
                ),
                const SizedBox(height: 24),

                // 5. Deterministic Mathematical Evidence Insight Card
                TodayInsightCard(
                  insight: state.deterministicInsight,
                  onTap: () => context.push('/insights'),
                ),
                const SizedBox(height: 90),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHabitToggle(
    BuildContext context,
    WidgetRef ref, {
    required String label,
    required IconData icon,
    required bool isDone,
    required String habitKey,
  }) {
    final surface = AppColors.getSurface(context);
    final primary = AppColors.getTextPrimary(context);
    final secondary = AppColors.getTextSecondary(context);

    return InkWell(
      onTap: () async {
        AppHaptics.selectionClick();
        try {
          await ref.read(dashboardProvider.notifier).toggleMissionHabit(habitKey);
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to update habit: $e', style: TextStyle(fontFamily: 'Inter', color: Colors.white)),
                backgroundColor: AppColors.error,
              ),
            );
          }
        }
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: isDone ? AppColors.accentMuted : surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDone ? AppColors.accent.withOpacity(0.4) : Colors.transparent,
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isDone ? LucideIcons.checkCircle2 : icon,
              color: isDone ? AppColors.accent : secondary,
              size: 20,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                fontWeight: isDone ? FontWeight.w600 : FontWeight.w500,
                color: isDone ? AppColors.accent : primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
