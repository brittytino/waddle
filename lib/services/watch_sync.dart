import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:drift/drift.dart' show Value;

import '../core/dates.dart';
import '../core/movement.dart';
import '../data/database.dart';
import '../data/providers.dart';
import 'native.dart';
import 'tracker.dart';
import 'watch_files.dart';

/// Brings workouts recorded elsewhere into the log, each one once.
class WatchSync {
  final Ref _ref;
  bool _busy = false;

  WatchSync(this._ref);

  AppDatabase get _db => _ref.read(databaseProvider);

  /// Whether half of the shorter one overlaps: then it is the same workout, recorded twice.
  static bool same(Session a, int start, int seconds) {
    final overlap = math.min(a.startedAt + a.seconds * 1000, start + seconds * 1000) - math.max(a.startedAt, start);
    return overlap > 0 && overlap >= 500 * math.min(a.seconds, seconds);
  }

  Future<int> _kcal(String kind, int seconds, double metres) async {
    final days = await _db.allDays();
    final profile = _ref.read(profileProvider).value;
    var kg = profile?.startKg ?? 70;
    for (final d in days) {
      kg = d.weightKg ?? kg;
    }
    return kcalFor(kind, kg: kg, seconds: seconds, metres: metres);
  }

  /// Adds a workout from a file. Returns null when it is already there.
  Future<Session?> addFile(String name, Uint8List bytes) async {
    final w = await compute(_read, (name, bytes));
    if (w.seconds < 10) throw FormatException('$name is too short to keep.');
    final start = w.start.millisecondsSinceEpoch;
    if ((await _db.allSessions()).any((s) => s.isMoving && same(s, start, w.seconds))) return null;
    final info = w.points.length > 1 ? routeInfo(w.points, moving: _moving(w)) : <String, Object?>{};
    final s = Session(
      startedAt: start, kind: w.kind, date: isoOf(w.start), seconds: w.seconds, metres: w.metres,
      kcal: w.kcal > 0 ? w.kcal : await _kcal(w.kind, w.seconds, w.metres),
      data: jsonEncode({...info, if (w.heart != null) 'heart': w.heart, if (w.top != null) 'top': w.top, 'from': 'file'}),
    );
    await _ref.read(journalProvider).addSession(s, route: w.points.length > 1 ? encodeRoute(w.points) : null);
    return s;
  }

  static int _moving(Workout w) {
    final r = RouteBuilder(w.kind);
    for (final p in w.points) {
      r.add(p.lat, p.lon, accuracy: 5, at: p.at);
    }
    return math.min(w.seconds, r.movingSeconds);
  }

  /// Reads Health Connect. Returns how many workouts were new, or null when it is not in use.
  Future<int?> sync({bool force = false}) async {
    final settings = await _db.allSettings();
    if (settings['health_on'] != 'true' || _busy) return null;
    final last = int.tryParse(settings['health_at'] ?? '') ?? 0;
    final now = clock().millisecondsSinceEpoch;
    if (!force && now - last < 600000) return null;
    _busy = true;
    try {
      // Watches often deliver hours late, so always look back three days. The first time, thirty.
      final since = last == 0 ? addDays(clock(), -30) : addDays(DateTime.fromMillisecondsSinceEpoch(last), -3);
      final data = await _ref.read(nativeProvider).readHealth(since.millisecondsSinceEpoch);
      if (data == null) return null;
      final added = await take(data);
      await _db.setSettings({'health_at': '$now'});
      return added;
    } finally {
      _busy = false;
    }
  }

  @visibleForTesting
  Future<int> take(Map<String, dynamic> data) async {
    final journal = _ref.read(journalProvider);
    final known = [for (final s in await _db.allSessions()) if (s.isMoving) s];
    final removed = (await _db.allSettings())['health_removed'] ?? '';
    var added = 0;
    for (final raw in data['workouts'] as List) {
      final w = raw as Map<String, dynamic>;
      final start = w['start'] as int;
      final seconds = ((w['end'] as int) - start) ~/ 1000;
      if (seconds < 60 || removed.contains(w['id'] as String) || known.any((s) => same(s, start, seconds))) continue;
      final kind = kindOf(w['type'] as int);
      final metres = kind == 'gym' || kind == 'sport' ? 0.0 : (w['metres'] as num? ?? 0).toDouble();
      final title = w['title'] as String;
      final s = Session(
        startedAt: start, kind: kind, date: isoOf(DateTime.fromMillisecondsSinceEpoch(start)), seconds: seconds, metres: metres,
        kcal: (w['kcal'] as num?)?.round() ?? await _kcal(kind, seconds, metres),
        data: jsonEncode({
          if (kind == 'gym' || kind == 'sport') 'name': title.isEmpty ? (kind == 'gym' ? 'Gym' : 'Sport') : title,
          if (w['heart'] != null) 'heart': w['heart'], if (w['top'] != null) 'top': w['top'],
          'from': w['app'], 'health': w['id'], if (w['route'] == 'yes') 'route': true,
        }),
      );
      await journal.addSession(s);
      known.add(s);
      added++;
    }

    // Steps, sleep and weight fill gaps in days that exist, never replace what was typed.
    final logged = {for (final d in await _db.allDays()) d.date};
    Future<void> fill(Map<String, dynamic> row, DayLog Function(DayLog) change) async {
      final iso = row['date'] as String;
      if (!logged.contains(iso) && iso != todayIso) return;
      final before = await _db.day(iso);
      if (before != null && change(before) == before) return;
      await journal.edit(iso, change);
      logged.add(iso);
    }

    for (final r in data['steps'] as List) {
      final steps = ((r as Map<String, dynamic>)['steps'] as num).toInt();
      await fill(r, (d) => steps > d.stepCount && d.dayPlan.steps != null ? d.withNumber('steps', steps.toDouble()) : d);
    }
    for (final r in data['sleep'] as List) {
      final hours = ((r as Map<String, dynamic>)['hours'] as num).toDouble();
      if (hours < 1 || hours > 16) continue;
      await fill(r, (d) => d.sleepHours == 0 && d.dayPlan.sleep != null ? d.withNumber('sleep', (hours * 4).round() / 4) : d);
    }
    for (final r in data['weight'] as List) {
      final kg = ((r as Map<String, dynamic>)['kg'] as num).toDouble();
      if (kg < 20 || kg > 400) continue;
      await fill(r, (d) => d.weightKg == null ? d.copyWith(weightKg: Value(double.parse(kg.toStringAsFixed(2)))) : d);
    }
    return added;
  }

  /// Fetches the route of a workout that came through Health Connect. Android asks first.
  Future<bool> fetchRoute(Session s) async {
    final raw = await _ref.read(nativeProvider).healthRoute(s.info['health'] as String);
    if (raw == null || raw.length < 2) return false;
    final points = [
      for (final p in raw)
        Point((p['lat'] as num).toDouble(), (p['lon'] as num).toDouble(), ((p['at'] as int) - s.startedAt) ~/ 1000, alt: (p['alt'] as num?)?.toDouble()),
    ];
    final info = s.info;
    await _db.saveSession(
      s.copyWith(data: jsonEncode({...routeInfo(points, moving: s.seconds), ...info..remove('route')})),
      route: encodeRoute(points),
    );
    return true;
  }

  /// Health Connect's exercise types.
  static String kindOf(int type) => switch (type) {
        56 || 57 => 'run',
        79 || 37 => 'walk',
        8 || 9 => 'ride',
        70 || 81 || 13 => 'gym',
        _ => 'sport',
      };
}

Workout _read((String, Uint8List) file) => readWorkout(file.$1, file.$2);

final watchSyncProvider = Provider(WatchSync.new);
