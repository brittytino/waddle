import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../shared/widgets/p70_app_bar.dart';
import '../../../../shared/widgets/p70_card.dart';
import '../state/history_notifier.dart';
import 'widgets/checkin_list_tile.dart';
import 'widgets/identity_timeline_widget.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  void _showDayDetailModal(BuildContext context, CheckIn? checkIn) {
    if (checkIn == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No log recorded for this date.',
            style: TextStyle(fontFamily: 'Outfit', color: AppColors.darkTextPrimary),
          ),
          backgroundColor: AppColors.darkSurfaceElevated,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.darkSurface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.primaryAccent.withOpacity(0.35)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppDateUtils.formatFriendly(checkIn.date),
                    style: TextStyle(fontFamily: 'Outfit', fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkTextPrimary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryAccent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${checkIn.integrityScore}/100',
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryAccent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _buildModalRow('Weight', checkIn.weightKg != null ? '${checkIn.weightKg} kg' : 'Unchanged / Not recorded'),
              _buildModalRow('Workout', '${checkIn.workoutType} (${checkIn.gymAttended})'),
              _buildModalRow('Sleep', '${checkIn.sleepHours} hours'),
              _buildModalRow('Study / DDIA', '${checkIn.studyHours}h study / ${checkIn.ddiaMins}m DDIA'),
              _buildModalRow('Sugar / Fast Food', '${checkIn.avoidedSugar ? "Avoided Sugar" : "Sugar logged"} | ${checkIn.avoidedJunk ? "Avoided Fast Food" : "Fast food logged"}'),
              if (checkIn.notes != null && checkIn.notes!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text('Notes:', style: TextStyle(fontFamily: 'Outfit', fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.darkTextMuted)),
                const SizedBox(height: 4),
                Text(
                  checkIn.notes!,
                  style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: AppColors.darkTextSecondary),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    context.push('/checkin?date=${checkIn.date}');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryAccent,
                    foregroundColor: AppColors.darkTextPrimary,
                  ),
                  child: Text('EDIT OR VIEW FULL DAY', style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModalRow(String label, String val) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontFamily: 'Outfit', fontSize: 13, color: AppColors.darkTextSecondary, fontWeight: FontWeight.w600)),
          Text(val, style: TextStyle(fontFamily: 'Outfit', fontSize: 14, color: AppColors.darkTextPrimary, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(historyProvider);
    final notifier = ref.read(historyProvider.notifier);

    return Scaffold(
      appBar: P70AppBar(
        title: 'Identity Journey',
        subtitle: '16-Week Heatmap & History',
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.calendar, color: AppColors.textSecondary, size: 20),
            onPressed: () async {
              AppHaptics.lightImpact();
              final selected = await showDatePicker(
                context: context,
                initialDate: DateTime.now().subtract(const Duration(days: 1)),
                firstDate: DateTime(2026, 1, 1),
                lastDate: DateTime.now(),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.dark(
                        primary: AppColors.accent,
                        onPrimary: Colors.white,
                        surface: AppColors.surface,
                        onSurface: AppColors.textPrimary,
                      ),
                    ),
                    child: child!,
                  );
                },
              );
              if (selected != null && context.mounted) {
                final newIso = AppDateUtils.toIsoDate(selected);
                context.push('/checkin?date=$newIso');
              }
            },
            tooltip: 'Backfill Missed Date',
          ),
          IconButton(
            icon: const Icon(LucideIcons.plusCircle, color: AppColors.accentLight, size: 22),
            onPressed: () {
              AppHaptics.lightImpact();
              context.push('/checkin?date=${AppDateUtils.todayIso}');
            },
            tooltip: 'Log Today',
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
                  'Could not load check-in history',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => notifier.refresh(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (state) {
          final checkIns = state.checkIns;
          if (checkIns.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: P70Card(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.accentMuted,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(LucideIcons.calendar, color: AppColors.accentLight, size: 36),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No Daily Logs Yet',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Complete your first daily check-in to begin building your accountability history.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () => context.push('/checkin?date=${AppDateUtils.todayIso}'),
                        icon: const Icon(LucideIcons.plus, size: 18),
                        label: const Text('Log Today’s Check-in'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: AppColors.textPrimary,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => notifier.refresh(),
            color: AppColors.accent,
            backgroundColor: AppColors.surface,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                // 1. GitHub-Style Identity Timeline Contribution Heatmap
                IdentityTimelineWidget(
                  checkIns: checkIns,
                  onDaySelected: (checkIn) => _showDayDetailModal(context, checkIn),
                ),
                const SizedBox(height: 24),

                Text(
                  'DAILY AUDIT TRAIL',
                  style: TextStyle(fontFamily: 'Outfit', fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                    color: AppColors.darkTextMuted,
                  ),
                ),
                const SizedBox(height: 12),

                // 2. Chronological list of check-ins
                ...checkIns.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CheckInListTile(
                      checkIn: item,
                      onTap: () => context.push('/checkin?date=${item.date}'),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}
