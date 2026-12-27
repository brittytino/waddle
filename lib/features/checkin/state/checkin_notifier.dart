import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/services/notification_service.dart';
import '../../../../core/utils/calculations.dart';
import '../../../../core/utils/date_utils.dart';
import '../../settings/data/settings_repository.dart';
import '../data/checkin_repository.dart';

part 'checkin_notifier.g.dart';

class CheckinFormState {
  final String dateIso;
  final double? weightKg;

  // Gym & Workout
  final String gymAttended; // 'yes', 'no', 'emergency'
  final String workoutType; // 'Push Day', 'Pull Day', 'Leg Day', 'Full Body', 'Cardio', 'Emergency Rest'
  final bool cardioDone;
  final int stepCount;

  // Nutrition & Discipline
  final bool workoutDone;
  final bool avoidedSugar;
  final bool avoidedJunk;
  final bool avoidedBiryaniFastFood;
  final bool avoidedPorno;
  final bool noInstagram;
  final bool noReelsShorts;
  final bool noDoomScrolling;

  // Career & Learning
  final double studyHours;
  final int ddiaMins;
  final bool leetcodeCompleted;

  // Second Brain & Identity (v3)
  final int integrityScore;
  final bool inRecoveryMode;
  final String? recoveryReason;
  final int cravingsResistedCount;
  final String? dailyConversationPrompt;
  final String? dailyConversationAnswer;

  // Wellness & Notes
  final int productivity;
  final double waterLitres;
  final double sleepHours;
  final int mood;
  final String? notes;

  final bool isSaving;
  final bool isLoaded;

  const CheckinFormState({
    required this.dateIso,
    this.weightKg,
    this.gymAttended = 'yes',
    this.workoutType = 'Push Day',
    this.cardioDone = false,
    this.stepCount = 8000,
    this.workoutDone = true,
    this.avoidedSugar = true,
    this.avoidedJunk = true,
    this.avoidedBiryaniFastFood = true,
    this.avoidedPorno = true,
    this.noInstagram = true,
    this.noReelsShorts = true,
    this.noDoomScrolling = true,
    this.studyHours = 2.5,
    this.ddiaMins = 30,
    this.leetcodeCompleted = true,
    this.integrityScore = 85,
    this.inRecoveryMode = false,
    this.recoveryReason,
    this.cravingsResistedCount = 0,
    this.dailyConversationPrompt,
    this.dailyConversationAnswer,
    this.productivity = 4,
    this.waterLitres = 2.5,
    this.sleepHours = 7.5,
    this.mood = 4,
    this.notes,
    this.isSaving = false,
    this.isLoaded = false,
  });

  CheckInCalcData toCalcData() => CheckInCalcData(
        isoDate: dateIso,
        weightKg: weightKg,
        gymAttended: gymAttended,
        workoutType: workoutType,
        cardioDone: cardioDone,
        stepCount: stepCount,
        workoutDone: workoutDone,
        avoidedSugar: avoidedSugar,
        avoidedJunk: avoidedJunk,
        avoidedBiryaniFastFood: avoidedBiryaniFastFood,
        avoidedPorno: avoidedPorno,
        noInstagram: noInstagram,
        noReelsShorts: noReelsShorts,
        noDoomScrolling: noDoomScrolling,
        studyHours: studyHours,
        ddiaMins: ddiaMins,
        leetcodeCompleted: leetcodeCompleted,
        integrityScore: integrityScore,
        inRecoveryMode: inRecoveryMode,
        cravingsResistedCount: cravingsResistedCount,
        dailyConversationAnswer: dailyConversationAnswer,
        productivity: productivity,
        waterLitres: waterLitres,
        sleepHours: sleepHours,
        mood: mood,
      );

  CheckinFormState copyWith({
    String? dateIso,
    double? Function()? weightKg,
    String? gymAttended,
    String? workoutType,
    bool? cardioDone,
    int? stepCount,
    bool? workoutDone,
    bool? avoidedSugar,
    bool? avoidedJunk,
    bool? avoidedBiryaniFastFood,
    bool? avoidedPorno,
    bool? noInstagram,
    bool? noReelsShorts,
    bool? noDoomScrolling,
    double? studyHours,
    int? ddiaMins,
    bool? leetcodeCompleted,
    int? integrityScore,
    bool? inRecoveryMode,
    String? recoveryReason,
    int? cravingsResistedCount,
    String? dailyConversationPrompt,
    String? dailyConversationAnswer,
    int? productivity,
    double? waterLitres,
    double? sleepHours,
    int? mood,
    String? notes,
    bool? isSaving,
    bool? isLoaded,
  }) {
    return CheckinFormState(
      dateIso: dateIso ?? this.dateIso,
      weightKg: weightKg != null ? weightKg() : this.weightKg,
      gymAttended: gymAttended ?? this.gymAttended,
      workoutType: workoutType ?? this.workoutType,
      cardioDone: cardioDone ?? this.cardioDone,
      stepCount: stepCount ?? this.stepCount,
      workoutDone: workoutDone ?? this.workoutDone,
      avoidedSugar: avoidedSugar ?? this.avoidedSugar,
      avoidedJunk: avoidedJunk ?? this.avoidedJunk,
      avoidedBiryaniFastFood: avoidedBiryaniFastFood ?? this.avoidedBiryaniFastFood,
      avoidedPorno: avoidedPorno ?? this.avoidedPorno,
      noInstagram: noInstagram ?? this.noInstagram,
      noReelsShorts: noReelsShorts ?? this.noReelsShorts,
      noDoomScrolling: noDoomScrolling ?? this.noDoomScrolling,
      studyHours: studyHours ?? this.studyHours,
      ddiaMins: ddiaMins ?? this.ddiaMins,
      leetcodeCompleted: leetcodeCompleted ?? this.leetcodeCompleted,
      integrityScore: integrityScore ?? this.integrityScore,
      inRecoveryMode: inRecoveryMode ?? this.inRecoveryMode,
      recoveryReason: recoveryReason ?? this.recoveryReason,
      cravingsResistedCount: cravingsResistedCount ?? this.cravingsResistedCount,
      dailyConversationPrompt: dailyConversationPrompt ?? this.dailyConversationPrompt,
      dailyConversationAnswer: dailyConversationAnswer ?? this.dailyConversationAnswer,
      productivity: productivity ?? this.productivity,
      waterLitres: waterLitres ?? this.waterLitres,
      sleepHours: sleepHours ?? this.sleepHours,
      mood: mood ?? this.mood,
      notes: notes ?? this.notes,
      isSaving: isSaving ?? this.isSaving,
      isLoaded: isLoaded ?? this.isLoaded,
    );
  }
}

@riverpod
class CheckinNotifier extends _$CheckinNotifier {
  @override
  CheckinFormState build(String dateIso) {
    final effectiveDate = dateIso.isEmpty ? AppDateUtils.todayIso : dateIso;
    _loadCheckIn(effectiveDate);
    return CheckinFormState(dateIso: effectiveDate);
  }

  Future<void> _loadCheckIn(String iso) async {
    final repo = ref.read(checkinRepositoryProvider);
    final existing = await repo.getCheckInByDate(iso);

    final all = await repo.getAllCheckIns();
    double? defaultWeight;
    for (final c in all) {
      if (c.weightKg != null && c.weightKg! > 0) {
        defaultWeight = c.weightKg;
        break;
      }
    }
    defaultWeight ??= 80.0;

    if (existing != null) {
      state = state.copyWith(
        weightKg: () => existing.weightKg ?? defaultWeight,
        gymAttended: existing.gymAttended,
        workoutType: existing.workoutType,
        cardioDone: existing.cardioDone,
        stepCount: existing.stepCount,
        workoutDone: existing.workoutDone,
        avoidedSugar: existing.avoidedSugar,
        avoidedJunk: existing.avoidedJunk,
        avoidedBiryaniFastFood: existing.avoidedBiryaniFastFood,
        avoidedPorno: existing.avoidedPorno,
        noInstagram: existing.noInstagram,
        noReelsShorts: existing.noReelsShorts,
        noDoomScrolling: existing.noDoomScrolling,
        studyHours: existing.studyHours,
        ddiaMins: existing.ddiaMins,
        leetcodeCompleted: existing.leetcodeCompleted,
        integrityScore: existing.integrityScore,
        inRecoveryMode: existing.inRecoveryMode,
        recoveryReason: existing.recoveryReason,
        cravingsResistedCount: existing.cravingsResistedCount,
        dailyConversationPrompt: existing.dailyConversationPrompt,
        dailyConversationAnswer: existing.dailyConversationAnswer,
        productivity: existing.productivity,
        waterLitres: existing.waterLitres,
        sleepHours: existing.sleepHours,
        mood: existing.mood,
        notes: existing.notes,
        isLoaded: true,
      );
    } else {
      final prompt = 'What helped you stay disciplined today?';

      state = state.copyWith(
        weightKg: () => defaultWeight,
        dailyConversationPrompt: prompt,
        isLoaded: true,
      );
    }
  }

  void _recomputeScore() {
    final score = AppCalculations.calculateIntegrityScore(
      gymAttended: state.gymAttended == 'yes' || state.gymAttended == 'emergency',
      avoidedSugar: state.avoidedSugar,
      avoidedJunk: state.avoidedJunk,
      avoidedBiryaniFastFood: state.avoidedBiryaniFastFood,
      avoidedPorno: state.avoidedPorno,
      sleepHours: state.sleepHours,
      studyHours: state.studyHours,
      leetcodeCompleted: state.leetcodeCompleted,
      inRecoveryMode: state.inRecoveryMode,
    );
    state = state.copyWith(integrityScore: score);
  }

  void updateWeight(double? weight) => state = state.copyWith(weightKg: () => weight);
  void setGymAttended(String val) {
    state = state.copyWith(gymAttended: val, workoutDone: val == 'yes' || val == 'emergency');
    _recomputeScore();
  }
  void setWorkoutType(String val) => state = state.copyWith(workoutType: val);
  void setCardioDone(bool val) => state = state.copyWith(cardioDone: val);
  void setStepCount(int val) => state = state.copyWith(stepCount: val);

  void setWorkoutDone(bool val) {
    state = state.copyWith(workoutDone: val, gymAttended: val ? 'yes' : 'no');
    _recomputeScore();
  }
  void setAvoidedSugar(bool val) {
    state = state.copyWith(avoidedSugar: val);
    _recomputeScore();
  }
  void setAvoidedJunk(bool val) {
    state = state.copyWith(avoidedJunk: val);
    _recomputeScore();
  }
  void setAvoidedBiryaniFastFood(bool val) {
    state = state.copyWith(avoidedBiryaniFastFood: val);
    _recomputeScore();
  }
  void setAvoidedPorno(bool val) {
    state = state.copyWith(avoidedPorno: val);
    _recomputeScore();
  }
  void setNoInstagram(bool val) => state = state.copyWith(noInstagram: val);
  void setNoReelsShorts(bool val) => state = state.copyWith(noReelsShorts: val);
  void setNoDoomScrolling(bool val) => state = state.copyWith(noDoomScrolling: val);

  void setStudyHours(double val) {
    state = state.copyWith(studyHours: val);
    _recomputeScore();
  }
  void setDdiaMins(int val) => state = state.copyWith(ddiaMins: val);
  void setLeetcodeCompleted(bool val) {
    state = state.copyWith(leetcodeCompleted: val);
    _recomputeScore();
  }

  void setRecoveryMode(bool val, {String? reason}) {
    state = state.copyWith(inRecoveryMode: val, recoveryReason: reason);
    _recomputeScore();
  }

  void incrementCravingResisted() {
    state = state.copyWith(cravingsResistedCount: state.cravingsResistedCount + 1);
  }

  void setDailyConversationAnswer(String ans) {
    state = state.copyWith(dailyConversationAnswer: ans);
  }

  void setProductivity(int val) => state = state.copyWith(productivity: val);
  void setWaterLitres(double val) => state = state.copyWith(waterLitres: val);
  void setSleepHours(double val) {
    state = state.copyWith(sleepHours: val);
    _recomputeScore();
  }
  void setMood(int val) => state = state.copyWith(mood: val);
  void setNotes(String val) => state = state.copyWith(notes: val);

  // Quick 2-second dashboard action toggles
  Future<void> quickToggleGym() async {
    setGymAttended(state.gymAttended == 'yes' ? 'no' : 'yes');
    await save();
  }

  Future<void> quickToggleSugar() async {
    setAvoidedSugar(!state.avoidedSugar);
    await save();
  }

  Future<void> quickToggleJunk() async {
    setAvoidedJunk(!state.avoidedJunk);
    setAvoidedBiryaniFastFood(!state.avoidedBiryaniFastFood);
    await save();
  }

  Future<void> quickToggleLeetcode() async {
    setLeetcodeCompleted(!state.leetcodeCompleted);
    await save();
  }

  Future<void> quickAddDdia15() async {
    setDdiaMins((state.ddiaMins + 15).clamp(0, 180));
    await save();
  }

  Future<bool> save() async {
    if (state.isSaving) return false;
    state = state.copyWith(isSaving: true);
    try {
      final repo = ref.read(checkinRepositoryProvider);
      await repo.saveCheckIn(
        dateIso: state.dateIso,
        weightKg: state.weightKg,
        gymAttended: state.gymAttended,
        workoutType: state.workoutType,
        cardioDone: state.cardioDone,
        stepCount: state.stepCount,
        workoutDone: state.workoutDone,
        avoidedSugar: state.avoidedSugar,
        avoidedJunk: state.avoidedJunk,
        avoidedBiryaniFastFood: state.avoidedBiryaniFastFood,
        avoidedPorno: state.avoidedPorno,
        noInstagram: state.noInstagram,
        noReelsShorts: state.noReelsShorts,
        noDoomScrolling: state.noDoomScrolling,
        studyHours: state.studyHours,
        ddiaMins: state.ddiaMins,
        leetcodeCompleted: state.leetcodeCompleted,
        integrityScore: state.integrityScore,
        inRecoveryMode: state.inRecoveryMode,
        recoveryReason: state.recoveryReason,
        cravingsResistedCount: state.cravingsResistedCount,
        dailyConversationPrompt: state.dailyConversationPrompt,
        dailyConversationAnswer: state.dailyConversationAnswer,
        productivity: state.productivity,
        waterLitres: state.waterLitres,
        sleepHours: state.sleepHours,
        mood: state.mood,
        notes: state.notes,
      );

      final settingsRepo = ref.read(settingsRepositoryProvider);
      ref.read(notificationServiceProvider).syncWithSettings(
            settingsRepo,
            isWorkoutCompleted: state.workoutDone || state.gymAttended == 'yes',
            isHydrationCompleted: state.waterLitres >= 2.5,
            isEveningCompleted: true,
          );

      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false);
      return false;
    }
  }
}
