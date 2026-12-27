import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../core/dates.dart';
import '../core/plan.dart';
import 'legacy.dart';

part 'database.g.dart';

/// One row per calendar day.
@DataClassName('DayLog')
class CheckIns extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text().unique()(); // YYYY-MM-DD
  RealColumn get weightKg => real().nullable()();
  TextColumn get habitsDone => text().withDefault(const Constant('[]'))(); // JSON list of habit ids
  TextColumn get extras => text().withDefault(const Constant('{}'))(); // JSON map of tracker id to number or text
  TextColumn get plan => text().withDefault(const Constant(''))(); // the Plan in force that day
  IntColumn get score => integer().named('integrity_score').withDefault(const Constant(0))();
  IntColumn get stepCount => integer().withDefault(const Constant(0))();
  RealColumn get waterLitres => real().withDefault(const Constant(0))();
  RealColumn get sleepHours => real().withDefault(const Constant(0))();
  IntColumn get calories => integer().nullable()();
  RealColumn get waistCm => real().nullable()();
  IntColumn get cravingsResistedCount => integer().withDefault(const Constant(0))();
  BoolColumn get restDay => boolean().named('in_recovery_mode').withDefault(const Constant(false))();
  IntColumn get mood => integer().withDefault(const Constant(0))(); // 1 to 5, 0 when not set
  TextColumn get notes => text().nullable()();
  BoolColumn get isBootstrapRecord => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}

/// Anything with a beginning and an end: a walk, run, ride, gym workout, focus block or urge.
@DataClassName('Session')
class Sessions extends Table {
  IntColumn get startedAt => integer()(); // milliseconds since 1970, also the id
  TextColumn get kind => text()(); // walk, run, ride, gym, focus, urge
  TextColumn get date => text()();
  IntColumn get seconds => integer().withDefault(const Constant(0))();
  RealColumn get metres => real().withDefault(const Constant(0))();
  IntColumn get kcal => integer().withDefault(const Constant(0))();
  TextColumn get data => text().withDefault(const Constant('{}'))(); // JSON, depends on the kind

  @override
  Set<Column> get primaryKey => {startedAt};
}

/// GPS points, kept apart because they are large and only one route is shown at a time.
@DataClassName('RouteRow')
class Routes extends Table {
  IntColumn get startedAt => integer()();
  TextColumn get points => text()(); // see encodeRoute

  @override
  Set<Column> get primaryKey => {startedAt};
}

/// Songs you listened to, imported from a music app or noted during a workout.
@DataClassName('Play')
class Plays extends Table {
  IntColumn get at => integer()(); // milliseconds since 1970
  TextColumn get title => text()();
  TextColumn get artist => text().withDefault(const Constant(''))();
  IntColumn get seconds => integer().withDefault(const Constant(0))(); // listened

  @override
  Set<Column> get primaryKey => {at, title};
}

class SettingsTable extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [CheckIns, SettingsTable, Sessions, Routes, Plays])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? _open());

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 5) await _toVersion5(m);
          if (from < 6) {
            await m.createTable(sessions);
            await m.createTable(routes);
          }
          if (from < 7) await m.createTable(plays);
        },
      );

  /// Up to version 4 every habit was a fixed column. Version 5 lets people choose
  /// their own, so the old answers move into `habits_done` and `extras`. The old
  /// columns stay in the file untouched; nothing is deleted.
  Future<void> _toVersion5(Migrator m) async {
    final columns = await customSelect('PRAGMA table_info(check_ins)').get();
    final existing = {for (final r in columns) r.read<String>('name')};
    for (final column in checkIns.$columns) {
      if (!existing.contains(column.name)) await m.addColumn(checkIns, column);
    }
    final settings = await allSettings();
    final plan = legacyPlan(settings).encode();
    final rows = await customSelect('SELECT * FROM check_ins').get();
    for (final r in rows) {
      final (:habits, :extras) = legacyAnswers(r.data);
      await customStatement('UPDATE check_ins SET plan = ?, habits_done = ?, extras = ? WHERE id = ?',
          [plan, jsonEncode(habits), jsonEncode(extras), r.data['id']]);
    }
    if (settings['onboarding_completed'] == 'true') await setSettings({'plan': plan});
  }

  Stream<List<DayLog>> watchDays() => (select(checkIns)
        ..where((t) => t.isBootstrapRecord.equals(false))
        ..orderBy([(t) => OrderingTerm.asc(t.date)]))
      .watch();

  Future<List<DayLog>> allDays() => (select(checkIns)
        ..where((t) => t.isBootstrapRecord.equals(false))
        ..orderBy([(t) => OrderingTerm.asc(t.date)]))
      .get();

  Future<DayLog?> day(String iso) => (select(checkIns)..where((t) => t.date.equals(iso))).getSingleOrNull();

  /// Writes every column, because databases created by old versions have
  /// different SQL defaults (8000 steps, for one).
  Future<void> saveDay(DayLog d) => into(checkIns).insert(
        d.toCompanion(false).copyWith(id: const Value.absent()),
        onConflict: DoUpdate((_) => d.toCompanion(false).copyWith(id: const Value.absent()), target: [checkIns.date]),
      );

  Future<void> deleteDay(String iso) => (delete(checkIns)..where((t) => t.date.equals(iso))).go();

  Stream<List<Session>> watchSessions() => (select(sessions)..orderBy([(t) => OrderingTerm.asc(t.startedAt)])).watch();
  Future<List<Session>> allSessions() => (select(sessions)..orderBy([(t) => OrderingTerm.asc(t.startedAt)])).get();
  Future<List<RouteRow>> allRoutes() => select(routes).get();
  Future<String?> route(int startedAt) async => (await (select(routes)..where((t) => t.startedAt.equals(startedAt))).getSingleOrNull())?.points;

  Future<void> saveSession(Session s, {String? route}) => transaction(() async {
        await into(sessions).insertOnConflictUpdate(s);
        if (route != null) await into(routes).insertOnConflictUpdate(RouteRow(startedAt: s.startedAt, points: route));
      });

  Future<void> saveRoutes(List<RouteRow> rows) => batch((b) => b.insertAllOnConflictUpdate(routes, rows));

  Future<void> deleteSession(int startedAt) => transaction(() async {
        await (delete(sessions)..where((t) => t.startedAt.equals(startedAt))).go();
        await (delete(routes)..where((t) => t.startedAt.equals(startedAt))).go();
      });

  Stream<List<Play>> watchPlays() => (select(plays)..orderBy([(t) => OrderingTerm.asc(t.at)])).watch();
  Future<List<Play>> allPlays() => (select(plays)..orderBy([(t) => OrderingTerm.asc(t.at)])).get();
  Future<void> savePlays(List<Play> rows) => batch((b) => b.insertAllOnConflictUpdate(plays, rows));
  Future<void> deletePlays() => delete(plays).go();

  Stream<Map<String, String>> watchSettings() =>
      select(settingsTable).watch().map((rows) => {for (final r in rows) r.key: r.value});

  Future<Map<String, String>> allSettings() async =>
      {for (final r in await select(settingsTable).get()) r.key: r.value};

  Future<void> setSettings(Map<String, String> values) => batch((b) {
        for (final MapEntry(:key, :value) in values.entries) {
          b.insert(settingsTable, SettingsTableCompanion.insert(key: key, value: value), mode: InsertMode.insertOrReplace);
        }
      });
}

extension DayLogX on DayLog {
  Set<String> get done => {for (final id in jsonDecode(habitsDone) as List) id as String};
  Plan get dayPlan => Plan.decode(plan);
  Map<String, dynamic> get answers => jsonDecode(extras) as Map<String, dynamic>;

  /// The amount logged for a tracker, or null when nothing was logged.
  double? number(String id) => switch (id) {
        'water' => waterLitres == 0 ? null : waterLitres,
        'steps' => stepCount == 0 ? null : stepCount.toDouble(),
        'sleep' => sleepHours == 0 ? null : sleepHours,
        'calories' => calories?.toDouble(),
        'waist' => waistCm,
        _ => switch (answers[id]) { final num n => n.toDouble(), _ => null },
      };

  String? answer(String id) => switch (answers[id]) { final String s => s, _ => null };

  DayLog withNumber(String id, double? v) => switch (id) {
        'water' => copyWith(waterLitres: v ?? 0),
        'steps' => copyWith(stepCount: v?.round() ?? 0),
        'sleep' => copyWith(sleepHours: v ?? 0),
        'calories' => copyWith(calories: Value(v?.round())),
        'waist' => copyWith(waistCm: Value(v)),
        _ => withAnswer(id, v),
      };

  /// Stores a number or text; null removes it.
  DayLog withAnswer(String id, Object? v) =>
      copyWith(extras: jsonEncode({...answers, id: v}..removeWhere((_, x) => x == null)));
}

extension SessionX on Session {
  Map<String, dynamic> get info => jsonDecode(data) as Map<String, dynamic>;
  bool get isRoute => kind == 'walk' || kind == 'run' || kind == 'ride';
  bool get isMoving => isRoute || kind == 'gym' || kind == 'sport';
  DateTime get start => DateTime.fromMillisecondsSinceEpoch(startedAt);
  bool get won => kind == 'urge' && info['won'] == true;
}

DayLog emptyDay(String iso, Plan plan) {
  final now = clock().millisecondsSinceEpoch;
  return DayLog(
    id: 0, date: iso, habitsDone: '[]', extras: '{}', plan: plan.encode(), score: 0, stepCount: 0, waterLitres: 0, sleepHours: 0,
    cravingsResistedCount: 0, restDay: false, mood: 0, isBootstrapRecord: false, createdAt: now, updatedAt: now,
  );
}

// The file keeps its original name so that existing installs keep their history.
LazyDatabase _open() => LazyDatabase(() async {
      final folder = await getApplicationDocumentsDirectory();
      return NativeDatabase.createInBackground(File(p.join(folder.path, 'project70.sqlite')));
    });
