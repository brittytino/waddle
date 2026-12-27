import '../data/database.dart';
import 'companion.dart';
import 'dates.dart';
import 'plan.dart';

// Points, levels, quests and badges. Nothing here is stored: it is all worked out
// from the log, so a restored backup brings every point back.

const _titles = ['Egg', 'Hatchling', 'Chick', 'Waddler', 'Belly slider', 'Swimmer', 'Diver', 'Ice runner', 'Expedition leader', 'Emperor'];

typedef Quest = ({String label, int done, int goal});
typedef Badge = ({String name, String about, String icon, int done, int goal});

class Game {
  final int points;
  final List<Quest> quests;
  final List<Badge> badges;

  const Game(this.points, this.quests, this.badges);

  /// Points needed to reach a level: 0, 100, 300, 600, 1000 and so on.
  static int pointsFor(int level) => 50 * level * (level - 1);

  int get level {
    var l = 1;
    while (points >= pointsFor(l + 1)) {
      l++;
    }
    return l;
  }

  String get title => _titles[(level - 1).clamp(0, _titles.length - 1)];
  double get towardsNext => (points - pointsFor(level)) / (pointsFor(level + 1) - pointsFor(level));

  factory Game.of(List<DayLog> days, List<Session> sessions) {
    var points = 0;
    final moved = movedDates(days, sessions).toList()..sort();
    for (final d in days) {
      points += d.score ~/ 2;
    }
    final perDay = <String, int>{};
    void earn(String date, int p, int cap) {
      final now = perDay[date] ?? 0;
      perDay[date] = (now + p).clamp(0, cap);
    }

    for (final s in sessions) {
      if (s.isMoving) earn('m${s.date}', 20 + s.seconds ~/ 60, 100);
      if (s.kind == 'focus') earn('f${s.date}', s.seconds ~/ 150, 40);
      if (s.won) earn('u${s.date}', 15, 45);
    }
    points += perDay.values.fold(0, (a, b) => a + b);

    // Coming back after missing a planned day pays extra.
    var (returns, comebacks) = (0, 0);
    final plans = {for (final d in days) d.date: d.dayPlan.movingDays};
    for (var i = 1; i < moved.length; i++) {
      final from = dateOf(moved[i - 1]);
      final planned = plans[moved[i]] ?? {...Habit.everyDay};
      var missed = 0;
      for (var n = daysBetween(from, dateOf(moved[i])) - 1; n > 0; n--) {
        if (planned.contains(addDays(from, n).weekday)) missed++;
      }
      if (missed >= 1) returns++;
      if (missed >= 2) comebacks++;
    }
    points += returns * 30;

    // Weekly quests pay 40 each, in every week they were finished.
    String weekOf(String iso) => isoOf(addDays(dateOf(iso), 1 - dateOf(iso).weekday));
    Map<String, int> count(Iterable<String> dates) {
      final m = <String, int>{};
      for (final d in dates) {
        m[weekOf(d)] = (m[weekOf(d)] ?? 0) + 1;
      }
      return m;
    }

    final loggedWeeks = count(days.map((d) => d.date));
    final movedWeeks = count(moved);
    final cleanWeeks = count([for (final d in days) if (d.done.any(Habit.avoiding.contains)) d.date]);
    for (final (weeks, goal) in [(loggedWeeks, 5), (movedWeeks, 3), (cleanWeeks, 5)]) {
      points += weeks.values.where((v) => v >= goal).length * 40;
    }
    final week = weekOf(todayIso);

    final km = sessions.where((s) => s.isRoute).fold(0.0, (a, s) => a + s.metres) / 1000;
    final longest = sessions.where((s) => s.isRoute && s.kind != 'ride').fold(0.0, (a, s) => s.metres > a ? s.metres : a) / 1000;
    int n(bool Function(Session) f) => sessions.where(f).length;
    final best = _longestRun(days);

    return Game(points, [
      (label: 'Move on 3 days', done: movedWeeks[week] ?? 0, goal: 3),
      (label: 'Log 5 days', done: loggedWeeks[week] ?? 0, goal: 5),
      if (days.isNotEmpty && days.last.dayPlan.habits.any((h) => Habit.avoiding.contains(h.id))) (label: '5 days without a slip', done: cleanWeeks[week] ?? 0, goal: 5),
    ], [
      (name: 'First steps', about: 'Move once', icon: 'walk', done: moved.length, goal: 1),
      (name: 'Comeback', about: 'Return after missing two days or more', icon: 'sun', done: comebacks, goal: 1),
      (name: 'Unsinkable', about: 'Come back 5 times', icon: 'sun', done: comebacks, goal: 5),
      (name: 'One week', about: 'Log 7 days in a row', icon: 'flame', done: best, goal: 7),
      (name: 'One month', about: 'Log 30 days in a row', icon: 'flame', done: best, goal: 30),
      (name: 'Hundred days', about: 'Log 100 days in all', icon: 'star', done: days.length, goal: 100),
      (name: 'Perfect day', about: 'Score 100', icon: 'gauge', done: days.where((d) => d.score >= 100).length, goal: 1),
      (name: 'Twenty perfect', about: 'Score 100 on 20 days', icon: 'gauge', done: days.where((d) => d.score >= 100).length, goal: 20),
      (name: 'Five K', about: 'Walk or run 5 km in one go', icon: 'run', done: longest.floor(), goal: 5),
      (name: 'Ten K', about: 'Walk or run 10 km in one go', icon: 'run', done: longest.floor(), goal: 10),
      (name: 'Marathon', about: 'Cover 42 km in all', icon: 'walk', done: km.floor(), goal: 42),
      (name: 'Long haul', about: 'Cover 350 km in all', icon: 'walk', done: km.floor(), goal: 350),
      (name: 'Iron', about: 'Finish 10 gym workouts', icon: 'dumbbell', done: n((s) => s.kind == 'gym'), goal: 10),
      (name: 'Steel', about: 'Finish 50 gym workouts', icon: 'dumbbell', done: n((s) => s.kind == 'gym'), goal: 50),
      (name: 'Wave rider', about: 'Let an urge pass', icon: 'shield', done: n((s) => s.won), goal: 1),
      (name: 'In control', about: 'Let 25 urges pass', icon: 'shield', done: n((s) => s.won), goal: 25),
      (name: 'Deep work', about: 'Finish 20 focus blocks', icon: 'code', done: n((s) => s.kind == 'focus'), goal: 20),
    ]);
  }

  static int _longestRun(List<DayLog> days) {
    var (run, best) = (0, 0);
    DateTime? last;
    for (final d in days) {
      final at = dateOf(d.date);
      run = last != null && daysBetween(last, at) == 1 ? run + 1 : 1;
      if (run > best) best = run;
      last = at;
    }
    return best;
  }
}
