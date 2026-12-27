import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/dates.dart';
import '../core/logic.dart';
import '../core/plan.dart';
import '../core/theme.dart';
import '../core/units.dart';
import '../data/database.dart';
import '../data/providers.dart';
import '../widgets/common.dart';
import '../widgets/depth.dart';

class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  int _window = 30;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).value;
    final days = ref.watch(daysProvider).value;
    if (profile == null || days == null) return const Loading();
    final unit = profile.unit;
    final gain = profile.gaining;
    final trend = trendOf(days);
    final arrival = trend?.arrival(profile.goalKg, gain: gain);
    final weighed = [for (final d in days) if (d.weightKg != null) d];
    final shown = _window == 0 ? weighed : [for (final d in lastDays(days, _window)) if (d.weightKg != null) d];
    final rates = habitRates(lastDays(days, 30), profile.plan);

    String signed(double kg) => '${kg > 0.04 ? '+' : kg < -0.04 ? '−' : ''}${unit.format(kg.abs())}';

    final panels = <Widget>[
      Panel(
        color: AppColors.cream,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              weighed.isEmpty ? 'Your weight' : '${unit.format(((gain ? -1 : 1) * (profile.startKg - weighed.last.weightKg!)).clamp(0, 999))} ${gain ? 'gained' : 'lost'} so far',
              style: display(25, color: AppColors.ink),
            ),
            const SizedBox(height: 12),
            Theme(
              data: appTheme(Brightness.light),
              child: SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 30, label: Text('Month')),
                  ButtonSegment(value: 90, label: Text('3 months')),
                  ButtonSegment(value: 0, label: Text('All')),
                ],
                selected: {_window},
                onSelectionChanged: (s) => setState(() => _window = s.first),
              ),
            ),
            const SizedBox(height: 18),
            if (shown.length < 2)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(child: Text('Two weigh-ins and your chart starts here.', textAlign: TextAlign.center, style: body(16, color: AppColors.ink))),
              )
            else
              SizedBox(height: 230, child: _WeightChart(shown, unit, profile.goalKg, trend)),
          ],
        ),
      ),
      Panel(
        color: AppColors.green,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(trend == null ? 'No trend yet' : '${signed(trend.perWeek)} a week', style: display(25, color: AppColors.ink)),
            const SizedBox(height: 6),
            Text(
              trend == null
                  ? 'Weigh in three times over at least five days.'
                  : arrival == null
                      ? 'Your four-week trend is not heading to ${unit.format(profile.goalKg)} yet.'
                      : 'At this pace you reach ${unit.format(profile.goalKg)} around ${DateFormat('d MMMM y').format(arrival)}.',
              style: body(16, color: AppColors.ink),
            ),
          ],
        ),
      ),
      Tile(child: _Compare(days, unit)),
      if (rates.isNotEmpty)
        Panel(
          color: AppColors.blue,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Habits, last 30 days', style: display(23, color: AppColors.ink)),
              for (final r in rates) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: Text(r.habit.label, style: body(16, color: AppColors.ink, weight: FontWeight.w600))),
                    Text('${(r.rate * 100).round()}%', style: display(17, color: AppColors.ink)),
                  ],
                ),
                const SizedBox(height: 5),
                _Bar(r.rate),
              ],
            ],
          ),
        ),
      if (profile.plan.allTrackers.any((t) => t.kind == TrackerKind.number)) Tile(child: _TrackerChart(days, profile.plan)),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress'),
        actions: [
          TextButton.icon(onPressed: () => context.push('/history'), icon: const Icon(LucideIcons.calendarDays, size: 20), label: const Text('Calendar')),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          for (final (i, p) in panels.indexed) Padding(padding: const EdgeInsets.only(bottom: 16), child: Entrance(index: i, child: p)),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final double value;

  const _Bar(this.value);

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value),
          duration: Duration(milliseconds: reduceMotion(context) ? 0 : 900),
          curve: Curves.easeOutCubic,
          builder: (_, v, __) => LinearProgressIndicator(value: v, minHeight: 14, color: AppColors.ink, backgroundColor: const Color(0x33FFFFFF)),
        ),
      );
}

class _WeightChart extends StatelessWidget {
  final List<DayLog> days;
  final WeightUnit unit;
  final double goalKg;
  final Trend? trend;

  const _WeightChart(this.days, this.unit, this.goalKg, this.trend);

  @override
  Widget build(BuildContext context) {
    final first = dateOf(days.first.date);
    final spots = [for (final d in days) FlSpot(daysBetween(first, dateOf(d.date)).toDouble(), unit.fromKg(d.weightKg!))];
    final values = spots.map((s) => s.y);
    final low = values.reduce((a, b) => a < b ? a : b);
    final high = values.reduce((a, b) => a > b ? a : b);
    final goal = unit.fromKg(goalKg);
    // Show the goal line once it is near enough not to flatten the chart.
    final room = (high - low).clamp(2, 999);
    final nearGoal = low - goal < room && goal - high < room;
    final step = [1, 2, 5, 10, 20, 50].firstWhere((s) => (high - low + 1) / s <= 4, orElse: () => 100).toDouble();
    final minY = (((nearGoal && goal < low ? goal : low) - 0.3) / step).floor() * step;
    final maxY = (((nearGoal && goal > high ? goal : high) + 0.3) / step).ceil() * step;
    final span = spots.last.x == 0 ? 1.0 : spots.last.x;
    final small = body(13, color: const Color(0xFF4A4F5C), weight: FontWeight.w600);
    final t = trend;
    final trendStart = span - 27 < 0 ? 0.0 : span - 27;
    double trendAt(double x) => unit.fromKg(t!.level + t.perWeek / 7 * (x - span));

    return LineChart(
      duration: Duration(milliseconds: reduceMotion(context) ? 0 : 400),
      LineChartData(
        minX: 0,
        maxX: span,
        minY: minY,
        maxY: maxY,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(drawVerticalLine: false, horizontalInterval: step, getDrawingHorizontalLine: (_) => const FlLine(color: Color(0xFFE6D6B8), strokeWidth: 1)),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 36, interval: step, getTitlesWidget: (v, _) => Text(v.toStringAsFixed(0), style: small))),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              interval: span,
              getTitlesWidget: (v, m) => SideTitleWidget(
                meta: m,
                fitInside: SideTitleFitInsideData.fromTitleMeta(m, distanceFromEdge: 0),
                child: Text(DateFormat('d MMM').format(addDays(first, v.round())), style: small),
              ),
            ),
          ),
        ),
        extraLinesData: ExtraLinesData(horizontalLines: [
          if (nearGoal && goal >= minY && goal <= maxY)
            HorizontalLine(
              y: goal,
              color: const Color(0xFF0F8F63),
              strokeWidth: 2,
              dashArray: [6, 5],
              label: HorizontalLineLabel(show: true, alignment: Alignment.topLeft, style: small.copyWith(color: const Color(0xFF0B6B4A)), labelResolver: (_) => 'Goal'),
            ),
        ]),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipColor: (_) => AppColors.ink,
            getTooltipItems: (touched) => [
              for (final s in touched)
                s.barIndex == 0
                    ? LineTooltipItem('${s.y.toStringAsFixed(1)} ${unit.name}\n${DateFormat('d MMM').format(addDays(first, s.x.round()))}', body(14, color: Colors.white))
                    : null,
            ],
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            color: AppColors.violet,
            barWidth: 4,
            isStrokeCapRound: true,
            dotData: FlDotData(show: spots.length <= 31),
            belowBarData: BarAreaData(show: true, color: AppColors.violet.withValues(alpha: 0.13)),
          ),
          if (t != null)
            LineChartBarData(
              spots: [FlSpot(trendStart, trendAt(trendStart).clamp(minY, maxY)), FlSpot(span, trendAt(span).clamp(minY, maxY))],
              color: AppColors.ink,
              barWidth: 2.5,
              dashArray: [3, 7],
              dotData: const FlDotData(show: false),
            ),
        ],
      ),
    );
  }
}

/// This week next to last week.
class _Compare extends StatelessWidget {
  final List<DayLog> days;
  final WeightUnit unit;

  const _Compare(this.days, this.unit);

  @override
  Widget build(BuildContext context) {
    final a = lastDays(days, 7);
    final b = lastDays(days, 7, skip: 7);
    String mean(List<DayLog> d, num? Function(DayLog) f, String Function(double) show) {
      final v = averageOf([for (final x in d) if (f(x) case final n? when n > 0) n]);
      return v == null ? '-' : show(v);
    }

    final rows = <(String, num? Function(DayLog), String Function(double))>[
      ('Weight', (d) => d.weightKg, unit.format),
      ('Score', (d) => d.score, (v) => v.toStringAsFixed(0)),
      ('Steps', (d) => d.stepCount, (v) => v.toStringAsFixed(0)),
      ('Water', (d) => d.waterLitres, (v) => '${v.toStringAsFixed(1)} L'),
      ('Sleep', (d) => d.sleepHours, (v) => '${v.toStringAsFixed(1)} h'),
    ];
    final muted = body(14, color: Theme.of(context).colorScheme.onSurfaceVariant);
    TableRow row(Widget x, Widget y, Widget z) => TableRow(children: [
          for (final w in [x, y, z]) Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: w),
        ]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Daily averages', style: display(22)),
        const SizedBox(height: 8),
        Table(
          columnWidths: const {0: FlexColumnWidth(1), 1: FlexColumnWidth(1.2), 2: FlexColumnWidth(1.2)},
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            row(const SizedBox(), Text('Last 7 days', style: muted), Text('Week before', style: muted)),
            for (final (label, f, show) in rows)
              row(Text(label, style: body(16)), Text(mean(a, f, show), style: display(17)), Text(mean(b, f, show), style: body(16, color: muted.color))),
          ],
        ),
      ],
    );
  }
}

/// Any tracked amount over its last 14 entries.
class _TrackerChart extends StatefulWidget {
  final List<DayLog> days;
  final Plan plan;

  const _TrackerChart(this.days, this.plan);

  @override
  State<_TrackerChart> createState() => _TrackerChartState();
}

class _TrackerChartState extends State<_TrackerChart> {
  String? _id;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final trackers = [for (final t in widget.plan.allTrackers) if (t.kind == TrackerKind.number) t];
    final t = trackers.firstWhere((t) => t.id == _id, orElse: () => trackers.first);
    var points = [
      for (final d in widget.days)
        if (d.number(t.id) case final v?) (date: dateOf(d.date), value: v),
    ];
    if (points.length > 14) points = points.sublist(points.length - 14);
    final top = [t.goal ?? 0.0, 1.0, for (final p in points) p.value].reduce((a, b) => a > b ? a : b);
    final small = body(13, color: scheme.onSurfaceVariant, weight: FontWeight.w600);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your trackers', style: display(22)),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final x in trackers)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(label: Text(x.label), selected: x.id == t.id, onSelected: (_) => setState(() => _id = x.id)),
              ),
          ]),
        ),
        const SizedBox(height: 14),
        if (points.isEmpty)
          Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Text('Nothing logged for this yet.', style: body(16, color: scheme.onSurfaceVariant)))
        else ...[
          Text('Latest ${t.format(points.last.value)}. Average ${t.format(averageOf(points.map((p) => p.value))!)}.', style: body(16)),
          const SizedBox(height: 14),
          SizedBox(
            height: 150,
            child: BarChart(
              duration: Duration(milliseconds: reduceMotion(context) ? 0 : 400),
              BarChartData(
                maxY: top * 1.12,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                extraLinesData: ExtraLinesData(horizontalLines: [
                  if (t.goal != null)
                    HorizontalLine(
                      y: t.goal!,
                      color: scheme.onSurface,
                      strokeWidth: 1.5,
                      dashArray: [6, 5],
                    ),
                ]),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  leftTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      getTitlesWidget: (v, m) => SideTitleWidget(meta: m, child: Text('${points[v.toInt()].date.day}', style: small)),
                    ),
                  ),
                ),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    getTooltipColor: (_) => AppColors.ink,
                    getTooltipItem: (g, _, rod, __) => BarTooltipItem('${t.format(rod.toY)}\n${DateFormat('d MMM').format(points[g.x].date)}', body(14, color: Colors.white)),
                  ),
                ),
                barGroups: [
                  for (final (i, p) in points.indexed)
                    BarChartGroupData(x: i, barRods: [
                      BarChartRodData(toY: p.value, width: 13, borderRadius: const BorderRadius.vertical(top: Radius.circular(5)), color: t.goal == null || t.kept(p.value) ? const Color(0xFF2BB88A) : AppColors.blue),
                    ]),
                ],
              ),
            ),
          ),
          if (t.goal != null) Text('Dashed line: ${t.atMost ? 'limit' : 'goal'} of ${t.format(t.goal!)}. Green bars kept it.', style: small),
        ],
      ],
    );
  }
}
