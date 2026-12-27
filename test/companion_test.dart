import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:waddle/core/companion.dart';
import 'package:waddle/core/dates.dart';
import 'package:waddle/core/game.dart';
import 'package:waddle/core/gym.dart';
import 'package:waddle/core/logic.dart';
import 'package:waddle/core/movement.dart';
import 'package:waddle/core/plan.dart';
import 'package:waddle/core/profile.dart';
import 'package:waddle/data/database.dart';
import 'package:waddle/services/reminders.dart';

// Wednesday.
final now = DateTime(2026, 3, 11, 10);

const gymPlan = Plan(habits: [Habit('workout', 'Workout', 'dumbbell', days: [1, 3, 5])]);

DayLog trained(int ago, {Plan plan = gymPlan}) {
  final d = emptyDay(isoOf(addDays(now, -ago)), plan).copyWith(habitsDone: '["workout"]');
  return d.copyWith(score: scoreOf(d));
}

Profile profile({Plan plan = gymPlan, Map<String, String> more = const {}}) => Profile({'onboarding_completed': 'true', 'plan': plan.encode(), ...more});

Session session(String kind, int ago, {int seconds = 1800, double metres = 0, Map<String, dynamic> info = const {}}) {
  final at = addDays(now, -ago);
  return Session(startedAt: at.millisecondsSinceEpoch, kind: kind, date: isoOf(at), seconds: seconds, metres: metres, kcal: 0, data: jsonEncode(info));
}

void main() {
  setUp(() => clock = () => now);
  tearDown(() => clock = DateTime.now);

  group('companion', () {
    String title(List<DayLog> days, {Map<String, String> more = const {}}) => companionSays(profile(more: more), days, const []).title;

    test('only planned days count as missed', () {
      // Trained on Monday, today is Wednesday: Tuesday was never planned.
      expect(Gap.of({isoOf(addDays(now, -2))}, gymPlan).missed, 0);
      // Friday to Wednesday: only Monday was missed.
      expect(Gap.of({isoOf(addDays(now, -5))}, gymPlan).missed, 1);
      expect(title([trained(2)]), 'Today is an active day');
      expect(title([trained(5)]), 'Never miss twice');
      expect(title([trained(7)]), '7 days since you last moved');
    });

    test('a month away gets an easy week, not a lecture', () {
      final say = companionSays(profile(), [trained(33), trained(30)], const []);
      expect((say.title, say.nudge), ('30 days since you last moved', Nudge.easyWeek));
      expect(title([trained(30)], more: {'easy_until': '2026-03-17'}), 'Easy week, 7 days left');
      expect(title([trained(30), trained(0)]), 'You came back');
      expect(title([trained(5), trained(0)]), 'One miss, not two');
    });

    test('finds the weekday where breaks begin', () {
      // Two good weeks, each followed by a break that starts on a Monday.
      final moved = {'2026-01-05', '2026-01-07', '2026-01-09', '2026-02-04', '2026-02-06'};
      expect(slipperyDay(moved, gymPlan), (weekday: 1, times: 2));
      expect(slipperyDay({'2026-03-06', '2026-03-09'}, gymPlan), null);
    });

    test('an easy week halves goals and keeps the things to avoid', () {
      const plan = Plan(habits: [Habit('sugar', 'S', 'star'), Habit('veg', 'V', 'star'), Habit('adult', 'A', 'star'), Habit('workout', 'W', 'star')], steps: 9000, trackers: [
        Tracker('activeMinutes', 'M', 'clock', step: 5, goal: 45),
        Tracker('screen', 'S', 'phone', goal: 2, atMost: true),
      ]);
      final e = plan.eased;
      expect(e.habits.map((h) => h.id), ['workout', 'sugar', 'adult']);
      expect((e.steps, e.trackers[0].goal, e.trackers[1].goal), (4500, 25, 2));
    });

    test('clean days run up to today and stop at a slip', () {
      DayLog day(int ago, {bool kept = true}) => emptyDay(isoOf(addDays(now, -ago)), gymPlan).copyWith(habitsDone: kept ? '["adult"]' : '[]');
      expect(cleanDays([day(4), day(2), day(1)], 'adult'), 2);
      expect(cleanDays([day(2), day(1), day(0, kept: false).withAnswer('slip-adult', 'Bored')], 'adult'), 0);
    });

    test('habits off their planned day are not in the score', () {
      final tuesday = emptyDay('2026-03-10', gymPlan.copyWith(water: () => 2)).copyWith(waterLitres: 2);
      expect(scoreOf(tuesday), 100);
    });
  });

  group('notifications', () {
    List<Planned> plan(List<DayLog> days, [Map<String, String> more = const {}]) => Reminders.planned(profile(more: more), days: days);

    test('comeback messages start on the first missed planned day', () {
      final first = plan([trained(0)]).where((n) => n.id >= 200 && n.id < 220).toList();
      // Trained today, Wednesday. Friday is planned; if it is missed the message comes on Saturday.
      expect(first.first.at, DateTime(2026, 3, 14, 18));
      expect(first.length, comebackMessages.length);
      expect(plan([trained(40)]).where((n) => n.id >= 200 && n.id < 220), isEmpty);
      expect(plan([trained(0)], {'comeback_nudges': 'false'}).where((n) => n.id >= 200 && n.id < 220), isEmpty);
    });

    test('desk breaks stay inside working hours on weekdays', () {
      final desk = plan([], {'desk_breaks': 'true', 'desk_every': '60'}).where((n) => n.id >= 300).toList();
      expect(desk.length, 5 * 8);
      expect(desk.every((n) => n.at.isAfter(now) && n.at.hour >= 10 && n.at.hour < 18 && n.at.weekday <= 5), true);
      expect(desk.map((n) => n.id).toSet().length, desk.length);
    });
  });

  group('game', () {
    test('coming back pays, and a rest day is not a miss', () {
      int points(List<DayLog> d) => Game.of(d, const []).points;
      final returned = Game.of([trained(12), trained(0)], const []);
      expect(returned.badges.firstWhere((b) => b.name == 'Comeback').done, 1);
      expect(points([trained(9), trained(7)]), 100); // Monday and Wednesday, nothing missed between
      expect(points([trained(9), trained(5)]), 130); // Wednesday was missed
    });

    test('levels need more each time', () {
      expect([1, 2, 3, 4].map(Game.pointsFor), [0, 100, 300, 600]);
      expect((const Game(300, [], []).level, const Game(299, [], []).level), (3, 2));
    });

    test('points from sessions are capped per day', () {
      final one = Game.of(const [], [session('urge', 1, info: {'won': true})]).points;
      final many = [for (var i = 0; i < 20; i++) session('urge', 1, info: {'won': true}).copyWith(startedAt: i)];
      expect((one, Game.of(const [], many).points), (15, 45));
    });
  });

  group('routes', () {
    // One degree of latitude is about 111 km.
    const metre = 1 / 111195;

    test('noise, jumps and pauses do not add distance', () {
      final r = RouteBuilder('walk');
      expect(r.add(13, 80, accuracy: 60, at: 0), false);
      r.add(13, 80, accuracy: 5, at: 0);
      for (var i = 1; i <= 100; i++) {
        r.add(13 + i * 14 * metre, 80, accuracy: 5, at: i * 10);
      }
      expect(r.metres, closeTo(1400, 5));
      final wobble = math.Random(1);
      for (var i = 0; i < 200; i++) {
        r.add(13 + 1400 * metre + (wobble.nextDouble() - 0.5) * 5 * metre, 80, accuracy: 8, at: 1010 + i * 2);
      }
      expect(r.metres, closeTo(1400, 15));
      expect(r.add(13.05, 80, accuracy: 5, at: 1420), false);
      r.pause();
      r.add(13.05, 80, accuracy: 5, at: 1421);
      expect(r.metres, closeTo(1400, 15));
    });

    test('storage keeps about a metre, splits and pace add up', () {
      final points = <Point>[for (var i = 0; i <= 250; i++) Point(-33.8 + i * 10 * metre, 151.2, i * 6)];
      final back = decodeRoute(encodeRoute(points));
      expect(back.length, points.length);
      expect(metresBetween(points[137].lat, points[137].lon, back[137].lat, back[137].lon), lessThan(1.2));
      expect(splitsOf(points), [600, 600]);
      expect((paceText('run', 2500, 1500), paceText('ride', 10000, 1800), clockText(3725)), ('10:00 /km', '20.0 km/h', '1:02:05'));
      expect(gpxOf('run', now, points).split('<trkpt').length - 1, 251);
    });

    test('energy estimates', () {
      expect(kcalFor('walk', kg: 70, seconds: 3600, metres: 4800), 245);
      expect(kcalFor('run', kg: 70, seconds: 3600, metres: 10000), 700);
    });
  });

  group('gaining weight', () {
    test('trend, progress and advice point up', () {
      final days = [for (var i = 20; i >= 0; i--) emptyDay(isoOf(addDays(now, -i)), const Plan()).copyWith(weightKg: Value(62 - i * 0.03))];
      final t = trendOf(days)!;
      expect(t.arrival(65, gain: true), isNotNull);
      expect(t.arrival(65), isNotNull); // already lighter than that
      expect(progressOf(start: 60, current: 62, goal: 64), 0.5);
      expect(insightFor(days, const Plan(gain: true), goalKg: 65).title, 'On track');
      final fast = [for (var i = 20; i >= 0; i--) emptyDay(isoOf(addDays(now, -i)), const Plan()).copyWith(weightKg: Value(62 - i * 0.1))];
      expect(insightFor(fast, const Plan(gain: true), goalKg: 65).title, 'A bit fast');
    });

    test('calories are a floor when gaining and a limit when losing', () {
      const plan = Plan(calories: 2500);
      expect(plan.allTrackers.single.kept(2600), false);
      expect(plan.copyWith(gain: true).allTrackers.single.kept(2600), true);
      expect(caloriesFor(kg: 80, cm: 180, age: 30, male: true, activity: 1.2, gain: false), 1800);
      expect(caloriesFor(kg: 45, cm: 150, age: 60, male: false, activity: 1.2, gain: false), 1200);
    });
  });

  test('gym: last time and best set', () {
    final old = session('gym', 3, info: {'sets': {'Squat': [[60, 8], [60, 7]]}});
    final sessions = [old, session('gym', 1, info: {'sets': {'Bench press': [[40, 8]]}})];
    expect(lastTime(sessions, 'Squat'), [(kg: 60.0, reps: 8), (kg: 60.0, reps: 7)]);
    expect(lastTime(sessions, 'Deadlift'), null);
    expect(bestOf([(kg: 67.5, reps: 5)]) > bestOf(setsOf(old)['Squat']!), true);
  });
}
