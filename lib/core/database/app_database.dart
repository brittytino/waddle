import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_database.g.dart';

/// Check-ins table: records daily weight, gym, habits, discipline, career metrics, second brain reflections, and sleep.
class CheckIns extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get date => text().unique()(); // YYYY-MM-DD
  RealColumn get weightKg => real().nullable()();
  
  // Gym & Workouts
  TextColumn get gymAttended => text().withDefault(const Constant('yes'))(); // 'yes', 'no', 'emergency'
  TextColumn get workoutType => text().withDefault(const Constant('Push Day'))(); // 'Push Day', 'Pull Day', 'Leg Day', 'Full Body', 'Cardio', 'Emergency Rest'
  BoolColumn get cardioDone => boolean().withDefault(const Constant(false))();
  IntColumn get stepCount => integer().withDefault(const Constant(8000))();

  // Diet & Discipline
  BoolColumn get workoutDone => boolean().withDefault(const Constant(false))();
  BoolColumn get avoidedSugar => boolean().withDefault(const Constant(false))();
  BoolColumn get avoidedJunk => boolean().withDefault(const Constant(false))();
  BoolColumn get avoidedBiryaniFastFood => boolean().withDefault(const Constant(false))();
  BoolColumn get avoidedPorno => boolean().withDefault(const Constant(false))();
  BoolColumn get noInstagram => boolean().withDefault(const Constant(false))();
  BoolColumn get noReelsShorts => boolean().withDefault(const Constant(false))();
  BoolColumn get noDoomScrolling => boolean().withDefault(const Constant(false))();

  // Career & Study Metrics
  RealColumn get studyHours => real().withDefault(const Constant(0.0))();
  IntColumn get ddiaMins => integer().withDefault(const Constant(0))();
  BoolColumn get leetcodeCompleted => boolean().withDefault(const Constant(false))();

  // Second Brain & Identity (Version 3)
  IntColumn get integrityScore => integer().withDefault(const Constant(85))(); // 0 - 100
  BoolColumn get inRecoveryMode => boolean().withDefault(const Constant(false))();
  TextColumn get recoveryReason => text().nullable()(); // 'sick', 'exams', 'travel', 'exhaustion'
  IntColumn get cravingsResistedCount => integer().withDefault(const Constant(0))();
  TextColumn get dailyConversationPrompt => text().nullable()();
  TextColumn get dailyConversationAnswer => text().nullable()();
  BoolColumn get isBootstrapRecord => boolean().withDefault(const Constant(false))();

  // General Wellness
  IntColumn get productivity => integer().withDefault(const Constant(3))(); // 1 - 5
  RealColumn get waterLitres => real().withDefault(const Constant(2.0))();
  RealColumn get sleepHours => real().withDefault(const Constant(7.0))();
  IntColumn get mood => integer().withDefault(const Constant(3))(); // 1 - 5
  TextColumn get notes => text().nullable()();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}

/// AI cache table: stores generated summaries so offline use remains responsive.
class AiCache extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get reportType => text()(); // 'daily', 'weekly', 'monthly', 'insight'
  TextColumn get reportDate => text()(); // YYYY-MM-DD or week label
  TextColumn get content => text()(); // JSON string or text content
  IntColumn get generatedAt => integer()(); // Unix timestamp
}

/// Settings table: stores user targets, height, and UI preferences.
class SettingsTable extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [CheckIns, AiCache, SettingsTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? _openConnection());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _insertDefaultSettings();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.addColumn(checkIns, checkIns.gymAttended);
            await m.addColumn(checkIns, checkIns.workoutType);
            await m.addColumn(checkIns, checkIns.cardioDone);
            await m.addColumn(checkIns, checkIns.stepCount);
            await m.addColumn(checkIns, checkIns.avoidedBiryaniFastFood);
            await m.addColumn(checkIns, checkIns.noInstagram);
            await m.addColumn(checkIns, checkIns.noReelsShorts);
            await m.addColumn(checkIns, checkIns.noDoomScrolling);
            await m.addColumn(checkIns, checkIns.studyHours);
            await m.addColumn(checkIns, checkIns.ddiaMins);
            await m.addColumn(checkIns, checkIns.leetcodeCompleted);
          }
          if (from < 3) {
            await m.addColumn(checkIns, checkIns.integrityScore);
            await m.addColumn(checkIns, checkIns.inRecoveryMode);
            await m.addColumn(checkIns, checkIns.recoveryReason);
            await m.addColumn(checkIns, checkIns.cravingsResistedCount);
            await m.addColumn(checkIns, checkIns.dailyConversationPrompt);
            await m.addColumn(checkIns, checkIns.dailyConversationAnswer);
          }
          if (from < 4) {
            await m.addColumn(checkIns, checkIns.isBootstrapRecord);
          }
        },
      );

  Future<void> _insertDefaultSettings() async {
    await batch((b) {
      b.insertAll(
        settingsTable,
        [
          const SettingsTableCompanion(key: Value('user_name'), value: Value('User')),
          const SettingsTableCompanion(key: Value('start_weight_kg'), value: Value('80.0')),
          const SettingsTableCompanion(key: Value('target_weight_kg'), value: Value('70.0')),
          const SettingsTableCompanion(key: Value('height_cm'), value: Value('175.0')),
          const SettingsTableCompanion(key: Value('target_date_iso'), value: Value('2026-12-31')),
          const SettingsTableCompanion(key: Value('ai_provider'), value: Value('openrouter')),
          const SettingsTableCompanion(key: Value('ai_coach_name'), value: Value('Atlas')),
          const SettingsTableCompanion(
            key: Value('manifesto_text'),
            value: Value(
              'I am doing this to become healthier, build unbreakable confidence, and become the person who never quits.',
            ),
          ),
          const SettingsTableCompanion(key: Value('haptics_enabled'), value: Value('true')),
          const SettingsTableCompanion(key: Value('theme_mode'), value: Value('dark')),
          const SettingsTableCompanion(key: Value('onboarding_completed'), value: Value('false')),
        ],
        mode: InsertMode.insertOrIgnore,
      );
    });
  }

  // --- CRUD OPERATIONS ---

  Future<List<CheckIn>> getAllCheckIns() {
    return (select(checkIns)..orderBy([(t) => OrderingTerm.desc(t.date)])).get();
  }

  Stream<List<CheckIn>> watchAllCheckIns() {
    return (select(checkIns)..orderBy([(t) => OrderingTerm.desc(t.date)])).watch();
  }

  Future<CheckIn?> getCheckInByDate(String dateIso) {
    return (select(checkIns)..where((t) => t.date.equals(dateIso))).getSingleOrNull();
  }

  Stream<CheckIn?> watchCheckInByDate(String dateIso) {
    return (select(checkIns)..where((t) => t.date.equals(dateIso))).watchSingleOrNull();
  }

  Future<int> upsertCheckIn(CheckInsCompanion entry) async {
    final dateVal = entry.date.value;
    final existing = await getCheckInByDate(dateVal);
    if (existing != null) {
      final updated = entry.copyWith(
        id: Value(existing.id),
        createdAt: Value(existing.createdAt),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      );
      await (update(checkIns)..where((t) => t.id.equals(existing.id))).write(updated);
      return existing.id;
    } else {
      return into(checkIns).insert(entry);
    }
  }

  Future<int> deleteCheckIn(int id) {
    return (delete(checkIns)..where((t) => t.id.equals(id))).go();
  }

  Future<int> deleteCheckInByDate(String dateIso) {
    return (delete(checkIns)..where((t) => t.date.equals(dateIso))).go();
  }

  Future<Map<String, String>> getAllSettings() async {
    final rows = await select(settingsTable).get();
    return {for (var r in rows) r.key: r.value};
  }

  Stream<Map<String, String>> watchAllSettings() {
    return select(settingsTable).watch().map((rows) {
      return {for (var r in rows) r.key: r.value};
    });
  }

  Future<void> setSetting(String key, String value) async {
    await into(settingsTable).insertOnConflictUpdate(
      SettingsTableCompanion(key: Value(key), value: Value(value)),
    );
  }

  Future<AiCacheData?> getAiCache(String reportType, String reportDate) {
    return (select(aiCache)
          ..where((t) => t.reportType.equals(reportType) & t.reportDate.equals(reportDate)))
        .getSingleOrNull();
  }

  Future<int> saveAiCache(AiCacheCompanion entry) async {
    final existing = await getAiCache(entry.reportType.value, entry.reportDate.value);
    if (existing != null) {
      final updated = entry.copyWith(id: Value(existing.id));
      await (update(aiCache)..where((t) => t.id.equals(existing.id))).write(updated);
      return existing.id;
    } else {
      return into(aiCache).insert(entry);
    }
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'project70.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
}
