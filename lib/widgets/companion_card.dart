import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/companion.dart';
import '../core/dates.dart';
import '../core/plan.dart';
import '../core/profile.dart';
import '../core/theme.dart';
import '../data/database.dart';
import '../data/providers.dart';
import '../screens/game.dart';
import '../screens/tools.dart';
import 'common.dart';
import 'penguin.dart';

/// The penguin, the one thing it has to say, and what to do about it.
class CompanionCard extends ConsumerWidget {
  final Profile profile;
  final List<DayLog> days;
  final List<Session> sessions;

  const CompanionCard(this.profile, this.days, this.sessions, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final say = companionSays(profile, days, sessions);
    final game = ref.watch(gameProvider);
    final gym = Habit.moving.where((h) => h != 'walk' && h != 'cardio').any(profile.plan.has);
    return Panel(
      color: AppColors.yellow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Penguin(say.mood, size: 92),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(say.title, style: display(23, color: AppColors.ink)),
                  const SizedBox(height: 5),
                  Text(say.body, style: body(16, color: AppColors.ink, weight: FontWeight.w600)),
                ]),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (say.nudge == Nudge.easyWeek)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: SolidButton('Start an easy week', color: AppColors.green, onTap: ref.read(journalProvider).startEasyWeek),
            ),
          if (say.nudge == Nudge.tenMinutes)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(children: [
                Expanded(child: SolidButton('Walk now', icon: LucideIcons.footprints, color: AppColors.green, onTap: () => context.push('/track/walk'))),
                if (gym) ...[
                  const SizedBox(width: 10),
                  Expanded(child: SolidButton('Gym', icon: LucideIcons.dumbbell, color: AppColors.cream, onTap: () => context.push('/gym'))),
                ],
              ]),
            ),
          Semantics(
            button: true,
            child: InkWell(
              onTap: () => context.push('/game'),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Level ${game.level}: ${game.title}', style: display(16, color: AppColors.ink)),
                const SizedBox(height: 6),
                LevelBar(game, track: const Color(0xFFE0B62A)),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

/// Asks straight out about the things the user wants to stay away from:
/// in the evening about today, in the morning about yesterday.
class CheckCard extends ConsumerWidget {
  final Profile profile;
  final List<DayLog> days;

  const CheckCard(this.profile, this.days, {super.key});

  /// The date and the habits to ask about, or null when there is nothing to ask.
  static ({String date, List<Habit> habits})? due(Profile profile, List<DayLog> days) {
    final hour = clock().hour;
    if (hour >= 12 && hour < 17 || days.isEmpty) return null;
    final date = hour < 12 ? isoOf(addDays(clock(), -1)) : todayIso;
    if (date.compareTo(days.first.date) < 0) return null;
    final day = days.where((d) => d.date == date).firstOrNull;
    final ask = [
      for (final h in profile.plan.habits)
        if (Habit.avoiding.contains(h.id) && !(day?.done.contains(h.id) ?? false) && day?.answer('slip-${h.id}') == null) h,
    ];
    return ask.isEmpty ? null : (date: date, habits: ask);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final due = CheckCard.due(profile, days);
    if (due == null) return const SizedBox();
    final h = due.habits.first;
    final what = (urges[h.id] ?? h.label).toLowerCase();
    final when = due.date == todayIso ? 'today' : 'yesterday';
    final clean = cleanDays(days, h.id);
    return Panel(
      color: AppColors.violet,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Did you stay away from $what $when?', style: display(23, color: Colors.white)),
        const SizedBox(height: 6),
        Text(clean > 0 ? '$clean ${clean == 1 ? 'day' : 'days'} clean so far. Be honest, only you see it.' : 'Be honest, only you see it.', style: body(16, color: Colors.white)),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: SolidButton('Yes', color: AppColors.green, onTap: () => ref.read(journalProvider).toggleHabit(due.date, h.id))),
          const SizedBox(width: 12),
          Expanded(
            child: SolidButton('No', color: AppColors.cream, onTap: () async {
              final t = await recordSlip(context, ref, h.id, date: due.date);
              if (t != null && context.mounted) showNote(context, triggers[t]!);
            }),
          ),
        ]),
      ]),
    );
  }
}
