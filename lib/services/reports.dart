import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/dates.dart';
import '../core/logic.dart';
import '../core/profile.dart';
import '../data/database.dart';

String csvOf(List<DayLog> days, Profile profile) {
  String cell(Object? v) {
    var s = '${v ?? ''}';
    // A leading formula character would run as code when opened in a spreadsheet.
    if (v is String && RegExp(r'^[=+\-@\t\r]').hasMatch(s)) s = "'$s";
    return s.contains(RegExp('[",\r\n]')) ? '"${s.replaceAll('"', '""')}"' : s;
  }

  final u = profile.unit;
  final trackers = {for (final d in days) for (final t in d.dayPlan.trackers) t.id: t}.values.toList();
  return [
    ['Date', 'Weight (${u.name})', 'Score', 'Habits kept', 'Steps', 'Water (L)', 'Sleep (h)', 'Calories', 'Waist (cm)', 'Cravings resisted', 'Rest day', 'Mood', 'Notes',
     for (final t in trackers) t.unit.isEmpty ? t.label : '${t.label} (${t.unit})'],
    for (final d in days)
      [
        d.date,
        d.weightKg == null ? null : num.parse(u.number(d.weightKg!)),
        d.score,
        [for (final h in d.dayPlan.habits) if (d.done.contains(h.id)) h.label].join('; '),
        d.stepCount, d.waterLitres, d.sleepHours, d.calories, d.waistCm, d.cravingsResistedCount,
        d.restDay ? 'yes' : 'no', d.mood == 0 ? null : d.mood, d.notes,
        for (final t in trackers) d.number(t.id) ?? d.answer(t.id),
      ],
  ].map((row) => row.map(cell).join(',')).join('\r\n');
}

/// A one-page summary of the last [window] days, for the user or their doctor.
Future<Uint8List> pdfOf(List<DayLog> all, Profile profile, {int window = 30}) async {
  final font = pw.Font.ttf(await rootBundle.load('assets/fonts/Outfit.ttf'));
  final days = lastDays(all, window);
  final u = profile.unit;
  final weights = [for (final d in days) if (d.weightKg != null) d.weightKg!];
  final trend = trendOf(all);
  final arrival = trend?.arrival(profile.goalKg);
  final date = DateFormat('d MMM yyyy');
  String avg(Iterable<num> v, int decimals, String unit) => switch (averageOf(v)) {
        null => '-',
        final a => '${a.toStringAsFixed(decimals)}$unit',
      };

  final facts = {
    'Weight now': weights.isEmpty ? '-' : u.format(weights.last),
    'BMI': weights.isEmpty ? '-' : '${bmiOf(weights.last, profile.heightCm).toStringAsFixed(1)} (${bmiLabel(bmiOf(weights.last, profile.heightCm)).toLowerCase()})',
    'Change': weights.length < 2 ? '-' : u.format(weights.last - weights.first),
    'Goal': u.format(profile.goalKg),
    'Trend a week': trend == null ? '-' : u.format(trend.perWeek),
    'Expected at goal': arrival == null ? '-' : date.format(arrival),
    'Average score': avg(days.map((d) => d.score), 0, ''),
    'Average steps': avg(days.map((d) => d.stepCount).where((v) => v > 0), 0, ''),
    'Average sleep': avg(days.map((d) => d.sleepHours).where((v) => v > 0), 1, ' h'),
  };

  final doc = pw.Document(theme: pw.ThemeData.withFont(base: font, bold: font));
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(40),
    build: (_) => [
      pw.Text(profile.name.isEmpty ? 'Weight report' : 'Weight report for ${profile.name}', style: const pw.TextStyle(fontSize: 26)),
      pw.SizedBox(height: 4),
      pw.Text('${date.format(addDays(clock(), -window + 1))} to ${date.format(clock())}, ${days.length} days logged', style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
      pw.SizedBox(height: 20),
      pw.Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final MapEntry(:key, :value) in facts.entries)
            pw.Container(
              width: 121,
              padding: const pw.EdgeInsets.all(10),
              decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFFFF4E0), borderRadius: pw.BorderRadius.all(pw.Radius.circular(8))),
              child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                pw.Text(key, style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                pw.SizedBox(height: 3),
                pw.Text(value, style: const pw.TextStyle(fontSize: 16)),
              ]),
            ),
        ],
      ),
      pw.SizedBox(height: 22),
      if (days.isEmpty)
        pw.Text('Nothing logged in this period.')
      else
        pw.TableHelper.fromTextArray(
          headers: ['Date', 'Weight', 'Score', 'Steps', 'Water', 'Sleep'],
          data: [
            for (final d in days.reversed)
              [d.date, d.weightKg == null ? '-' : u.format(d.weightKg!), '${d.score}', '${d.stepCount}', '${d.waterLitres.toStringAsFixed(1)} L', '${d.sleepHours.toStringAsFixed(1)} h'],
          ],
          cellStyle: const pw.TextStyle(fontSize: 10),
          headerStyle: const pw.TextStyle(fontSize: 10, color: PdfColors.white),
          headerDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFF10141C)),
          border: const pw.TableBorder(horizontalInside: pw.BorderSide(color: PdfColors.grey300, width: 0.5)),
        ),
    ],
  ));
  return doc.save();
}
