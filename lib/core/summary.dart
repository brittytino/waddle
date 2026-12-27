import '../data/database.dart';
import 'companion.dart';
import 'dates.dart';
import 'listening.dart';
import 'logic.dart';
import 'movement.dart';
import 'plan.dart';
import 'profile.dart';
import 'schedule.dart';

/// What the user may include when asking for advice.
enum Share {
  weight('Weight and goal', true),
  days('Habits, food, sleep and scores', true),
  sessions('Walks, runs, rides and gym', true),
  week('My weekly plan', true),
  music('Music I train to', false),
  private('Things I avoid, and slips', false),
  words('My notes, moods and reason', false);

  final String label;
  final bool standard;
  const Share(this.label, this.standard);
}

/// A plain-text summary of the last [window] days. The name is never in it.
String summaryFor(Profile profile, List<DayLog> all, List<Session> sessions, {required int window, required Set<Share> share, List<Play> plays = const []}) {
  final days = lastDays(all, window);
  final u = profile.unit;
  final plan = profile.plan;
  final from = isoOf(addDays(clock(), 1 - window));
  final out = StringBuffer('My log from $from to $todayIso, exported from the Waddle app.\n');
  void part(String title, List<String?> lines) {
    final full = lines.whereType<String>().toList();
    if (full.isNotEmpty) out.write('\n$title\n${full.map((l) => '- $l').join('\n')}\n');
  }

  bool shown(Habit h) => share.contains(Share.private) || !Habit.avoiding.contains(h.id);
  String? average(String label, Iterable<num?> values, [String unit = '', int decimals = 0]) => switch (averageOf(values.whereType<num>())) {
        null => null,
        final a => '$label: ${a.toStringAsFixed(decimals)}$unit on average',
      };

  if (share.contains(Share.weight)) {
    final weights = [for (final d in days) if (d.weightKg != null) d];
    final trend = trendOf(all);
    part('WEIGHT', [
      'Height ${profile.heightCm.round()} cm, started at ${u.format(profile.startKg)}, goal ${u.format(profile.goalKg)} (${profile.gaining ? 'gaining' : 'losing'})',
      if (weights.isNotEmpty) 'Now ${u.format(weights.last.weightKg!)}, BMI ${bmiOf(weights.last.weightKg!, profile.heightCm).toStringAsFixed(1)}',
      if (trend != null) 'Trend over four weeks: ${u.format(trend.perWeek)} a week',
      if (weights.length > 1)
        'Weigh-ins: ${[for (final (i, d) in weights.indexed) if (i % (weights.length ~/ 12 + 1) == 0 || i == weights.length - 1) '${d.date.substring(5)} ${u.number(d.weightKg!)}'].join(', ')}',
    ]);
  }
  if (share.contains(Share.days)) {
    part('DAYS', [
      '${days.length} of $window days logged, ${days.where((d) => d.restDay).length} marked as rest',
      average('Score out of 100', days.map((d) => d.score)),
      for (final (:habit, :rate) in habitRates(days, plan)) if (shown(habit)) '${habit.label}: kept on ${(rate * 100).round()}% of planned days',
      for (final t in plan.allTrackers)
        if (t.kind == TrackerKind.number)
          if (average(t.label, days.map((d) => d.number(t.id)), t.unit.isEmpty ? '' : ' ${t.unit}', 1) case final line?) '$line${t.goalText == null ? '' : ' (${t.goalText!.toLowerCase()})'}',
    ]);
  }
  final recent = [for (final s in sessions) if (s.isMoving && s.date.compareTo(from) >= 0) s];
  if (share.contains(Share.sessions)) {
    final gap = Gap.of(movedDates(all, sessions), plan, movedAway(profile));
    final slip = slipperyDay(movedDates(all, sessions), plan);
    part('MOVEMENT', [
      '${recent.length} sessions, ${recent.fold(0, (a, s) => a + s.seconds) ~/ 60} minutes in all',
      if (gap.days != null) 'Last active ${gap.days == 0 ? 'today' : '${gap.days} days ago'}, planned days missed since: ${gap.missed}',
      if (slip != null) 'Long breaks tend to begin on a ${weekdayName(slip.weekday)}',
      for (final s in recent.reversed.take(25))
        [
          s.date, s.info['name'] as String? ?? s.kind, clockText(s.seconds),
          if (s.metres > 0) ...[kmText(s.metres), paceText(s.kind, s.metres, s.info['moving'] as int? ?? s.seconds)],
          if (s.info['heart'] != null) 'heart rate ${s.info['heart']}',
          if (s.kind == 'gym' && s.info['sets'] is Map)
            [for (final e in (s.info['sets'] as Map<String, dynamic>).entries) '${e.key} ${[for (final x in e.value as List) (x as List)[0] == 0 ? '${x[1]}' : '${x[1]}x${u.number((x[0] as num).toDouble())}'].join(' ')}'].join('; '),
        ].join(', '),
    ]);
  }
  if (share.contains(Share.week)) {
    part('MY USUAL WEEK', [
      for (final s in plan.slots) '${s.label}: ${s.days.map(weekdayName).join(', ')} at ${timeText(s.minute)}',
      if (plan.slots.isEmpty) 'No fixed times',
    ]);
  }
  if (share.contains(Share.music) && plays.isNotEmpty) {
    final l = Listening.of([for (final p in plays) if (isoOf(DateTime.fromMillisecondsSinceEpoch(p.at)).compareTo(from) >= 0) p], sessions);
    part('MUSIC', [
      if (l.artists.isNotEmpty) 'Most heard artists: ${l.artists.map((a) => a.artist).join(', ')}',
      if (l.moving.isNotEmpty) 'Heard most while training: ${l.moving.map((s) => '${s.title} by ${s.artist}').join('; ')}',
      if (l.minutes case final m?) '${m.active} minutes on active days, ${m.rest} on others',
    ]);
  }
  if (share.contains(Share.private)) {
    final avoid = [for (final h in plan.habits) if (Habit.avoiding.contains(h.id)) h];
    final urges = [for (final s in sessions) if (s.kind == 'urge' && s.date.compareTo(from) >= 0) s];
    part('THINGS I AVOID', [
      for (final h in avoid) '${h.label}: ${cleanDays(all, h.id)} days clean now, ${days.where((d) => d.answer('slip-${h.id}') != null).length} slips in this period',
      if (urges.isNotEmpty) '${urges.where((s) => s.won).length} of ${urges.length} urges passed',
    ]);
  }
  if (share.contains(Share.words)) {
    part('IN MY WORDS', [
      if (profile.reason.isNotEmpty) 'Why I do this: ${profile.reason}',
      average('Mood from 1 to 5', days.where((d) => d.mood > 0).map((d) => d.mood), '', 1),
      for (final d in days) if ((d.notes ?? '').isNotEmpty) '${d.date}: ${d.notes}',
    ]);
  }
  return out.toString();
}

const askFor = [
  ('Look at my last weeks', 'Look at my log. What is going well, what is slipping, and what one thing should I change next week?'),
  ('Plan my next week', 'Plan my next seven days around what I actually did, not around what I wish I did. Give each day a time and a ten-minute fallback.'),
  ('Get me started again', 'I stopped for a while. Give me an easy first week back that I will not quit.'),
  ('Food for my goal', 'Suggest simple everyday meals for my goal and my calorie and protein numbers. Ask me first what I like to eat.'),
  ('My training', 'Look at my walks, runs, rides and gym sessions. What should I do more, less or differently?'),
];
