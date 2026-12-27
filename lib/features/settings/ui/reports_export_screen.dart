import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../insights/state/insights_notifier.dart';

class ReportsExportScreen extends ConsumerWidget {
  const ReportsExportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(insightsProvider).asData?.value;
    final isExporting = state?.isExporting ?? false;
    final msg = state?.exportMessage;

    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: AppBar(
        title: Text(
          'Export Reports',
          style: TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.getBackground(context),
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'EXPORT LOCAL DATA',
              style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.0,
                color: AppColors.getTextSecondary(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Export your complete check-in history and mathematical summaries locally. Zero network transmission.',
              style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                color: AppColors.getTextSecondary(context),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            if (msg != null && msg.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.getSurface(context),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.accent, width: 1),
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.checkCircle2, color: AppColors.accent, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        msg,
                        style: TextStyle(fontFamily: 'Inter', fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.getTextPrimary(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
            _buildExportCard(
              context,
              title: 'Weekly Factual PDF Report',
              subtitle: 'Export 7-day averages, consistency %, best/worst day, and audit table as a PDF document.',
              icon: LucideIcons.fileText,
              onTap: isExporting
                  ? null
                  : () {
                      ref.read(insightsProvider.notifier).exportWeeklyPdfReport();
                    },
            ),
            const SizedBox(height: 16),
            _buildExportCard(
              context,
              title: 'Monthly Comparative PDF Report',
              subtitle: 'Export month-over-month regression velocity, WHO BMI classification, and evidence summaries to PDF.',
              icon: LucideIcons.calendar,
              onTap: isExporting
                  ? null
                  : () {
                      ref.read(insightsProvider.notifier).exportMonthlyPdfReport();
                    },
            ),
            const SizedBox(height: 16),
            _buildExportCard(
              context,
              title: 'Overall Journey PDF Report (82 kg -> 70 kg)',
              subtitle: 'Export all-time journey progress, total lost, consistency audit, and forecast completion date to PDF.',
              icon: LucideIcons.award,
              onTap: isExporting
                  ? null
                  : () {
                      ref.read(insightsProvider.notifier).exportOverallPdfReport();
                    },
            ),
            const SizedBox(height: 16),
            _buildExportCard(
              context,
              title: 'Weekly Factual Markdown Report',
              subtitle: 'Summarizes last 7 days averages, consistency %, best/worst day, and pattern observations in Markdown.',
              icon: LucideIcons.fileCode,
              onTap: isExporting
                  ? null
                  : () {
                      ref.read(insightsProvider.notifier).exportWeeklyMarkdownReport();
                    },
            ),
            const SizedBox(height: 16),
            _buildExportCard(
              context,
              title: 'Full Check-in History (27-Column CSV)',
              subtitle: 'Exports all 27 check-in database columns to a standard CSV file for offline spreadsheet analysis.',
              icon: LucideIcons.table,
              onTap: isExporting
                  ? null
                  : () {
                      ref.read(insightsProvider.notifier).exportReportCsv();
                    },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExportCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(26),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.getSurface(context),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.getBorder(context), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.accentMuted,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.accent, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontFamily: 'Inter', fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.getTextPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontFamily: 'Inter', fontSize: 13,
                      color: AppColors.getTextSecondary(context),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(LucideIcons.download, color: AppColors.getTextSecondary(context), size: 20),
          ],
        ),
      ),
    );
  }
}
