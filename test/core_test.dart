import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' hide Session;
import 'package:waddle/core/companion.dart';
import 'package:waddle/core/dates.dart';
import 'package:waddle/core/movement.dart';
import 'package:waddle/core/logic.dart';
import 'package:waddle/core/plan.dart';
import 'package:waddle/core/plugins.dart';
import 'package:waddle/core/profile.dart';
import 'package:waddle/core/units.dart';
import 'package:waddle/data/database.dart';
import 'package:waddle/services/backup.dart';
import 'package:waddle/services/reminders.dart';
import 'package:waddle/services/reports.dart';

DayLog dayAt(int ago, {double? kg, Plan plan = const Plan(water: 2)}) =>
    emptyDay(isoOf(addDays(DateTime.now(), -ago)), plan).copyWith(weightKg: Value(kg));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('score', () {
    const plan = Plan(habits: [Habit('a', 'A', 'star')], water: 2, steps: 5000, calories: 1800);
    final day = emptyDay('2026-01-01', plan);

    test('every item weighs the same and an empty day scores 0', () {
      expect(scoreOf(day), 0);
      expect(scoreOf(day.copyWith(habitsDone: '["a"]')), 25);
      expect(scoreOf(day.copyWith(habitsDone: '["a"]', waterLitres: 2, stepCount: 5000, calories: const Value(1800))), 100);
      expect(scoreOf(day.copyWith(calories: const Value(1801))), 0);
    });

    test('a rest day only asks for water and sleep', () {
      expect(scoreOf(day.copyWith(restDay: true, waterLitres: 2)), 100);
    });

    test('plugin trackers with a goal count, others do not', () {
      final p = Plan(trackers: [Plugin.tracker('screen'), Plugin.tracker('study'), Plugin.tracker('hips'), Plugin.tracker('reflection')]);
      final d = emptyDay('2026-01-01', p);
      expect(scoreItems(d).length, 2);
      expect(scoreOf(d.withNumber('screen', 3)), 50, reason: 'a limit is kept at or under it');
      expect(scoreOf(d.withNumber('screen', 0).withNumber('study', 2)), 100);
      expect(scoreOf(d.withNumber('screen', 3.5)), 0);
    });
  });

  group('plugins', () {
    test('ids are unique across the catalogue and the built-ins', () {
      final ids = [
        for (final p in Plugin.all) ...p.ids,
        ...Habit.suggestions.map((h) => h.id),
        'water', 'steps', 'sleep', 'calories', 'waist',
      ];
      expect(ids.toSet().length, ids.length);
    });

    test('switch on and off without touching the rest of the plan', () {
      for (final p in Plugin.all) {
        final on = p.addTo(p.addTo(Plan.starter));
        expect(p.usedIn(on), p.ids.length);
        expect(p.removeFrom(on).encode(), Plan.starter.encode());
      }
    });

    test('a plan with everything in it survives storage', () {
      var plan = Plan.starter.copyWith(calories: () => 1900, waist: true);
      for (final p in Plugin.all) {
        plan = p.addTo(plan);
      }
      plan = plan.copyWith(trackers: [...plan.trackers, Tracker.custom('Stairs', unit: 'floors', goal: 40, atMost: true)]);
      expect(Plan.decode(plan.encode()).encode(), plan.encode());
      expect(plan.trackers.last.step, 4);
    });
  });

  test('answers of every kind are stored and removed', () {
    final d = emptyDay('2026-01-01', Plan.starter).withNumber('hips', 98.5).withAnswer('reflection', 'Slept well').withNumber('steps', 4000);
    expect(d.number('hips'), 98.5);
    expect(d.number('steps'), 4000);
    expect(d.answer('reflection'), 'Slept well');
    expect(d.withNumber('hips', null).number('hips'), null);
  });

  group('trend', () {
    test('needs three weigh-ins over five days', () {
      expect(trendOf([dayAt(1, kg: 80), dayAt(0, kg: 79)]), null);
      expect(trendOf([dayAt(3, kg: 80), dayAt(1, kg: 80), dayAt(0, kg: 79)]), null);
    });

    test('finds slope and arrival', () {
      final days = [for (var i = 20; i >= 0; i--) dayAt(i, kg: 90 + i * 0.1)];
      final t = trendOf(days)!;
      expect(t.perWeek, closeTo(-0.7, 1e-6));
      expect(t.level, closeTo(90, 1e-6));
      expect(daysBetween(DateTime.now(), t.arrival(88)!), inInclusiveRange(20, 21));
      expect(trendOf([for (var i = 20; i >= 0; i--) dayAt(i, kg: 80)])!.arrival(70), null);
    });

    test('warns about a fast drop', () {
      final days = [for (var i = 14; i >= 0; i--) dayAt(i, kg: 90 + i * 0.3)];
      expect(insightFor(days, const Plan(), goalKg: 70).title, 'That is a fast drop');
    });
  });

  test('streak survives an open today and breaks on a gap', () {
    expect(streakOf([dayAt(3), dayAt(2), dayAt(1)]).days, 3);
    expect(streakOf([dayAt(3), dayAt(1), dayAt(0)]).days, 2);
    expect(streakOf([dayAt(2)]).days, 0);
    // Seven days earn a shield, which pays for the one missed after them.
    expect(streakOf([for (var i = 9; i >= 0; i--) if (i != 2) dayAt(i)]), (days: 9, shields: 0));
    expect(streakOf([for (var i = 11; i >= 0; i--) if (i != 3 && i != 4) dayAt(i)]).days, 3);
  });

  test('body numbers', () {
    expect(bmiOf(70, 175), closeTo(22.86, 0.01));
    expect(bmiLabel(24.9), 'Healthy');
    expect(lowestHealthyKg(170), closeTo(53.5, 0.1));
    expect(progressOf(start: 150, current: 120, goal: 90), 0.5);
    expect(WeightUnit.lb.toKg(WeightUnit.lb.fromKg(81.3)), closeTo(81.3, 1e-9));
  });

  test('reminders go to the next local time', () {
    final now = DateTime(2026, 3, 10, 9, 30);
    clock = () => now;
    addTearDown(() => clock = DateTime.now);
    DateTime next(int hour, {bool skipToday = false}) => Reminders.nextAt(hour, 0, skipToday: skipToday);
    expect(next(8), DateTime(2026, 3, 11, 8));
    expect(next(21), DateTime(2026, 3, 10, 21));
    expect(next(21, skipToday: true), DateTime(2026, 3, 11, 21));
  });

  group('database', () {
    test('version 4 history and trackers move over', () async {
      final raw = sqlite3.openInMemory()
        ..execute('''
CREATE TABLE check_ins (id INTEGER PRIMARY KEY AUTOINCREMENT, date TEXT NOT NULL UNIQUE, weight_kg REAL,
  gym_attended TEXT NOT NULL DEFAULT 'yes', workout_type TEXT NOT NULL DEFAULT 'Push Day', cardio_done INTEGER NOT NULL DEFAULT 0,
  step_count INTEGER NOT NULL DEFAULT 8000, workout_done INTEGER NOT NULL DEFAULT 0, avoided_sugar INTEGER NOT NULL DEFAULT 0,
  avoided_junk INTEGER NOT NULL DEFAULT 0, avoided_biryani_fast_food INTEGER NOT NULL DEFAULT 0, avoided_porno INTEGER NOT NULL DEFAULT 0,
  no_instagram INTEGER NOT NULL DEFAULT 0, no_reels_shorts INTEGER NOT NULL DEFAULT 0, no_doom_scrolling INTEGER NOT NULL DEFAULT 0,
  study_hours REAL NOT NULL DEFAULT 0, ddia_mins INTEGER NOT NULL DEFAULT 0, leetcode_completed INTEGER NOT NULL DEFAULT 0,
  integrity_score INTEGER NOT NULL DEFAULT 85, in_recovery_mode INTEGER NOT NULL DEFAULT 0, recovery_reason TEXT,
  cravings_resisted_count INTEGER NOT NULL DEFAULT 0, daily_conversation_prompt TEXT, daily_conversation_answer TEXT,
  is_bootstrap_record INTEGER NOT NULL DEFAULT 0, productivity INTEGER NOT NULL DEFAULT 3, water_litres REAL NOT NULL DEFAULT 2,
  sleep_hours REAL NOT NULL DEFAULT 7, mood INTEGER NOT NULL DEFAULT 3, notes TEXT, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL);
CREATE TABLE ai_cache (id INTEGER PRIMARY KEY);
CREATE TABLE settings_table (key TEXT NOT NULL PRIMARY KEY, value TEXT NOT NULL);
INSERT INTO settings_table VALUES ('onboarding_completed','true'),('study_duration_goal_hours','4'),('daily_step_goal','9000');
INSERT INTO check_ins (date, weight_kg, workout_type, avoided_sugar, no_instagram, leetcode_completed, study_hours, ddia_mins, daily_conversation_answer, integrity_score, created_at, updated_at)
  VALUES ('2026-01-05', 81.4, 'Leg Day', 1, 1, 1, 3.5, 25, 'Went to bed early', 72, 1, 1);
INSERT INTO check_ins (date, gym_attended, created_at, updated_at) VALUES ('2026-01-06', 'no', 1, 1);
PRAGMA user_version = 4;''');
      final db = AppDatabase(NativeDatabase.opened(raw));
      final days = await db.allDays();
      expect(days.length, 2);
      final d = days.first;
      expect((d.weightKg, d.score), (81.4, 72));
      expect(d.done, {'workout', 'sugar', 'instagram', 'coding'});
      expect((d.answer('workoutType'), d.number('study'), d.number('reading'), d.answer('reflection')), ('Leg Day', 3.5, 25.0, 'Went to bed early'));
      expect(days.last.answer('workoutType'), null);
      final plan = Profile(await db.allSettings()).plan;
      expect(plan.steps, 9000);
      expect(plan.trackers.firstWhere((t) => t.id == 'study').goal, 4);
      expect(plan.has('reels') && plan.has('adult') && plan.has('cardio'), true);
      await db.saveDay(d.copyWith(stepCount: 0));
      expect((await db.day('2026-01-05'))!.stepCount, 0);
      await db.close();
    });

    test('a backup comes back complete, and a bad one changes nothing', () async {
      final a = AppDatabase(NativeDatabase.memory());
      final b = AppDatabase(NativeDatabase.memory());
      await a.setSettings({'user_name': 'Sam', 'map_file': '/old/phone', 'live_route': '{}'});
      const walk = Session(startedAt: 5, kind: 'walk', date: '2026-01-05', seconds: 700, metres: 900, kcal: 40, data: '{}');
      await a.saveSession(walk, route: encodeRoute([const Point(13.08, 80.27, 0), const Point(13.09, 80.27, 700)]));
      await a.saveDay(dayAt(1, kg: 101.2).withNumber('hips', 99).copyWith(notes: const Value('ok')));
      final file = await exportBackup(a);
      expect(await restoreBackup(b, file), 1);
      expect((await b.allDays()).single.copyWith(id: 0), (await a.allDays()).single.copyWith(id: 0));
      expect(await b.allSettings(), {'user_name': 'Sam'});

      expect((await b.allSessions()).single, walk);
      final last = decodeRoute((await b.route(5))!).last;
      expect((last.lat, last.lon, last.at), (13.09, 80.27, 700));

      final broken = (jsonDecode(file) as Map<String, dynamic>)..['days'] = [(jsonDecode(file)['days'] as List).first, {'date': 'x'}];
      for (final bad in ['hello', '{}', jsonEncode(broken), jsonEncode({'app': 'waddle', 'version': 99, 'days': <Object>[]})]) {
        await expectLater(restoreBackup(b, bad), throwsFormatException);
      }
      expect((await b.allDays()).length, 1);
      await a.close();
      await b.close();
    });

    test('a backup from version 1 keeps its habits and study hours', () async {
      final db = AppDatabase(NativeDatabase.memory());
      await restoreBackup(db, jsonEncode([
        {'id': 4, 'date': '2026-01-05', 'weightKg': 80, 'workoutDone': true, 'avoidedSugar': true, 'noReelsShorts': true, 'studyHours': 2, 'integrityScore': 66, 'inRecoveryMode': true, 'createdAt': 1, 'updatedAt': 1},
      ]));
      final d = (await db.allDays()).single;
      expect(d.done, {'workout', 'sugar', 'reels'});
      expect((d.weightKg, d.score, d.number('study'), d.restDay), (80.0, 66, 2.0, true));
      await db.close();
    });
  });

  group('reports', () {
    test('CSV escapes text, defuses formulas and has a column per plugin tracker', () {
      final plan = Plan(trackers: [Plugin.tracker('hips'), Plugin.tracker('meals')]);
      final csv = csvOf([dayAt(0, kg: 80, plan: plan).withNumber('hips', 98.5).withAnswer('meals', '=1+1').copyWith(notes: const Value('a, "b"'))], const Profile({}));
      expect(csv.split('\r\n').first, endsWith('Notes,Hips (cm),What I ate'));
      expect(csv, contains('"a, ""b""",98.5,\'=1+1'));
    });

    test('PDF is made for a full and an empty history', () async {
      for (final days in [<DayLog>[], [for (var i = 60; i >= 0; i--) dayAt(i, kg: 80)]]) {
        expect(ascii.decode((await pdfOf(days, const Profile({'user_name': 'Łucja'}))).sublist(0, 5)), '%PDF-');
      }
      expect(await rootBundle.loadString('assets/fonts/OFL-Outfit.txt'), contains('SIL'));
    });
  });
}
