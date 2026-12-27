import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/dates.dart';
import '../core/logic.dart';
import '../core/plan.dart';
import '../core/profile.dart';
import '../core/schedule.dart';
import '../services/reminders.dart';
import 'database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final remindersProvider = Provider((_) => Reminders());

/// Every logged day, oldest first.
final daysProvider = StreamProvider<List<DayLog>>((ref) => ref.watch(databaseProvider).watchDays());

final sessionsProvider = StreamProvider<List<Session>>((ref) => ref.watch(databaseProvider).watchSessions());

final playsProvider = StreamProvider<List<Play>>((ref) => ref.watch(databaseProvider).watchPlays());

final profileProvider = StreamProvider<Profile>((ref) => ref.watch(databaseProvider).watchSettings().map(Profile.new));

/// The day as logged, or an empty one that is not saved until something changes.
final dayProvider = Provider.family<DayLog, String>((ref, iso) {
  final days = ref.watch(daysProvider).value ?? const [];
  final profile = ref.watch(profileProvider).value;
  final plan = (iso == todayIso ? profile?.todayPlan : profile?.plan) ?? Plan.starter;
  for (final d in days.reversed) {
    if (d.date == iso) return d;
  }
  return emptyDay(iso, plan);
});

final journalProvider = Provider(Journal.new);

/// All writes go through here.
class Journal {
  final Ref _ref;

  Journal(this._ref);

  AppDatabase get _db => _ref.read(databaseProvider);

  /// Changes one day. Reads and writes in one transaction, so quick taps never undo each other.
  Future<void> edit(String iso, DayLog Function(DayLog day) change) async {
    final profile = Profile(await _db.allSettings());
    await _db.transaction(() async {
      var day = await _db.day(iso) ?? emptyDay(iso, iso == todayIso ? profile.todayPlan : profile.plan);
      // Today always follows the current plan; past days keep the one they were logged with.
      if (iso == todayIso) day = day.copyWith(plan: profile.todayPlan.encode());
      day = change(day);
      await _db.saveDay(day.copyWith(
        score: scoreOf(day),
        isBootstrapRecord: false,
        updatedAt: clock().millisecondsSinceEpoch,
      ));
    });
    unawaited(syncReminders());
  }

  Future<void> toggleHabit(String iso, String id) => edit(iso, (d) {
        final done = d.done;
        done.contains(id) ? done.remove(id) : done.add(id);
        return d.copyWith(habitsDone: jsonEncode(done.toList()));
      });

  Future<void> deleteDay(String iso) => _db.deleteDay(iso);

  Future<void> set(Map<String, String> values) async {
    await _db.setSettings(values);
    if ((values.containsKey('plan') || values.containsKey('easy_until') || values.containsKey('target_weight_kg')) && await _db.day(todayIso) != null) {
      await edit(todayIso, (d) => d); // re-score today against the new plan
    } else {
      unawaited(syncReminders());
    }
  }

  Future<void> savePlan(Plan plan) => set({'plan': plan.encode()});

  /// Saves a session and fills in whatever it proves about its day.
  Future<void> addSession(Session s, {String? route}) async {
    await _db.saveSession(s, route: route);
    if (s.kind == 'urge' && !s.won) {
      final what = s.info['what'] as String? ?? '';
      await edit(s.date, (d) {
        final done = d.done..remove(what);
        return d.withAnswer('slip-$what', s.info['trigger'] as String? ?? '').copyWith(habitsDone: jsonEncode(done.toList()));
      });
      return;
    }
    await edit(s.date, (d) {
      final plan = d.dayPlan;
      final done = d.done;
      if (s.kind == 'sport') done.addAll({'workout', 'cardio'}.where(plan.has));
      if (s.kind == 'gym' || s.isRoute && s.seconds >= 600) {
        if (s.kind == 'gym') done.addAll({'workout', 'lift'}.where(plan.has));
        if (s.isRoute) done.addAll({'cardio', if (s.kind == 'walk') 'walk' else 'workout'}.where(plan.has));
      }
      var day = d.copyWith(habitsDone: jsonEncode(done.toList()));
      void add(String id, double amount) {
        if (amount > 0 && plan.trackers.any((t) => t.id == id)) {
          day = day.withNumber(id, double.parse(((day.number(id) ?? 0) + amount).toStringAsFixed(2)));
        }
      }

      if (s.isMoving) add('activeMinutes', (s.seconds / 60).roundToDouble());
      if (s.isRoute) add('distance', s.metres / 1000);
      if (s.kind == 'focus') add('study', s.seconds / 3600);
      return day;
    });
  }

  // A focus block runs on the clock, not in memory, so closing the app does not stop it.
  Future<void> startFocus(int minutes, String task) async {
    final start = clock();
    await _db.setSettings({'live_focus': jsonEncode({'start': start.millisecondsSinceEpoch, 'minutes': minutes, 'task': task})});
    await _ref.read(remindersProvider).timer(start.add(Duration(minutes: minutes)), 'Block finished', 'Stand up and leave the desk for a few minutes.');
  }

  /// Saves the block if its time is up, or when [stop] is set and it ran ten minutes or more.
  Future<Session?> settleFocus({bool stop = false}) async {
    final live = Profile(await _db.allSettings()).liveFocus;
    if (live == null) return null;
    final ran = clock().difference(live.start).inSeconds;
    final over = ran >= live.minutes * 60;
    if (!over && !stop) return null;
    await _db.setSettings({'live_focus': ''});
    if (!over) await _ref.read(remindersProvider).timer(null, '', '');
    if (!over && ran < 600) return null;
    final s = Session(
      startedAt: live.start.millisecondsSinceEpoch, kind: 'focus', date: isoOf(live.start), seconds: over ? live.minutes * 60 : ran, metres: 0, kcal: 0, data: jsonEncode({'task': live.task}),
    );
    await addSession(s);
    return s;
  }

  /// Changes the plan of one date, and forgets changes from more than two months ago.
  Future<void> changeDay(String iso, DayChange Function(DayChange) change) async {
    final profile = Profile(await _db.allSettings());
    final old = DayChange.key(isoOf(addDays(clock(), -60)));
    await set({
      for (final e in profile.values.entries)
        if (e.key.startsWith('day_') && e.key.compareTo(old) < 0 && e.value.isNotEmpty) e.key: '',
      DayChange.key(iso): change(DayChange.of(profile, iso)).encode(),
    });
  }

  /// Leaves a turn out on [from] and puts it on [to] instead.
  Future<void> moveTurn(Turn t, String from, String to) async {
    await changeDay(from, (d) => d.add.any((s) => s.id == t.slot.id) ? d.minus(t.slot.id) : d.movedTo(t.slot.id, to));
    await changeDay(to, (d) => d.plus(Slot.make(t.slot.kind, t.slot.label, const [], t.minute)));
  }

  /// A lighter plan for seven days, starting today.
  Future<void> startEasyWeek() => set({'easy_until': isoOf(addDays(clock(), 6))});

  Future<void>? _syncing;
  bool _again = false;

  /// Brings the phone's reminders up to date. Nothing waits for this, and calls that
  /// come in while it runs are served by one more round.
  Future<void> syncReminders() {
    _again = true;
    return _syncing ??= () async {
      try {
        while (_again) {
          _again = false;
          await _syncOnce();
        }
      } catch (e) {
        debugPrint('Reminders: $e');
      } finally {
        _syncing = null;
      }
    }();
  }

  Future<void> _syncOnce() async {
    final profile = Profile(await _db.allSettings());
    final today = await _db.day(todayIso);
    final water = profile.plan.water;
    await _ref.read(remindersProvider).sync(profile, doneToday: {
      if (today?.weightKg != null) Reminder.morning,
      if (today != null && water != null && today.waterLitres >= water) Reminder.hydration,
      if (today != null && today.done.any(Habit.moving.contains)) Reminder.workout,
      if (today != null && today.score >= 100) Reminder.evening,
    }, days: await _db.allDays(), sessions: await _db.allSessions());
  }
}
