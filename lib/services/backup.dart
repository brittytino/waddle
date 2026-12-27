import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/dates.dart';
import '../core/movement.dart';
import '../core/plan.dart';
import '../data/database.dart';
import '../data/legacy.dart';

const _version = 5;

Future<String> exportBackup(AppDatabase db) async => const JsonEncoder.withIndent('  ').convert({
      'app': 'waddle',
      'version': _version,
      'settings': await db.allSettings(),
      'days': [for (final d in await db.allDays()) d.toJson()],
      'sessions': [for (final s in await db.allSessions()) s.toJson()],
      'routes': [for (final r in await db.allRoutes()) r.toJson()],
      'plays': [for (final p in await db.allPlays()) [p.at, p.title, p.artist, p.seconds]],
    });

/// Writes a backup to a temporary file and opens the phone's share menu, where
/// WhatsApp, Google Drive and everything else that takes files shows up.
Future<bool> shareBackup(AppDatabase db) async {
  final folder = await getTemporaryDirectory();
  final file = File(p.join(folder.path, 'waddle-backup-$todayIso.json'));
  await file.writeAsString(await exportBackup(db));
  final result = await SharePlus.instance.share(ShareParams(files: [XFile(file.path, mimeType: 'application/json')], subject: 'Waddle backup $todayIso'));
  return result.status != ShareResultStatus.dismissed;
}

/// Merges a backup and returns how many days it held. Days in the file replace the
/// same days here, other days stay. Nothing is written unless the whole file is valid.
Future<int> restoreBackup(AppDatabase db, String source) async {
  final List<DayLog> days;
  var sessions = <Session>[];
  var routes = <RouteRow>[];
  var plays = <Play>[];
  final settings = <String, String>{};
  final Object? data;
  try {
    data = jsonDecode(source);
  } on FormatException {
    throw const FormatException('This file is not a Waddle backup.');
  }
  if (data is Map<String, dynamic> && data['app'] == 'waddle' && data['days'] is List) {
    if ((data['version'] as num? ?? 0) > _version) {
      throw const FormatException('This backup was made by a newer version of the app.');
    }
    if (data['settings'] case final Map<String, dynamic> s) {
      settings.addAll({for (final e in s.entries) if (e.value is String) e.key: e.value as String});
    }
  } else if (data is! List) {
    throw const FormatException('This file is not a Waddle backup.');
  }
  try {
    final rows = data is List ? data : (data as Map<String, dynamic>)['days'] as List;
    days = [for (final r in rows) _day(r as Map<String, dynamic>)];
    if (data is Map<String, dynamic>) {
      sessions = [for (final r in data['sessions'] as List? ?? const []) Session.fromJson(r as Map<String, dynamic>)];
      routes = [for (final r in data['routes'] as List? ?? const []) RouteRow.fromJson(r as Map<String, dynamic>)];
      plays = [for (final r in data['plays'] as List? ?? const []) if (r case [final int at, final String title, final String artist, final int seconds]) Play(at: at, title: title, artist: artist, seconds: seconds)];
      for (final s in sessions) {
        dateOf(s.date);
        s.info; // both throw on damaged data
      }
      for (final r in routes) {
        decodeRoute(r.points);
      }
    }
  } catch (_) {
    throw const FormatException('This backup is damaged, so nothing was restored.');
  }
  await db.transaction(() async {
    for (final d in days) {
      await db.saveDay(d);
    }
    for (final s in sessions) {
      await db.saveSession(s);
    }
    await db.saveRoutes(routes);
    await db.savePlays(plays);
    // These belong to the phone the backup was made on.
    await db.setSettings(settings..removeWhere((k, _) => k == 'map_file' || k.startsWith('live_') || k.startsWith('heart_') || k.startsWith('health_')));
  });
  return days.length;
}

DayLog _day(Map<String, dynamic> j) {
  final date = j['date'] as String;
  if (isoOf(dateOf(date)) != date) throw const FormatException('date');
  final blank = emptyDay(date, Plan.starter).toJson();
  // Files saved before version 3 have one field per habit.
  final old = legacyAnswers(j.map((k, v) => MapEntry(k.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}'), v)));
  final legacy = <String, dynamic>{
    if (j['habitsDone'] == null) ...{
      'habitsDone': jsonEncode(old.habits),
      'extras': jsonEncode(old.extras),
      'plan': legacyPlan(const {}).encode(),
      'restDay': j['inRecoveryMode'] == true,
    },
    if (j['integrityScore'] != null) 'score': j['integrityScore'],
  };
  final all = {...blank, ...j, ...legacy, 'id': 0}..removeWhere((k, _) => !blank.containsKey(k));
  for (final k in ['weightKg', 'waterLitres', 'sleepHours', 'waistCm']) {
    all[k] = (all[k] as num?)?.toDouble();
  }
  final day = DayLog.fromJson(all);
  day.done; // these throw if the lists are not valid
  day.answers;
  final kg = day.weightKg;
  if (kg != null && (kg < 20 || kg > 400)) throw const FormatException('weight');
  return day;
}
