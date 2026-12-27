import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../core/utils/date_utils.dart';

part 'checkin_repository.g.dart';

class CheckinRepository {
  final AppDatabase _db;

  CheckinRepository(this._db);

  Future<List<CheckIn>> getAllCheckIns() => _db.getAllCheckIns();

  Stream<List<CheckIn>> watchAllCheckIns() => _db.watchAllCheckIns();

  Future<CheckIn?> getCheckInByDate(String isoDate) => _db.getCheckInByDate(isoDate);

  Stream<CheckIn?> watchCheckInByDate(String isoDate) => _db.watchCheckInByDate(isoDate);

  Future<int> saveCheckIn({
    required String dateIso,
    double? weightKg,
    String gymAttended = 'yes',
    String workoutType = 'Push Day',
    bool cardioDone = false,
    int stepCount = 8000,
    required bool workoutDone,
    required bool avoidedSugar,
    required bool avoidedJunk,
    bool avoidedBiryaniFastFood = false,
    required bool avoidedPorno,
    bool noInstagram = false,
    bool noReelsShorts = false,
    bool noDoomScrolling = false,
    double studyHours = 0.0,
    int ddiaMins = 0,
    bool leetcodeCompleted = false,
    int integrityScore = 85,
    bool inRecoveryMode = false,
    String? recoveryReason,
    int cravingsResistedCount = 0,
    String? dailyConversationPrompt,
    String? dailyConversationAnswer,
    required int productivity,
    required double waterLitres,
    required double sleepHours,
    required int mood,
    String? notes,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final companion = CheckInsCompanion(
      date: Value(dateIso),
      weightKg: Value(weightKg),
      gymAttended: Value(gymAttended),
      workoutType: Value(workoutType),
      cardioDone: Value(cardioDone),
      stepCount: Value(stepCount),
      workoutDone: Value(workoutDone),
      avoidedSugar: Value(avoidedSugar),
      avoidedJunk: Value(avoidedJunk),
      avoidedBiryaniFastFood: Value(avoidedBiryaniFastFood),
      avoidedPorno: Value(avoidedPorno),
      noInstagram: Value(noInstagram),
      noReelsShorts: Value(noReelsShorts),
      noDoomScrolling: Value(noDoomScrolling),
      studyHours: Value(studyHours),
      ddiaMins: Value(ddiaMins),
      leetcodeCompleted: Value(leetcodeCompleted),
      integrityScore: Value(integrityScore),
      inRecoveryMode: Value(inRecoveryMode),
      recoveryReason: Value(recoveryReason),
      cravingsResistedCount: Value(cravingsResistedCount),
      dailyConversationPrompt: Value(dailyConversationPrompt),
      dailyConversationAnswer: Value(dailyConversationAnswer),
      productivity: Value(productivity),
      waterLitres: Value(waterLitres),
      sleepHours: Value(sleepHours),
      mood: Value(mood),
      notes: Value(notes),
      createdAt: Value(now),
      updatedAt: Value(now),
    );

    final id = await _db.upsertCheckIn(companion);
    await AppHaptics.successPattern();
    return id;
  }

  Future<CheckIn?> getTodayCheckIn() {
    return getCheckInByDate(AppDateUtils.todayIso);
  }

  Future<int> saveCheckInRecord(CheckIn checkin) async {
    var companion = checkin.id == 0 ? checkin.toCompanion(false) : checkin.toCompanion(true);
    if (checkin.id == 0) {
      companion = companion.copyWith(id: const Value.absent());
    }
    final id = await _db.upsertCheckIn(companion);
    await AppHaptics.successPattern();
    return id;
  }

  Future<int> deleteCheckInByDate(String isoDate) async {
    final res = await _db.deleteCheckInByDate(isoDate);
    await AppHaptics.mediumImpact();
    return res;
  }
}

@Riverpod(keepAlive: true)
CheckinRepository checkinRepository(Ref ref) {
  final db = ref.watch(appDatabaseProvider);
  return CheckinRepository(db);
}
