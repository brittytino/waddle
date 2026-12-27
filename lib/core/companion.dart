import '../data/database.dart';
import 'dates.dart';
import 'plan.dart';
import 'profile.dart';
import 'schedule.dart';

// What the penguin knows about you. All of it comes from what you logged.

const _weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

/// Every date with some movement: a tracked session, or an active habit ticked.
Set<String> movedDates(List<DayLog> days, List<Session> sessions) => {
      for (final d in days)
        if (d.done.any(Habit.moving.contains)) d.date,
      for (final s in sessions)
        if (s.isMoving) s.date,
    };

/// Days logged in a row. Every seventh earns a shield (three at most), and a
/// missed day uses one up instead of breaking the chain. Today is never missed yet.
({int days, int shields}) streakOf(List<DayLog> days) {
  if (days.isEmpty) return (days: 0, shields: 0);
  final logged = {for (final d in days) d.date};
  var (streak, shields) = (0, 0);
  final today = clock();
  final total = daysBetween(dateOf(days.first.date), today);
  for (var i = total; i >= 0; i--) {
    if (logged.contains(isoOf(addDays(today, -i)))) {
      streak++;
      if (streak % 7 == 0 && shields < 3) shields++;
    } else if (i > 0) {
      if (shields > 0) {
        shields--;
      } else {
        streak = 0;
      }
    }
  }
  return (days: streak, shields: shields);
}

/// How long the user has gone without moving.
class Gap {
  /// Days since the last movement; 0 is today. Null when there never was any.
  final int? days;

  /// Planned active days that passed since then, not counting today.
  final int missed;

  const Gap(this.days, this.missed);

  /// Dates in [off] were moved to another day, so they cannot be missed.
  factory Gap.of(Set<String> moved, Plan plan, [Set<String> off = const {}]) {
    if (moved.isEmpty) return const Gap(null, 0);
    final last = dateOf(moved.reduce((a, b) => a.compareTo(b) > 0 ? a : b));
    final days = daysBetween(last, clock());
    var missed = 0;
    for (var i = 1; i < days; i++) {
      final day = addDays(last, i);
      if (plan.movingDays.contains(day.weekday) && !off.contains(isoOf(day))) missed++;
    }
    return Gap(days, missed);
  }
}

/// The weekday on which breaks of a week or more tend to begin, when at least
/// two of them began on the same one.
({int weekday, int times})? slipperyDay(Set<String> moved, Plan plan) {
  final dates = moved.toList()..sort();
  final starts = <int, int>{};
  for (var i = 0; i < dates.length; i++) {
    final from = dateOf(dates[i]);
    final to = i + 1 < dates.length ? dateOf(dates[i + 1]) : clock();
    if (daysBetween(from, to) < 7) continue;
    // The first planned day that was skipped.
    var day = addDays(from, 1);
    while (!plan.movingDays.contains(day.weekday)) {
      day = addDays(day, 1);
    }
    starts[day.weekday] = (starts[day.weekday] ?? 0) + 1;
  }
  if (starts.isEmpty) return null;
  final worst = starts.entries.reduce((a, b) => b.value > a.value ? b : a);
  return worst.value < 2 ? null : (weekday: worst.key, times: worst.value);
}

String weekdayName(int weekday) => _weekdays[weekday - 1];

enum Mood { happy, cheering, sleepy, worried, ready }

enum Nudge { none, easyWeek, tenMinutes, log, check }

typedef Say = ({String title, String body, Mood mood, Nudge nudge});

/// The one thing worth saying now, most important first.
Say companionSays(Profile profile, List<DayLog> days, List<Session> sessions) {
  final now = clock();
  final plan = profile.plan;
  final moved = movedDates(days, sessions);
  final off = movedAway(profile);
  final gap = Gap.of(moved, plan, off);
  final slip = slipperyDay(moved, plan);
  final movedToday = gap.days == 0;
  final weekStart = isoOf(addDays(now, 1 - now.weekday));
  final thisWeek = moved.where((d) => d.compareTo(weekStart) >= 0).length;

  if (movedToday) {
    final before = moved.where((d) => d != todayIso).fold('', (a, b) => a.compareTo(b) > 0 ? a : b);
    final away = before.isEmpty ? 0 : daysBetween(dateOf(before), now);
    if (away >= 7) {
      return (title: 'You came back', body: '$away days off, and you still showed up. That is the hard part. Same again on your next planned day.', mood: Mood.cheering, nudge: Nudge.none);
    }
    if (away > 1 && Gap.of(moved.difference({todayIso}), plan, off).missed == 1) {
      return (title: 'One miss, not two', body: 'You skipped one and came straight back. Bonus points for that.', mood: Mood.cheering, nudge: Nudge.none);
    }
    return (title: 'Moved today', body: thisWeek == 1 ? 'First active day this week.' : '$thisWeek active days this week.', mood: Mood.happy, nudge: Nudge.none);
  }
  if (profile.easyUntil != null) {
    final left = daysBetween(now, dateOf(profile.easyUntil!)) + 1;
    return (title: 'Easy week, ${left == 1 ? 'last day' : '$left days left'}', body: 'Half goals. Ten minutes of anything counts as done.', mood: Mood.ready, nudge: Nudge.tenMinutes);
  }
  if (gap.days == null) {
    return (title: 'Start small', body: 'Ten minutes of walking is a real first day. I will count it.', mood: Mood.ready, nudge: Nudge.tenMinutes);
  }
  if (gap.days! >= 7) {
    return (
      title: '${gap.days} days since you last moved',
      body: slip != null
          ? 'Your last ${slip.times} long breaks began on a ${weekdayName(slip.weekday)}. No catching up needed. Start with an easy week.'
          : 'No catching up needed. Start with an easy week: half goals, ten minutes counts.',
      mood: Mood.sleepy,
      nudge: Nudge.easyWeek,
    );
  }
  if (gap.missed >= 2) {
    return (title: '${gap.missed} planned days missed', body: 'This is where a break turns into a month. Ten minutes today stops it.', mood: Mood.worried, nudge: Nudge.tenMinutes);
  }
  if (gap.missed == 1) {
    return (title: 'Never miss twice', body: 'One missed day changes nothing. Come back today and it pays bonus points.', mood: Mood.ready, nudge: Nudge.tenMinutes);
  }
  if (slip?.weekday == now.weekday) {
    return (title: 'Careful, it is ${weekdayName(now.weekday)}', body: '${slip!.times} of your long breaks began on this day. Do the smallest version if you have to.', mood: Mood.worried, nudge: Nudge.tenMinutes);
  }
  if (!plan.movingDays.contains(now.weekday)) {
    return (title: 'Rest day', body: 'Nothing active planned. Water, food and sleep do the work today.', mood: Mood.sleepy, nudge: Nudge.log);
  }
  final next = turnsOn(profile, todayIso, sessions).where((t) => t.done == null && !t.skipped && t.movedTo == null).firstOrNull;
  if (next != null) {
    final late = next.minute < now.hour * 60 + now.minute;
    return (
      title: late ? '${next.slot.label} was at ${timeText(next.minute)}' : '${next.slot.label} at ${timeText(next.minute)}',
      body: late ? 'Not lost. Move it to later today, or do ten minutes now.' : '$thisWeek active days so far this week.',
      mood: Mood.ready,
      nudge: Nudge.tenMinutes,
    );
  }
  return (title: 'Today is an active day', body: '$thisWeek so far this week. When will you go?', mood: Mood.ready, nudge: Nudge.tenMinutes);
}

/// Days in a row a thing was avoided, up to today or yesterday.
int cleanDays(List<DayLog> days, String habit) {
  var run = 0;
  final by = {for (final d in days) d.date: d};
  for (var i = 0; ; i++) {
    final d = by[isoOf(addDays(clock(), -i))];
    if (d != null && d.done.contains(habit)) {
      run++;
    } else if (i > 0 || d?.answer('slip-$habit') != null) {
      return run;
    }
  }
}

/// Messages for someone who stops opening the app. They are planned ahead at
/// every save, so they only arrive when nothing was logged since.
const comebackMessages = [
  (days: 1, title: 'You missed one. Come back today', body: 'Ten minutes is enough, and it pays bonus points.'),
  (days: 2, title: 'Two days', body: 'Not lost. Put your shoes on and walk to the end of the street.'),
  (days: 4, title: 'This is where it usually stops', body: 'One short session today keeps the month alive.'),
  (days: 7, title: 'A week off', body: 'Easy week is ready: half goals, nothing to catch up on.'),
  (days: 14, title: 'Your penguin is still here', body: 'Open the app and log one thing. Just one.'),
  (days: 30, title: 'A month. Fresh start?', body: 'Your history is safe. Start with ten minutes today.'),
];
