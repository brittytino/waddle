import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/utils/calculations.dart';
import '../../../../core/database/database_providers.dart';

part 'progress_notifier.g.dart';

enum TimelineFilter { week, month, all }

class ChartPointData {
  final String dateIso;
  final DateTime date;
  final double weightKg;

  const ChartPointData({
    required this.dateIso,
    required this.date,
    required this.weightKg,
  });
}

class ProgressScreenState {
  final List<ChartPointData> chartPoints;
  final TimelineFilter filter;
  final double startWeightKg;
  final double targetWeightKg;
  final double currentWeightKg;
  final double totalLostKg;
  final double? weeklyAvgLossKg;
  final int streak;
  final double habitConsistency;
  final WeightTrendAnalysis trend;
  final int totalCravingsResisted;
  final int averageIntegrityScore;
  final String futureSelfDate;
  final String weightChangeReason;

  const ProgressScreenState({
    required this.chartPoints,
    required this.filter,
    required this.startWeightKg,
    required this.targetWeightKg,
    required this.currentWeightKg,
    required this.totalLostKg,
    this.weeklyAvgLossKg,
    required this.streak,
    required this.habitConsistency,
    required this.trend,
    required this.totalCravingsResisted,
    required this.averageIntegrityScore,
    required this.futureSelfDate,
    required this.weightChangeReason,
  });

  ProgressScreenState copyWith({
    List<ChartPointData>? chartPoints,
    TimelineFilter? filter,
    double? startWeightKg,
    double? targetWeightKg,
    double? currentWeightKg,
    double? totalLostKg,
    double? weeklyAvgLossKg,
    int? streak,
    double? habitConsistency,
    WeightTrendAnalysis? trend,
    int? totalCravingsResisted,
    int? averageIntegrityScore,
    String? futureSelfDate,
    String? weightChangeReason,
  }) {
    return ProgressScreenState(
      chartPoints: chartPoints ?? this.chartPoints,
      filter: filter ?? this.filter,
      startWeightKg: startWeightKg ?? this.startWeightKg,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      currentWeightKg: currentWeightKg ?? this.currentWeightKg,
      totalLostKg: totalLostKg ?? this.totalLostKg,
      weeklyAvgLossKg: weeklyAvgLossKg ?? this.weeklyAvgLossKg,
      streak: streak ?? this.streak,
      habitConsistency: habitConsistency ?? this.habitConsistency,
      trend: trend ?? this.trend,
      totalCravingsResisted: totalCravingsResisted ?? this.totalCravingsResisted,
      averageIntegrityScore: averageIntegrityScore ?? this.averageIntegrityScore,
      futureSelfDate: futureSelfDate ?? this.futureSelfDate,
      weightChangeReason: weightChangeReason ?? this.weightChangeReason,
    );
  }
}

@riverpod
class ProgressNotifier extends _$ProgressNotifier {
  @override
  Future<ProgressScreenState> build() async {
    return _buildState(TimelineFilter.all);
  }

  Future<ProgressScreenState> _buildState(TimelineFilter filter) async {
    final allCheckIns = await ref.watch(watchAllCheckInsProvider.future);
    final settings = await ref.watch(watchAllSettingsProvider.future);

    final startWeight = double.tryParse(settings['start_weight_kg'] ?? '80.0') ?? 80.0;
    final targetWeight = double.tryParse(settings['target_weight_kg'] ?? '70.0') ?? 70.0;
    final startDateIso = settings['start_date_iso'] ?? '2026-07-26';

    // Filter check-ins with valid weight
    final validEntries = allCheckIns
        .where((c) => c.weightKg != null && c.weightKg! > 0)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    double currentWeight = startWeight;
    if (validEntries.isNotEmpty) {
      currentWeight = validEntries.last.weightKg!;
    }

    // Determine cutoff date for timeline filter
    final now = DateTime.now();
    DateTime? cutoff;
    if (filter == TimelineFilter.week) {
      cutoff = now.subtract(const Duration(days: 7));
    } else if (filter == TimelineFilter.month) {
      cutoff = now.subtract(const Duration(days: 30));
    }

    final filtered = validEntries.where((c) {
      if (cutoff == null) return true;
      final dt = DateTime.tryParse(c.date) ?? now;
      return dt.isAfter(cutoff) || dt.isAtSameMomentAs(cutoff);
    }).toList();

    final points = filtered
        .map((c) => ChartPointData(
              dateIso: c.date,
              date: DateTime.tryParse(c.date) ?? DateTime.now(),
              weightKg: c.weightKg!,
            ))
        .toList();

    // If no points in range, add start weight as baseline
    if (points.isEmpty) {
      points.add(ChartPointData(
        dateIso: startDateIso,
        date: DateTime.tryParse(startDateIso) ?? DateTime.now(),
        weightKg: startWeight,
      ));
    }

    final calcData = allCheckIns
        .map((c) => CheckInCalcData(
              isoDate: c.date,
              weightKg: c.weightKg,
              gymAttended: c.gymAttended,
              workoutType: c.workoutType,
              cardioDone: c.cardioDone,
              stepCount: c.stepCount,
              workoutDone: c.workoutDone,
              avoidedSugar: c.avoidedSugar,
              avoidedJunk: c.avoidedJunk,
              avoidedBiryaniFastFood: c.avoidedBiryaniFastFood,
              avoidedPorno: c.avoidedPorno,
              noInstagram: c.noInstagram,
              noReelsShorts: c.noReelsShorts,
              noDoomScrolling: c.noDoomScrolling,
              studyHours: c.studyHours,
              ddiaMins: c.ddiaMins,
              leetcodeCompleted: c.leetcodeCompleted,
              integrityScore: c.integrityScore,
              inRecoveryMode: c.inRecoveryMode,
              cravingsResistedCount: c.cravingsResistedCount,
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
    final weeklyAvg = trend.weeklyAvgLossKg;

    int totalCravings = 0;
    int totalIntegrity = 0;
    for (final c in allCheckIns) {
      totalCravings += c.cravingsResistedCount;
      totalIntegrity += c.integrityScore;
    }
    final avgIntegrity = allCheckIns.isEmpty ? 85 : (totalIntegrity / allCheckIns.length).round();

    final futureSelf = AppCalculations.predictFutureSelfDate(
      currentWeightKg: currentWeight,
      targetWeightKg: targetWeight,
      weeklyAvgLossKg: weeklyAvg,
    );

    final weightChangeReason = AppCalculations.analyzeWeightChangeReason(calcData);

    return ProgressScreenState(
      chartPoints: points,
      filter: filter,
      startWeightKg: startWeight,
      targetWeightKg: targetWeight,
      currentWeightKg: currentWeight,
      totalLostKg: startWeight - currentWeight,
      weeklyAvgLossKg: weeklyAvg,
      streak: streak,
      habitConsistency: consistency,
      trend: trend,
      totalCravingsResisted: totalCravings,
      averageIntegrityScore: avgIntegrity,
      futureSelfDate: futureSelf,
      weightChangeReason: weightChangeReason,
    );
  }

  Future<void> setFilter(TimelineFilter filter) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _buildState(filter));
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}
