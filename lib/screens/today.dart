import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/companion.dart';
import '../core/dates.dart';
import '../core/logic.dart';
import '../core/plan.dart';
import '../core/theme.dart';
import '../data/database.dart';
import '../data/providers.dart';
import '../widgets/common.dart';
import '../widgets/companion_card.dart';
import '../widgets/depth.dart';
import '../widgets/journey_steps.dart';
import 'game.dart';
import 'week.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);
    final daysAsync = ref.watch(daysProvider);
    final (profile, days) = (profileAsync.value, daysAsync.value);
    final sessions = ref.watch(sessionsProvider).value;
    if (profile == null || days == null || sessions == null) return Loading(error: profileAsync.error ?? daysAsync.error);

    final iso = todayIso;
    final today = ref.watch(dayProvider(iso));
    final journal = ref.read(journalProvider);
    final plan = profile.todayPlan;
    final weekday = clock().weekday;
    final habits = [for (final h in plan.habits) if (h.plannedOn(weekday)) h];
    final gain = profile.gaining;
    final unit = profile.unit;
    final numbers = [for (final t in plan.allTrackers) if (t.goal != null) t];
    final items = scoreItems(today);
    final weighed = [for (final d in days) if (d.weightKg != null) d.weightKg!];
    final current = weighed.isEmpty ? profile.startKg : weighed.last;
    final left = gain ? profile.goalKg - current : current - profile.goalKg;
    final trend = trendOf(days);
    final arrival = trend?.arrival(profile.goalKg, gain: gain);
    final insight = insightFor(days, plan, goalKg: profile.goalKg);
    final streak = streakOf(days);
    final game = ref.watch(gameProvider);
    final bmi = bmiOf(current, profile.heightCm);
    final recentScore = averageOf(lastDays(days, 7).map((d) => d.score));

    final hour = clock().hour;
    final greeting = hour < 12 ? 'Good morning' : hour < 17 ? 'Good afternoon' : 'Good evening';
    final missing = items.where((i) => !i.kept).length;
    final status = today.restDay
        ? 'Rest day. Water and sleep are enough.'
        : missing == 0 && items.isNotEmpty
            ? 'Everything done. Enjoy your evening.'
            : today.score == 0
                ? 'Start with whichever is easiest.'
                : '$missing ${missing == 1 ? 'thing' : 'things'} left today.';

    final check = CheckCard.due(profile, days) != null;
    final panels = <Widget>[
      CompanionCard(profile, days, sessions),
      const DayPlanCard(),
      if (check) CheckCard(profile, days),
      Row(children: [
        for (final (i, (label, icon, path)) in const [
          ('Track', LucideIcons.mapPin, '/track/walk'),
          ('Gym', LucideIcons.dumbbell, '/gym'),
          ('Focus', LucideIcons.timer, '/focus'),
          ('Urge', LucideIcons.waves, '/urge'),
        ].indexed) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: Semantics(
              button: true,
              child: Slab(
                color: [AppColors.green, AppColors.red, AppColors.violet, AppColors.blue][i],
                side: AppColors.side([AppColors.green, AppColors.red, AppColors.violet, AppColors.blue][i]),
                radius: 20,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 13),
                onTap: () => context.push(path),
                child: Column(children: [
                  Icon(icon, size: 25, color: i == 2 ? Colors.white : AppColors.ink),
                  const SizedBox(height: 6),
                  FittedBox(child: Text(label, style: display(16, color: i == 2 ? Colors.white : AppColors.ink))),
                ]),
              ),
            ),
          ),
        ],
      ]),
      Panel(
        color: AppColors.cream,
        onTap: () => _showScore(context, items),
        child: Column(
          children: [
            Text(profile.name.isEmpty ? greeting : '$greeting, ${profile.name}', textAlign: TextAlign.center, style: display(25, color: AppColors.ink)),
            const SizedBox(height: 14),
            Semantics(
              label: "Today's score ${today.score} of 100",
              excludeSemantics: true,
              child: SizedBox(
                height: 206,
                width: 226,
                child: ScoreGauge(
                  value: today.score / 100,
                  track: const Color(0xFFE6D6B8),
                  child: MediaQuery.withNoTextScaling(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CountUp(today.score.toDouble(), style: display(70, color: AppColors.ink).copyWith(height: 1)),
                        Text("today's score", style: body(15, color: AppColors.ink, weight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Text(status, textAlign: TextAlign.center, style: body(16, color: AppColors.ink, weight: FontWeight.w600)),
          ],
        ),
      ),
      Panel(
        color: AppColors.blue,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text('Your habits', style: display(23, color: AppColors.ink))),
                Text('${habits.where((h) => today.done.contains(h.id)).length} of ${habits.length}', style: display(18, color: AppColors.ink)),
              ],
            ),
            const SizedBox(height: 14),
            TileGrid(children: [
              for (final h in habits)
                HabitTile(label: h.label, icon: h.iconData, done: today.done.contains(h.id), onTap: () => journal.toggleHabit(iso, h.id)),
              HabitTile(label: 'Add or change', icon: LucideIcons.blocks, done: false, onTap: () => context.push('/plan')),
            ]),
            const SizedBox(height: 12),
            SolidButton(
              weighed.isNotEmpty && today.weightKg != null ? 'Open full log' : 'Log weight and more',
              icon: LucideIcons.scale,
              color: AppColors.ink,
              textColor: Colors.white,
              onTap: () => context.push('/log/$iso'),
            ),
          ],
        ),
      ),
      if (numbers.isNotEmpty)
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Your numbers', style: display(23)),
              for (final t in numbers) _NumberRow(t, today.number(t.id), () => context.push('/log/$iso')),
            ],
          ),
        ),
      Panel(
        color: AppColors.red,
        onTap: () => context.go('/progress'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(left > 0.04 ? '${unit.format(left)} to go' : 'You reached your goal', style: display(27, color: AppColors.ink)),
            const SizedBox(height: 4),
            Text(
              arrival != null && left > 0.04
                  ? 'You are at ${unit.format(current)}. At this pace you get there around ${DateFormat('d MMMM y').format(arrival)}.'
                  : 'You are at ${unit.format(current)}.',
              style: body(16, color: AppColors.ink, weight: FontWeight.w600),
            ),
            JourneySteps(
              startKg: profile.startKg,
              goalKg: profile.goalKg,
              unit: unit,
              progress: progressOf(start: profile.startKg, current: current, goal: profile.goalKg),
            ),
          ],
        ),
      ),
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Stat(AppColors.green, CountUp(streak.days.toDouble(), style: display(32, color: AppColors.ink)), streak.shields > 0 ? 'in a row, ${streak.shields} ${streak.shields == 1 ? 'shield' : 'shields'}' : streak.days == 1 ? 'day in a row' : 'days in a row'),
            const SizedBox(width: 12),
            _Stat(AppColors.cream, recentScore == null ? Text('-', style: display(32, color: AppColors.ink)) : CountUp(recentScore, style: display(32, color: AppColors.ink)), 'average this week'),
            const SizedBox(width: 12),
            _Stat(AppColors.violet, CountUp(bmi, decimals: 1, style: display(32, color: Colors.white)), 'your BMI now', fg: Colors.white),
          ],
        ),
      ),
      Panel(
        color: AppColors.green,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(insight.title, style: display(22, color: AppColors.ink)),
            const SizedBox(height: 8),
            Text(insight.body, style: body(16, color: AppColors.ink)),
            const SizedBox(height: 14),
            SolidButton('Ask Claude about it', icon: LucideIcons.messageCircle, color: AppColors.cream, onTap: () => context.push('/claude')),
          ],
        ),
      ),
      Quests(game),
      if (profile.reason.isNotEmpty)
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Why you started', style: display(18)),
              const SizedBox(height: 6),
              Text(profile.reason, style: body(16)),
            ],
          ),
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        titleSpacing: 18,
        title: Row(
          children: [
            ClipOval(child: Image.asset('logo.png', width: 44, height: 44)),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Waddle'),
                Text(DateFormat('EEEE d MMMM').format(clock()), style: body(14, color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ],
            ),
          ],
        ),
      ),
      body: Celebration(
        burst: today.score >= 100,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          children: [
            for (final (i, p) in panels.indexed) Padding(padding: const EdgeInsets.only(bottom: 16), child: Entrance(index: i, child: p)),
          ],
        ),
      ),
    );
  }

  void _showScore(BuildContext context, List<ScoreItem> items) => showModalBottomSheet(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (c) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("What makes up today's score", style: display(22)),
                const SizedBox(height: 4),
                Text('Each item is worth the same.', style: body(15, color: Theme.of(c).colorScheme.onSurfaceVariant)),
                const SizedBox(height: 12),
                for (final i in items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      children: [
                        Icon(i.kept ? LucideIcons.circleCheckBig : LucideIcons.circle, color: i.kept ? AppColors.green : Theme.of(c).colorScheme.outline),
                        const SizedBox(width: 12),
                        Expanded(child: Text(i.label, style: body(17))),
                      ],
                    ),
                  ),
                if (items.isEmpty) Text('Add a habit or a goal to your plan to get a score.', style: body(16)),
              ],
            ),
          ),
        ),
      );
}

class _Stat extends StatelessWidget {
  final Color color;
  final Widget value;
  final String label;
  final Color fg;

  const _Stat(this.color, this.value, this.label, {this.fg = AppColors.ink});

  @override
  Widget build(BuildContext context) => Expanded(
        child: TiltCard(
          maxTilt: 0.22,
          child: Slab(
            color: color,
            side: AppColors.side(color),
            radius: 24,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(child: value),
                const SizedBox(height: 4),
                Text(label, style: body(14, weight: FontWeight.w600, color: fg).copyWith(height: 1.2)),
              ],
            ),
          ),
        ),
      );
}

class _NumberRow extends StatelessWidget {
  final Tracker tracker;
  final double? value;
  final VoidCallback onTap;

  const _NumberRow(this.tracker, this.value, this.onTap);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = tracker;
    final over = t.atMost && value != null && !t.kept(value);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Column(
          children: [
            Row(
              children: [
                Icon(t.iconData, size: 19, color: scheme.onSurfaceVariant),
                const SizedBox(width: 10),
                Expanded(child: Text(t.label, style: body(16, weight: FontWeight.w600))),
                Text(value == null ? t.goalText! : '${t.format(value!)} of ${t.format(t.goal!)}', style: body(15, color: scheme.onSurfaceVariant)),
              ],
            ),
            const SizedBox(height: 7),
            ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: ((value ?? 0) / t.goal!).clamp(0.0, 1.0)),
                duration: Duration(milliseconds: reduceMotion(context) ? 0 : 800),
                curve: Curves.easeOutCubic,
                builder: (_, v, __) => LinearProgressIndicator(
                  value: v,
                  minHeight: 13,
                  color: over ? AppColors.red : t.kept(value) ? AppColors.green : AppColors.blue,
                  backgroundColor: scheme.outlineVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
