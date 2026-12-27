import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/p70_app_bar.dart';
import '../state/progress_notifier.dart';
import 'widgets/weight_chart.dart';
import 'widgets/timeline_selector.dart';
import 'widgets/stats_grid.dart';
import 'widgets/trend_insight_card.dart';
import 'widgets/second_brain_insights_card.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(progressProvider);
    final notifier = ref.read(progressProvider.notifier);

    return Scaffold(
      appBar: P70AppBar(
        title: 'Progress Analytics',
        subtitle: '82 kg → 70 kg Journey',
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.refreshCw, color: AppColors.textSecondary, size: 20),
            onPressed: () => notifier.refresh(),
            tooltip: 'Refresh',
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
                  'Could not load progress data',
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
          return RefreshIndicator(
            onRefresh: () => notifier.refresh(),
            color: AppColors.accent,
            backgroundColor: AppColors.surface,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                // 1. Timeline Selector Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'WEIGHT TRAJECTORY',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.textTertiary,
                            letterSpacing: 1.0,
                          ),
                    ),
                    TimelineSelector(
                      currentFilter: state.filter,
                      onSelected: (filter) => notifier.setFilter(filter),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // 2. Interactive fl_chart LineChart
                WeightChartWidget(
                  points: state.chartPoints,
                  targetWeightKg: state.targetWeightKg,
                ),
                const SizedBox(height: 24),

                // 3. Second Brain AI Insights (Why did weight change & Future Self)
                SecondBrainInsightsCard(
                  weightChangeReason: state.weightChangeReason,
                  futureSelfDate: state.futureSelfDate,
                  averageIntegrityScore: state.averageIntegrityScore,
                  totalCravingsResisted: state.totalCravingsResisted,
                  targetWeightKg: state.targetWeightKg,
                ),
                const SizedBox(height: 24),

                // 4. Regression Trend Card
                TrendInsightCard(
                  trend: state.trend,
                  startWeightKg: state.startWeightKg,
                  currentWeightKg: state.currentWeightKg,
                  targetWeightKg: state.targetWeightKg,
                ),
                const SizedBox(height: 24),

                // 5. Detailed Calculations Grid
                Text(
                  'DETERMINISTIC PROGRESS METRICS',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.textTertiary,
                        letterSpacing: 1.0,
                      ),
                ),
                const SizedBox(height: 12),
                ProgressStatsGrid(
                  totalLostKg: state.totalLostKg,
                  remainingKg: (state.currentWeightKg - state.targetWeightKg).clamp(0.0, 100.0),
                  streak: state.streak,
                  consistency: state.habitConsistency,
                  weeklyAvgLossKg: state.weeklyAvgLossKg,
                  projectedDate: state.trend.projectedCompletionDate,
                  targetWeightKg: state.targetWeightKg,
                ),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }
}
