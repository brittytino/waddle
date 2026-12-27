import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/p70_app_bar.dart';
import '../state/insights_notifier.dart';
import 'widgets/daily_report_card.dart';
import 'widgets/weekly_report_card.dart';
import 'widgets/monthly_report_card.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stateAsync = ref.watch(insightsProvider);
    final notifier = ref.read(insightsProvider.notifier);
    final bg = AppColors.getBackground(context);

    return Scaffold(
      backgroundColor: bg,
      appBar: P70AppBar(
        title: 'Factual Reports',
        subtitle: 'Deterministic Mathematical Analysis',
        actions: [
          IconButton(
            icon: Icon(LucideIcons.fileText, color: AppColors.getTextSecondary(context), size: 20),
            onPressed: () => context.push('/settings/reports'),
            tooltip: 'Export Reports',
          ),
          IconButton(
            icon: Icon(LucideIcons.refreshCw, color: AppColors.getTextSecondary(context), size: 20),
            onPressed: () => notifier.refresh(),
            tooltip: 'Refresh Reports',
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
                  'Could not compute reports',
                  style: TextStyle(fontFamily: 'Inter', color: AppColors.getTextPrimary(context),
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: 'Inter', color: AppColors.getTextSecondary(context),
                    fontSize: 12,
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
            backgroundColor: AppColors.getSurface(context),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                DailyReportCard(report: state.dailyReport),
                const SizedBox(height: 24),

                WeeklyReportCard(report: state.weeklyReport),
                const SizedBox(height: 24),

                MonthlyReportCard(report: state.monthlyReport),
                const SizedBox(height: 90),
              ],
            ),
          );
        },
      ),
    );
  }
}
