import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/services/insights_engine.dart';
import '../../../../core/utils/calculations.dart';
import '../../../../core/utils/date_utils.dart';
import '../../checkin/data/checkin_repository.dart';
import '../../../../core/database/database_providers.dart';

part 'dashboard_notifier.g.dart';

class DashboardState {
  final CheckIn? todayCheckIn;
  final double currentWeightKg;
  final double startWeightKg;
  final double targetWeightKg;
  final double heightCm;
  final String targetDateIso;
  final double bmi;
  final String healthyRangeFormatted;
  final double progressPercentage;
  final double remainingKg;
  final int currentStreak;
  final double habitConsistency;
  final double? weeklyAvgLossKg;
  final DateTime? projectedCompletionDate;
  final DeterministicInsight deterministicInsight;
  final bool isCheckedInToday;
  final double? trend7DaysKg;
  final List<double> recent7Weights;

  const DashboardState({
    required this.todayCheckIn,
    required this.currentWeightKg,
    required this.startWeightKg,
    required this.targetWeightKg,
    required this.heightCm,
    required this.targetDateIso,
    required this.bmi,
    required this.healthyRangeFormatted,
    required this.progressPercentage,
    required this.remainingKg,
    required this.currentStreak,
    required this.habitConsistency,
    this.weeklyAvgLossKg,
    this.projectedCompletionDate,
    required this.deterministicInsight,
    required this.isCheckedInToday,
    this.trend7DaysKg,
    required this.recent7Weights,
  });
}

@riverpod
class DashboardNotifier extends _$DashboardNotifier {
  @override
  Future<DashboardState> build() async {
    final allCheckIns = await ref.watch(watchAllCheckInsProvider.future);
    final settings = await ref.watch(watchAllSettingsProvider.future);
    final todayIso = AppDateUtils.todayIso;
    final todayCheckIn = allCheckIns.where((c) => c.date == todayIso).firstOrNull;

    return _loadDashboard(allCheckIns, todayCheckIn, settings);
  }

  DashboardState _loadDashboard(
    List<CheckIn> allCheckIns,
    CheckIn? todayCheckIn,
    Map<String, String> settings,
  ) {
    final startWeight = double.tryParse(settings['start_weight_kg'] ?? '80.0') ?? 80.0;
    final targetWeight = double.tryParse(settings['target_weight_kg'] ?? '70.0') ?? 70.0;
    final heightCm = double.tryParse(settings['height_cm'] ?? '175.0') ?? 175.0;
    final targetDateIso = settings['target_date_iso'] ?? '2026-12-31';

    double currentWeight = startWeight;
    final sortedWithWeight = allCheckIns
        .where((c) => c.weightKg != null && !c.isBootstrapRecord)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    if (sortedWithWeight.isNotEmpty) {
      currentWeight = sortedWithWeight.first.weightKg!;
    }

    double? trend7DaysKg;
    List<double> recent7Weights = [];
    if (sortedWithWeight.isNotEmpty) {
      final recent7 = sortedWithWeight.take(7).map((c) => c.weightKg!).toList();
      trend7DaysKg = recent7.reduce((a, b) => a + b) / recent7.length;
      recent7Weights = recent7.reversed.toList();
    }

    final bmi = AppCalculations.calculateBmi(currentWeight, heightCm);
    final range = AppCalculations.calculateHealthyWeightRange(heightCm);
    final progress = AppCalculations.calculateProgressPercentage(
      startWeightKg: startWeight,
      currentWeightKg: currentWeight,
      targetWeightKg: targetWeight,
    );
    final remaining = AppCalculations.calculateRemainingKg(
      currentWeightKg: currentWeight,
      targetWeightKg: targetWeight,
    );

    final calcData = allCheckIns
        .map((c) => CheckInCalcData(
              isoDate: c.date,
              weightKg: c.weightKg,
              workoutDone: c.workoutDone,
              avoidedSugar: c.avoidedSugar,
              avoidedJunk: c.avoidedJunk,
              avoidedPorno: c.avoidedPorno,
              productivity: c.productivity,
              waterLitres: c.waterLitres,
              sleepHours: c.sleepHours,
              mood: c.mood,
              isBootstrapRecord: c.isBootstrapRecord,
            ))
        .toList();

    final streak = AppCalculations.calculateStreak(calcData);
    final consistency = AppCalculations.calculateHabitConsistency(calcData);
    final trend = AppCalculations.analyzeWeightTrend(calcData, targetWeight);

    final insight = InsightsEngine.generateTodayInsight(allCheckIns, todayCheckIn);

    return DashboardState(
      todayCheckIn: todayCheckIn,
      currentWeightKg: currentWeight,
      startWeightKg: startWeight,
      targetWeightKg: targetWeight,
      heightCm: heightCm,
      targetDateIso: targetDateIso,
      bmi: bmi,
      healthyRangeFormatted: range.formatted,
      progressPercentage: progress,
      remainingKg: remaining,
      currentStreak: streak,
      habitConsistency: consistency,
      weeklyAvgLossKg: trend.weeklyAvgLossKg,
      projectedCompletionDate: trend.projectedCompletionDate,
      deterministicInsight: insight,
      isCheckedInToday: todayCheckIn != null,
      trend7DaysKg: trend7DaysKg,
      recent7Weights: recent7Weights,
    );
  }

  Future<void> toggleMissionHabit(String habitKey) async {
    final checkinRepo = ref.read(checkinRepositoryProvider);
    final todayIso = AppDateUtils.todayIso;
    final current = await checkinRepo.getTodayCheckIn() ??
        CheckIn(
          id: 0,
          date: todayIso,
          gymAttended: 'no',
          workoutType: 'Push Day',
          cardioDone: false,
          stepCount: 8000,
          workoutDone: false,
          avoidedSugar: false,
          avoidedJunk: false,
          avoidedBiryaniFastFood: false,
          avoidedPorno: false,
          noInstagram: false,
          noReelsShorts: false,
          noDoomScrolling: false,
          studyHours: 0.0,
          ddiaMins: 0,
          leetcodeCompleted: false,
          integrityScore: 85,
          inRecoveryMode: false,
          cravingsResistedCount: 0,
          productivity: 3,
          waterLitres: 2.0,
          sleepHours: 7.0,
          mood: 3,
          isBootstrapRecord: false,
          createdAt: DateTime.now().millisecondsSinceEpoch,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        );

    CheckIn updated = current;
    switch (habitKey) {
      case 'gym':
        final newGym = current.gymAttended == 'yes' ? 'no' : 'yes';
        updated = current.copyWith(gymAttended: newGym, workoutDone: newGym == 'yes');
        break;
      case 'sugar':
        updated = current.copyWith(avoidedSugar: !current.avoidedSugar);
        break;
      case 'study':
        final newHours = current.studyHours >= 2.0 ? 0.0 : 2.5;
        updated = current.copyWith(studyHours: newHours);
        break;
      case 'water':
        final newWater = current.waterLitres >= 2.5 ? 1.5 : 3.0;
        updated = current.copyWith(waterLitres: newWater);
        break;
      case 'leetcode':
        updated = current.copyWith(leetcodeCompleted: !current.leetcodeCompleted);
        break;
      case 'ddia':
        final newDdia = current.ddiaMins > 0 ? 0 : 30;
        updated = current.copyWith(ddiaMins: newDdia);
        break;
      case 'junk':
        updated = current.copyWith(avoidedJunk: !current.avoidedJunk);
        break;
      case 'instagram':
        updated = current.copyWith(noInstagram: !current.noInstagram);
        break;
    }

    try {
      await checkinRepo.saveCheckInRecord(updated);
    } catch (e) {
      // Re-throw so UI can catch and show an error SnackBar
      throw Exception('Failed to save habit: $e');
    }
  }

  Future<void> updateTodayWeight(double weightKg) async {
    final checkinRepo = ref.read(checkinRepositoryProvider);
    final todayIso = AppDateUtils.todayIso;
    final current = await checkinRepo.getTodayCheckIn() ??
        CheckIn(
          id: 0,
          date: todayIso,
          weightKg: weightKg,
          gymAttended: 'no',
          workoutType: 'Push Day',
          cardioDone: false,
          stepCount: 8000,
          workoutDone: false,
          avoidedSugar: false,
          avoidedJunk: false,
          avoidedBiryaniFastFood: false,
          avoidedPorno: false,
          noInstagram: false,
          noReelsShorts: false,
          noDoomScrolling: false,
          studyHours: 0.0,
          ddiaMins: 0,
          leetcodeCompleted: false,
          integrityScore: 85,
          inRecoveryMode: false,
          cravingsResistedCount: 0,
          productivity: 3,
          waterLitres: 2.0,
          sleepHours: 7.0,
          mood: 3,
          isBootstrapRecord: false,
          createdAt: DateTime.now().millisecondsSinceEpoch,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        );

    try {
      final updated = current.copyWith(weightKg: Value(weightKg));
      await checkinRepo.saveCheckInRecord(updated);
    } catch (e) {
      throw Exception('Failed to update weight: $e');
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}
