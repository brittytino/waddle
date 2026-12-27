import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../database/app_database.dart';
import 'insights_engine.dart';

/// Local offline-first PDF generator for Project 70 (Version 3) reports.
class PdfExportService {
  PdfExportService._();

  static pw.PageTheme _buildTheme() {
    return pw.PageTheme(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
    );
  }

  static pw.Widget _buildHeader(String reportTitle) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'PROJECT 70 — PERSONAL OPERATING SYSTEM',
          style: pw.TextStyle(
            fontSize: 10,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.grey700,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          reportTitle.toUpperCase(),
          style: pw.TextStyle(
            fontSize: 22,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.black,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'Project 70 • Deterministic Verification • Quantitative Self-Transformation',
          style: pw.TextStyle(
            fontSize: 11,
            color: PdfColors.grey800,
          ),
        ),
        pw.SizedBox(height: 12),
        pw.Divider(color: PdfColors.amber800, thickness: 2),
        pw.SizedBox(height: 12),
      ],
    );
  }

  static pw.Widget _buildMetricCard(String label, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
        border: pw.Border.all(color: PdfColors.grey400, width: 0.5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label.toUpperCase(),
            style: pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildCheckInTable(List<CheckIn> checkins) {
    final sorted = List<CheckIn>.from(checkins)
      ..sort((a, b) => b.date.compareTo(a.date));
    final displayList = sorted.take(14).toList();

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'RECENT AUDIT RECORD (LAST ${displayList.length} LOGS)',
          style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 8),
        pw.Table.fromTextArray(
          headers: ['Date', 'Weight (kg)', 'Gym', 'Zero Sugar', 'Sleep (h)', 'Integrity'],
          data: displayList.map((c) {
            return [
              c.date,
              c.weightKg != null ? c.weightKg!.toStringAsFixed(1) : '-',
              c.gymAttended.toUpperCase(),
              c.avoidedSugar ? 'YES' : 'NO',
              c.sleepHours.toStringAsFixed(1),
              '${c.integrityScore}/100',
            ];
          }).toList(),
          headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey900),
          cellStyle: const pw.TextStyle(fontSize: 9),
          cellAlignment: pw.Alignment.centerLeft,
          cellPadding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
        ),
      ],
    );
  }

  /// Exports a Weekly Factual Report as a PDF document.
  static Future<Uint8List> generateWeeklyPdfBytes(
    DeterministicWeeklyReport report,
    List<CheckIn> checkins,
  ) async {
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageTheme: _buildTheme(),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader('7-Day Factual Weekly Report'),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Expanded(child: _buildMetricCard('Avg Weight', '${report.averageWeightKg.toStringAsFixed(1)} kg')),
                  pw.SizedBox(width: 8),
                  pw.Expanded(child: _buildMetricCard('Net 7d Change', '${report.netChangeKg >= 0 ? '+' : ''}${report.netChangeKg.toStringAsFixed(1)} kg')),
                  pw.SizedBox(width: 8),
                  pw.Expanded(child: _buildMetricCard('Workout Consistency', '${report.workoutPercent.toStringAsFixed(0)}%')),
                ],
              ),
              pw.SizedBox(height: 12),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Expanded(child: _buildMetricCard('Diet Discipline', '${report.dietPercent.toStringAsFixed(0)}%')),
                  pw.SizedBox(width: 8),
                  pw.Expanded(child: _buildMetricCard('Avg Sleep', '${report.averageSleepHours.toStringAsFixed(1)} h')),
                  pw.SizedBox(width: 8),
                  pw.Expanded(child: _buildMetricCard('Integrity Avg', '${report.integrityAverage.toStringAsFixed(0)}/100')),
                ],
              ),
              pw.SizedBox(height: 24),
              pw.Text(
                'FACTUAL PATTERN AUDIT',
                style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                '• Highest Integrity Day: ${report.bestDay}\n'
                '• Needs Attention Day: ${report.worstDay}\n'
                '• Most Common Missed Action: ${report.mostCommonMissedHabit}\n'
                '• Longest Study Session Logged: ${report.longestStudySession.toStringAsFixed(1)} hours',
                style: const pw.TextStyle(fontSize: 10, lineSpacing: 4),
              ),
              pw.SizedBox(height: 24),
              _buildCheckInTable(checkins),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  /// Exports a Monthly Factual Report as a PDF document.
  static Future<Uint8List> generateMonthlyPdfBytes(
    DeterministicMonthlyReport report,
    List<CheckIn> checkins,
  ) async {
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageTheme: _buildTheme(),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader('${report.monthLabel} Comparative Report'),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Expanded(child: _buildMetricCard('Current Avg', '${report.currentAvgWeightKg.toStringAsFixed(1)} kg')),
                  pw.SizedBox(width: 8),
                  pw.Expanded(child: _buildMetricCard('Prev Avg', '${report.previousAvgWeightKg.toStringAsFixed(1)} kg')),
                  pw.SizedBox(width: 8),
                  pw.Expanded(child: _buildMetricCard('Regression Velocity', '${report.weightVelocityKgPerWeek.toStringAsFixed(2)} kg/wk')),
                ],
              ),
              pw.SizedBox(height: 12),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Expanded(child: _buildMetricCard('Habit Adherence', '${report.habitConsistencyPercent.toStringAsFixed(0)}%')),
                  pw.SizedBox(width: 8),
                  pw.Expanded(child: _buildMetricCard('Workouts Done', '${report.totalWorkouts}')),
                  pw.SizedBox(width: 8),
                  pw.Expanded(child: _buildMetricCard('Projected Goal Date', report.projectedCompletionDateFormatted)),
                ],
              ),
              pw.SizedBox(height: 24),
              pw.Text(
                'COMPARATIVE MEASURABLE EVIDENCE',
                style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                '• Improvement Evidence: ${report.improvementSummary}\n'
                '• Attention Required: ${report.regressionSummary}\n'
                '• BMI Change vs Previous Month: ${report.bmiChange >= 0 ? '+' : ''}${report.bmiChange.toStringAsFixed(1)}\n'
                '• Top Advancing Habit: ${report.mostImprovedMetric}',
                style: const pw.TextStyle(fontSize: 10, lineSpacing: 4),
              ),
              pw.SizedBox(height: 24),
              _buildCheckInTable(checkins),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  /// Exports an All-Time Journey Report as a PDF document.
  static Future<Uint8List> generateOverallPdfBytes(
    DeterministicOverallReport report,
    List<CheckIn> checkins,
  ) async {
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageTheme: _buildTheme(),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader(report.journeyLabel),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Expanded(child: _buildMetricCard('Start Weight', '${report.baselineWeightKg.toStringAsFixed(1)} kg')),
                  pw.SizedBox(width: 8),
                  pw.Expanded(child: _buildMetricCard('Current Weight', '${report.currentWeightKg.toStringAsFixed(1)} kg')),
                  pw.SizedBox(width: 8),
                  pw.Expanded(child: _buildMetricCard('Total Lost', '${report.totalLostKg.toStringAsFixed(1)} kg')),
                ],
              ),
              pw.SizedBox(height: 12),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Expanded(child: _buildMetricCard('Progress', '${report.progressPercent.toStringAsFixed(1)}%')),
                  pw.SizedBox(width: 8),
                  pw.Expanded(child: _buildMetricCard('Current BMI', '${report.currentBmi.toStringAsFixed(1)} (${report.bmiClassificationWHO})')),
                  pw.SizedBox(width: 8),
                  pw.Expanded(child: _buildMetricCard('Days Logged', '${report.totalDaysLogged}')),
                ],
              ),
              pw.SizedBox(height: 24),
              pw.Text(
                'JOURNEY VELOCITY & FORECAST AUDIT',
                style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                '• Overall Discipline Consistency: ${report.overallConsistencyPercent.toStringAsFixed(0)}%\n'
                '• Linear Regression Target Date: ${report.forecastDateFormatted}\n'
                '• Mathematical Status: ${report.longTermTrendSummary}',
                style: const pw.TextStyle(fontSize: 10, lineSpacing: 4),
              ),
              pw.SizedBox(height: 24),
              _buildCheckInTable(checkins),
            ],
          );
        },
      ),
    );

    return doc.save();
  }

  /// Opens the native share/print dialog with the generated PDF bytes.
  static Future<void> sharePdf(Uint8List bytes, String filename) async {
    await Printing.sharePdf(bytes: bytes, filename: filename);
  }
}
