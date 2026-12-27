import 'dart:math' as math;

import '../data/database.dart';
import 'dates.dart';
import 'plan.dart';

// Every number the app shows is worked out here, from plain arithmetic.

/// One line of the daily score.
typedef ScoreItem = ({String label, bool kept});

/// What counts towards the score that day. All items weigh the same.
/// On a rest day only water and sleep count.
List<ScoreItem> scoreItems(DayLog d) {
  final plan = d.dayPlan;
  final done = d.done;
  final weekday = dateOf(d.date).weekday;
  return [
    if (!d.restDay)
      for (final h in plan.habits)
        if (h.plannedOn(weekday)) (label: h.label, kept: done.contains(h.id)),
    for (final t in plan.allTrackers)
      if (t.goal != null && (!d.restDay || t.id == 'water' || t.id == 'sleep')) (label: t.label, kept: t.kept(d.number(t.id))),
  ];
}

int scoreOf(DayLog d) {
  final items = scoreItems(d);
  if (items.isEmpty) return d.restDay ? 100 : 0;
  return (100 * items.where((i) => i.kept).length / items.length).round();
}

class Trend {
  /// Kilograms per week; negative while losing.
  final double perWeek;

  /// Where the line stands on the last weigh-in, without the daily noise.
  final double level;
  final DateTime last;

  const Trend(this.perWeek, this.level, this.last);

  /// When the line reaches [goalKg], or null if it is not heading there within three years.
  DateTime? arrival(double goalKg, {bool gain = false}) {
    if (gain ? level >= goalKg : level <= goalKg) return last;
    if (gain ? perWeek < 0.02 : perWeek > -0.02) return null;
    final days = ((goalKg - level) / perWeek * 7).ceil();
    return days > 3 * 365 ? null : addDays(last, days);
  }
}

/// Least-squares line through the last four weeks of weigh-ins.
/// Needs three weigh-ins over at least five days to say anything.
Trend? trendOf(List<DayLog> days, {int window = 28}) {
  final weighed = [for (final d in days) if (d.weightKg != null) d];
  if (weighed.isEmpty) return null;
  final last = dateOf(weighed.last.date);
  final points = [
    for (final d in weighed)
      if (daysBetween(dateOf(d.date), last) < window) (x: -daysBetween(dateOf(d.date), last).toDouble(), y: d.weightKg!),
  ];
  if (points.length < 3 || points.first.x > -4) return null;
  final mx = points.fold(0.0, (s, p) => s + p.x) / points.length;
  final my = points.fold(0.0, (s, p) => s + p.y) / points.length;
  var top = 0.0, bottom = 0.0;
  for (final p in points) {
    top += (p.x - mx) * (p.y - my);
    bottom += math.pow(p.x - mx, 2);
  }
  final slope = top / bottom;
  return Trend(slope * 7, my - slope * mx, last);
}

double bmiOf(double kg, double cm) => kg / math.pow(cm / 100, 2);

/// The heaviest goal the app plans a gain towards: a BMI of 30.
double highestGainKg(double cm) => 30 * math.pow(cm / 100, 2).toDouble();

/// The lightest goal the app accepts: a BMI of 18.5, the bottom of the healthy range.
double lowestHealthyKg(double cm) => 18.5 * math.pow(cm / 100, 2);

String bmiLabel(double bmi) => switch (bmi) {
      < 18.5 => 'Underweight',
      < 25 => 'Healthy',
      < 30 => 'Overweight',
      _ => 'Obese',
    };

/// How far from start to goal, 0 to 1.
double progressOf({required double start, required double current, required double goal}) =>
    start == goal ? 1 : ((start - current) / (start - goal)).clamp(0.0, 1.0);

double? averageOf(Iterable<num> values) =>
    values.isEmpty ? null : values.reduce((a, b) => a + b) / values.length;

List<DayLog> lastDays(List<DayLog> days, int count, {int skip = 0}) {
  final now = clock();
  return [
    for (final d in days)
      if (daysBetween(dateOf(d.date), now) case final age when age >= skip && age < skip + count) d,
  ];
}

/// How often each current habit was kept over [days], best first.
List<({Habit habit, double rate})> habitRates(List<DayLog> days, Plan plan) {
  final rates = <({Habit habit, double rate})>[];
  for (final h in plan.habits) {
    final planned = days.where((d) => !d.restDay && d.dayPlan.has(h.id) && h.plannedOn(dateOf(d.date).weekday)).toList();
    if (planned.isEmpty) continue;
    rates.add((habit: h, rate: planned.where((d) => d.done.contains(h.id)).length / planned.length));
  }
  return rates..sort((a, b) => b.rate.compareTo(a.rate));
}

/// One observation about the weight, most important first.
({String title, String body}) insightFor(List<DayLog> days, Plan plan, {required double goalKg}) {
  final gain = plan.gain;
  final trend = trendOf(days);
  final weighed = [for (final d in days) if (d.weightKg != null) d.weightKg!];
  if (weighed.isNotEmpty && (gain ? weighed.last >= goalKg : weighed.last <= goalKg)) {
    return (title: 'You are at your goal', body: 'Keep logging so it stays. A kilo up or down between days is normal.');
  }
  if (trend == null) {
    return (title: 'Weigh in a few more times', body: 'Three weigh-ins over five days are enough for a trend. Same time of day works best.');
  }
  final share = trend.perWeek / weighed.last;
  if (!gain && share < -0.01) {
    return (title: 'That is a fast drop', body: 'More than 1% of your weight a week. Eat a little more to keep muscle. If it goes on, talk to a doctor.');
  }
  if (gain && share > 0.005) {
    return (title: 'A bit fast', body: 'Above half a percent a week, more of the gain tends to be fat. Trim the surplus slightly and keep lifting.');
  }
  if (weighed.length >= 2) {
    final jump = weighed.last - weighed[weighed.length - 2];
    if (!gain && jump >= 0.5 && trend.perWeek < 0) {
      return (title: 'Up today, still down overall', body: 'One high weigh-in is mostly water and food. Your four-week line is still falling.');
    }
    if (gain && jump <= -0.5 && trend.perWeek > 0) {
      return (title: 'Down today, still up overall', body: 'One low weigh-in is mostly water. Your four-week line is still rising.');
    }
  }
  final rates = habitRates(lastDays(days, 14), plan);
  if (rates.isNotEmpty && rates.last.rate < 0.6) {
    final r = rates.last;
    return (title: '"${r.habit.label}" is slipping', body: 'Kept on ${(r.rate * 100).round()}% of planned days in two weeks. Make it smaller, plan it on fewer days, or swap it.');
  }
  if (gain ? share < 0.0005 : share > -0.0005) {
    return gain
        ? (title: 'The scale is not moving', body: 'Add about 200 calories a day, a snack or a glass of milk, and look again in two weeks.')
        : (title: 'The scale is not moving', body: 'Flat weeks happen. If it lasts three, try smaller portions or a longer walk.');
  }
  return (title: 'On track', body: gain ? 'Slow and steady, which is how muscle is built. Same again today.' : 'Going down at a pace you can keep. Same again today.');
}

/// Calories a day for the goal: Mifflin-St Jeor times activity, then 15% less
/// to lose or 10% more to gain. Never below 1500 for men or 1200 for women.
int caloriesFor({required double kg, required double cm, required int age, required bool male, required double activity, required bool gain}) {
  final rest = 10 * kg + 6.25 * cm - 5 * age + (male ? 5 : -161);
  final target = rest * activity * (gain ? 1.10 : 0.85);
  return ((target < (male ? 1500 : 1200) ? (male ? 1500 : 1200) : target) / 50).round() * 50;
}
