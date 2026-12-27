import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/services/insights_engine.dart';
import '../../../../core/services/pdf_export_service.dart';
import '../../checkin/data/checkin_repository.dart';
import '../../../../core/database/database_providers.dart';
import '../../../../core/utils/date_utils.dart';

part 'insights_notifier.g.dart';

class InsightsScreenState {
  final DeterministicDailyReport dailyReport;
  final DeterministicWeeklyReport weeklyReport;
  final DeterministicMonthlyReport monthlyReport;
  final DeterministicQuarterlyReport quarterlyReport;
  final DeterministicOverallReport overallReport;
  final int totalEntries;
  final bool isExporting;
  final String? exportMessage;

  const InsightsScreenState({
    required this.dailyReport,
    required this.weeklyReport,
    required this.monthlyReport,
    required this.quarterlyReport,
    required this.overallReport,
    required this.totalEntries,
    this.isExporting = false,
    this.exportMessage,
  });

  InsightsScreenState copyWith({
    DeterministicDailyReport? dailyReport,
    DeterministicWeeklyReport? weeklyReport,
    DeterministicMonthlyReport? monthlyReport,
    DeterministicQuarterlyReport? quarterlyReport,
    DeterministicOverallReport? overallReport,
    int? totalEntries,
    bool? isExporting,
    String? exportMessage,
  }) {
    return InsightsScreenState(
      dailyReport: dailyReport ?? this.dailyReport,
      weeklyReport: weeklyReport ?? this.weeklyReport,
      monthlyReport: monthlyReport ?? this.monthlyReport,
      quarterlyReport: quarterlyReport ?? this.quarterlyReport,
      overallReport: overallReport ?? this.overallReport,
      totalEntries: totalEntries ?? this.totalEntries,
      isExporting: isExporting ?? this.isExporting,
      exportMessage: exportMessage ?? this.exportMessage,
    );
  }
}

@riverpod
class InsightsNotifier extends _$InsightsNotifier {
  @override
  Future<InsightsScreenState> build() async {
    return _calculateReports();
  }

  Future<InsightsScreenState> _calculateReports() async {
    final allCheckIns = await ref.watch(watchAllCheckInsProvider.future);
    final settings = await ref.watch(watchAllSettingsProvider.future);
    final heightCm = double.tryParse(settings['height_cm'] ?? '175.0') ?? 175.0;
    final startWeightKg = double.tryParse(settings['start_weight_kg'] ?? '80.0') ?? 80.0;
    final targetWeightKg = double.tryParse(settings['target_weight_kg'] ?? '70.0') ?? 70.0;
    final targetDateIso = settings['target_date_iso'] ?? '2026-12-31';

    final todayIso = AppDateUtils.todayIso;
    final today = allCheckIns.where((c) => c.date == todayIso).firstOrNull;

    final daily = InsightsEngine.generateDailyReport(allCheckIns, today);
    final weekly = InsightsEngine.generateWeeklyReport(allCheckIns);
    final monthly = InsightsEngine.generateMonthlyReport(
      allCheckIns,
      heightCm,
      targetWeightKg: targetWeightKg,
      targetDateIso: targetDateIso,
    );
    final quarterly = InsightsEngine.generateQuarterlyReport(
      allCheckIns,
      targetWeightKg: targetWeightKg,
    );
    final overall = InsightsEngine.generateOverallReport(
      allCheckIns,
      baselineWeightKg: startWeightKg,
      targetWeightKg: targetWeightKg,
      heightCm: heightCm,
      targetDateIso: targetDateIso,
    );

    return InsightsScreenState(
      dailyReport: daily,
      weeklyReport: weekly,
      monthlyReport: monthly,
      quarterlyReport: quarterly,
      overallReport: overall,
      totalEntries: allCheckIns.length,
    );
  }

  Future<String> exportReportCsv() async {
    state = AsyncValue.data(state.requireValue.copyWith(
      isExporting: true,
      exportMessage: 'Generating CSV report...',
    ));
    try {
      final checkinRepo = ref.read(checkinRepositoryProvider);
      final all = await checkinRepo.getAllCheckIns();

      final buffer = StringBuffer();
      buffer.writeln(
        'Date,WeightKg,GymAttended,WorkoutType,CardioDone,StepCount,WorkoutDone,AvoidedSugar,AvoidedJunk,AvoidedBiryaniFastFood,AvoidedPorno,NoInstagram,NoReelsShorts,NoDoomScrolling,StudyHours,DdiaMins,LeetcodeCompleted,IntegrityScore,InRecoveryMode,CravingsResistedCount,DailyConversationAnswer,Productivity,WaterLitres,SleepHours,Mood,IsBootstrapRecord,Notes',
      );

      for (final c in all) {
        buffer.writeln(
          '${c.date},${c.weightKg ?? ""},${c.gymAttended},"${c.workoutType}",${c.cardioDone},${c.stepCount},${c.workoutDone},${c.avoidedSugar},${c.avoidedJunk},${c.avoidedBiryaniFastFood},${c.avoidedPorno},${c.noInstagram},${c.noReelsShorts},${c.noDoomScrolling},${c.studyHours},${c.ddiaMins},${c.leetcodeCompleted},${c.integrityScore},${c.inRecoveryMode},${c.cravingsResistedCount},"${(c.dailyConversationAnswer ?? "").replaceAll('"', '""')}",${c.productivity},${c.waterLitres},${c.sleepHours},${c.mood},${c.isBootstrapRecord},"${(c.notes ?? "").replaceAll('"', '""')}"',
        );
      }

      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/project70_report_${DateTime.now().millisecondsSinceEpoch}.csv');
      await file.writeAsString(buffer.toString());

      state = AsyncValue.data(state.requireValue.copyWith(
        isExporting: false,
        exportMessage: 'CSV exported to ${file.path}',
      ));
      return file.path;
    } catch (e) {
      state = AsyncValue.data(state.requireValue.copyWith(
        isExporting: false,
        exportMessage: 'Export failed: $e',
      ));
      return '';
    }
  }

  Future<String> exportWeeklyMarkdownReport() async {
    state = AsyncValue.data(state.requireValue.copyWith(
      isExporting: true,
      exportMessage: 'Generating Weekly Summary Report...',
    ));
    try {
      final rep = state.requireValue.weeklyReport;
      final md = '''# Project 70 — Weekly Factual Summary Report
**Period**: ${rep.weekLabel}

## Overview
- **Average Weight**: ${rep.averageWeightKg.toStringAsFixed(1)} kg (${rep.netChangeKg >= 0 ? '+' : ''}${rep.netChangeKg.toStringAsFixed(1)} kg net change)
- **Workout Consistency**: ${rep.workoutPercent.toStringAsFixed(0)}%
- **Dietary Discipline**: ${rep.dietPercent.toStringAsFixed(0)}%
- **Digital Discipline**: ${rep.digitalDisciplinePercent.toStringAsFixed(0)}%

## Averages & Key Metrics
- **Average Sleep**: ${rep.averageSleepHours.toStringAsFixed(1)} hours/night
- **Average Water**: ${rep.averageWaterLitres.toStringAsFixed(1)} L/day
- **Average Study Hours**: ${rep.averageStudyHours.toStringAsFixed(1)} hours/day
- **Average Integrity Score**: ${rep.integrityAverage} / 100

## Patterns Observed
- **Best Performing Day**: ${rep.bestDay}
- **Worst Performing Day**: ${rep.worstDay}
- **Most Frequently Missed Habit**: ${rep.mostCommonMissedHabit}
- **Longest Focused Session**: ${rep.longestStudySession.toStringAsFixed(1)} hours
''';

      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/project70_weekly_report.md');
      await file.writeAsString(md);

      state = AsyncValue.data(state.requireValue.copyWith(
        isExporting: false,
        exportMessage: 'Weekly Markdown saved to ${file.path}',
      ));
      return file.path;
    } catch (e) {
      state = AsyncValue.data(state.requireValue.copyWith(
        isExporting: false,
        exportMessage: 'Export failed: $e',
      ));
      return '';
    }
  }

  Future<void> exportWeeklyPdfReport() async {
    state = AsyncValue.data(state.requireValue.copyWith(
      isExporting: true,
      exportMessage: 'Generating Weekly PDF...',
    ));
    try {
      final checkinRepo = ref.read(checkinRepositoryProvider);
      final all = await checkinRepo.getAllCheckIns();
      final bytes = await PdfExportService.generateWeeklyPdfBytes(state.requireValue.weeklyReport, all);
      await PdfExportService.sharePdf(bytes, 'Project70_Weekly_Report.pdf');
      state = AsyncValue.data(state.requireValue.copyWith(
        isExporting: false,
        exportMessage: 'Weekly PDF exported successfully',
      ));
    } catch (e) {
      state = AsyncValue.data(state.requireValue.copyWith(
        isExporting: false,
        exportMessage: 'PDF export failed: $e',
      ));
    }
  }

  Future<void> exportMonthlyPdfReport() async {
    state = AsyncValue.data(state.requireValue.copyWith(
      isExporting: true,
      exportMessage: 'Generating Monthly PDF...',
    ));
    try {
      final checkinRepo = ref.read(checkinRepositoryProvider);
      final all = await checkinRepo.getAllCheckIns();
      final bytes = await PdfExportService.generateMonthlyPdfBytes(state.requireValue.monthlyReport, all);
      await PdfExportService.sharePdf(bytes, 'Project70_Monthly_Report.pdf');
      state = AsyncValue.data(state.requireValue.copyWith(
        isExporting: false,
        exportMessage: 'Monthly PDF exported successfully',
      ));
    } catch (e) {
      state = AsyncValue.data(state.requireValue.copyWith(
        isExporting: false,
        exportMessage: 'PDF export failed: $e',
      ));
    }
  }

  Future<void> exportOverallPdfReport() async {
    state = AsyncValue.data(state.requireValue.copyWith(
      isExporting: true,
      exportMessage: 'Generating Overall PDF...',
    ));
    try {
      final checkinRepo = ref.read(checkinRepositoryProvider);
      final all = await checkinRepo.getAllCheckIns();
      final bytes = await PdfExportService.generateOverallPdfBytes(state.requireValue.overallReport, all);
      await PdfExportService.sharePdf(bytes, 'Project70_Overall_Report.pdf');
      state = AsyncValue.data(state.requireValue.copyWith(
        isExporting: false,
        exportMessage: 'Overall PDF exported successfully',
      ));
    } catch (e) {
      state = AsyncValue.data(state.requireValue.copyWith(
        isExporting: false,
        exportMessage: 'PDF export failed: $e',
      ));
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _calculateReports());
  }
}
