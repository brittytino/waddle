import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/dates.dart';
import '../core/haptics.dart';
import '../core/theme.dart';
import '../core/units.dart';
import '../data/database.dart';
import '../data/providers.dart';
import '../widgets/common.dart';
import '../widgets/depth.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    final days = ref.watch(daysProvider).value;
    if (profile == null || days == null) return const Loading();
    final newest = days.reversed.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            tooltip: 'Log another day',
            icon: const Icon(LucideIcons.calendarPlus),
            onPressed: () async {
              final picked = await showDatePicker(context: context, initialDate: addDays(clock(), -1), firstDate: DateTime(2015), lastDate: clock());
              if (picked != null && context.mounted) context.push('/log/${isoOf(picked)}');
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        itemCount: newest.length + 1,
        itemBuilder: (context, i) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: i == 0
              ? Entrance(child: _Heatmap(days))
              : _DayRow(newest[i - 1], profile.unit),
        ),
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  final DayLog day;
  final WeightUnit unit;

  const _DayRow(this.day, this.unit);

  @override
  Widget build(BuildContext context) {
    final habits = day.dayPlan.habits;
    final kept = habits.where((h) => day.done.contains(h.id)).length;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () => context.push('/log/${day.date}'),
      child: Tile(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: _heat(day.score), borderRadius: BorderRadius.circular(16)),
              child: Text('${day.score}', style: display(20, color: AppColors.ink)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(friendlyDate(day.date), style: display(17)),
                  const SizedBox(height: 2),
                  Text(
                    [if (day.restDay) 'Rest day' else '$kept of ${habits.length} habits', if (day.notes != null) day.notes!].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: body(14, color: muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(day.weightKg == null ? '' : unit.format(day.weightKg!), style: display(17)),
          ],
        ),
      ),
    );
  }
}

/// Light enough for dark text on every step.
Color _heat(int score) => score < 50
    ? Color.lerp(AppColors.red, AppColors.yellow, score / 50)!
    : Color.lerp(AppColors.yellow, AppColors.green, (score - 50) / 50)!;

/// Sixteen weeks of scores, one column a week.
class _Heatmap extends StatelessWidget {
  final List<DayLog> days;

  const _Heatmap(this.days);

  @override
  Widget build(BuildContext context) {
    final byDate = {for (final d in days) d.date: d};
    final now = clock();
    final start = addDays(now, -(15 * 7 + now.weekday - 1));
    final empty = Theme.of(context).colorScheme.outlineVariant;

    return Tile(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(days.isEmpty ? 'Your days will fill this in' : 'Last 16 weeks', style: display(22)),
          const SizedBox(height: 16),
          LayoutBuilder(builder: (context, box) {
            final cell = (box.maxWidth - 15 * 4) / 16;
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var w = 0; w < 16; w++)
                  Column(children: [
                    for (var d = 0; d < 7; d++)
                      if (addDays(start, w * 7 + d) case final date)
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: date.isAfter(now)
                              ? null
                              : () {
                                  Haptics.tick();
                                  context.push('/log/${isoOf(date)}');
                                },
                          child: Semantics(
                            label: byDate[isoOf(date)] == null ? '${isoOf(date)}, not logged' : '${isoOf(date)}, score ${byDate[isoOf(date)]!.score}',
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 3),
                              child: CustomPaint(
                                size: Size(cell, cell + 3),
                                painter: _CubePainter(
                                  date.isAfter(now) ? null : (byDate[isoOf(date)] == null ? empty : _heat(byDate[isoOf(date)]!.score)),
                                  raised: byDate.containsKey(isoOf(date)),
                                ),
                              ),
                            ),
                          ),
                        ),
                  ]),
              ],
            );
          }),
          const SizedBox(height: 12),
          Row(
            children: [
              Text('Score 0 ', style: body(14)),
              for (final s in [0, 25, 50, 75, 100])
                Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: CustomPaint(size: const Size(15, 18), painter: _CubePainter(_heat(s), raised: true))),
              Text(' 100', style: body(14)),
            ],
          ),
        ],
      ),
    );
  }
}

class _CubePainter extends CustomPainter {
  final Color? color;
  final bool raised;

  _CubePainter(this.color, {required this.raised});

  @override
  void paint(Canvas canvas, Size size) {
    final c = color;
    if (c == null) return;
    final r = Radius.circular(size.width * 0.28);
    final face = Rect.fromLTWH(0, raised ? 0 : 3, size.width, size.width);
    if (raised) canvas.drawRRect(RRect.fromRectAndRadius(face.shift(const Offset(0, 3)), r), Paint()..color = AppColors.side(c));
    canvas.drawRRect(RRect.fromRectAndRadius(face, r), Paint()..color = c);
  }

  @override
  bool shouldRepaint(_CubePainter old) => old.color != color || old.raised != raised;
}
