import 'date_utils.dart';

/// Data class representing a healthy weight range based on BMI 18.5 - 24.9.
class HealthyWeightRange {
  final double minKg;
  final double maxKg;

  const HealthyWeightRange({required this.minKg, required this.maxKg});

  String get formatted => '${minKg.toStringAsFixed(1)}–${maxKg.toStringAsFixed(1)} kg';
}

/// Data class for weight trend analysis.
class WeightTrendAnalysis {
  final double slopeKgPerDay;
  final String direction; // 'losing', 'gaining', 'stable', 'insufficient_data'
  final double? weeklyAvgLossKg;
  final DateTime? projectedCompletionDate;
  final bool hasSufficientData;

  const WeightTrendAnalysis({
    required this.slopeKgPerDay,
    required this.direction,
    this.weeklyAvgLossKg,
    this.projectedCompletionDate,
    required this.hasSufficientData,
  });

  /// Returns true if the slope indicates statistically insignificant change (< 0.005 kg/day)
  /// over a sufficient rolling window, indicating a metabolic weight plateau.
  bool get isPlateau => hasSufficientData && slopeKgPerDay.abs() < 0.005;
}

/// Data class for expanded check-in calculation metrics.
class CheckInCalcData {
  final String isoDate;
  final double? weightKg;
  final String gymAttended; // 'yes', 'no', 'emergency'
  final String workoutType; // 'Push Day', 'Pull Day', 'Leg Day', 'Full Body', 'Cardio', 'Emergency Rest'
  final bool cardioDone;
  final int stepCount;

  final bool workoutDone;
  final bool avoidedSugar;
  final bool avoidedJunk;
  final bool avoidedBiryaniFastFood;
  final bool avoidedPorno;
  final bool noInstagram;
  final bool noReelsShorts;
  final bool noDoomScrolling;

  final double studyHours;
  final int ddiaMins;
  final bool leetcodeCompleted;

  final int integrityScore;
  final bool inRecoveryMode;
  final int cravingsResistedCount;
  final String? dailyConversationAnswer;

  final int productivity;
  final double waterLitres;
  final double sleepHours;
  final int mood;
  final bool isBootstrapRecord;

  const CheckInCalcData({
    required this.isoDate,
    this.weightKg,
    this.gymAttended = 'yes',
    this.workoutType = 'Push Day',
    this.cardioDone = false,
    this.stepCount = 8000,
    required this.workoutDone,
    required this.avoidedSugar,
    required this.avoidedJunk,
    this.avoidedBiryaniFastFood = true,
    required this.avoidedPorno,
    this.noInstagram = false,
    this.noReelsShorts = false,
    this.noDoomScrolling = false,
    this.studyHours = 0.0,
    this.ddiaMins = 0,
    this.leetcodeCompleted = false,
    this.integrityScore = 85,
    this.inRecoveryMode = false,
    this.cravingsResistedCount = 0,
    this.dailyConversationAnswer,
    required this.productivity,
    required this.waterLitres,
    required this.sleepHours,
    required this.mood,
    this.isBootstrapRecord = false,
  });
}

/// Category breakdown for the deterministic Integrity Score.
class IntegrityCategoryScore {
  final String category;
  final int earned;
  final int possible;
  final String description;
  final bool isMet;

  const IntegrityCategoryScore({
    required this.category,
    required this.earned,
    required this.possible,
    required this.description,
    required this.isMet,
  });
}

/// Full detailed breakdown of the daily Integrity Score.
class IntegrityScoreResult {
  final int totalScore;
  final bool inRecoveryMode;
  final List<IntegrityCategoryScore> categories;

  const IntegrityScoreResult({
    required this.totalScore,
    required this.inRecoveryMode,
    required this.categories,
  });

  String get tierLabel {
    if (totalScore >= 90) return 'ELITE OPERATOR';
    if (totalScore >= 75) return 'HIGH INTEGRITY';
    if (totalScore >= 60) return 'CONSISTENT';
    if (totalScore >= 40) return 'DEVELOPING';
    return 'RESET NEEDED';
  }

  String get summaryDescription {
    if (inRecoveryMode) {
      return 'Operating in Recovery Mode. Priority is rest, baseline nutrition, and nervous system repair.';
    }
    if (totalScore >= 90) {
      return 'Flawless execution of physical, dietary, mental, and cognitive standards.';
    }
    if (totalScore >= 75) {
      return 'Strong daily consistency across core discipline metrics.';
    }
    if (totalScore >= 60) {
      return 'Solid foundation maintained. Minor lapses in secondary targets.';
    }
    return 'Discipline gaps identified. Review category breakdown and re-align.';
  }
}

class AppCalculations {
  AppCalculations._();

  static double calculateBmi(double weightKg, double heightCm) {
    if (weightKg <= 0 || heightCm <= 0) return 0.0;
    final heightM = heightCm / 100.0;
    return weightKg / (heightM * heightM);
  }

  /// Returns official World Health Organization (WHO) BMI classification string.
  static String getBmiClassificationWHO(double bmi) {
    if (bmi <= 0) return 'Unknown';
    if (bmi < 18.5) return 'Underweight';
    if (bmi <= 24.9) return 'Normal weight';
    if (bmi <= 29.9) return 'Overweight';
    if (bmi <= 34.9) return 'Obesity Class I';
    if (bmi <= 39.9) return 'Obesity Class II';
    return 'Obesity Class III';
  }

  static HealthyWeightRange calculateHealthyWeightRange(double heightCm) {
    if (heightCm <= 0) return const HealthyWeightRange(minKg: 0, maxKg: 0);
    final heightM = heightCm / 100.0;
    final minKg = 18.5 * (heightM * heightM);
    final maxKg = 24.9 * (heightM * heightM);
    return HealthyWeightRange(minKg: minKg, maxKg: maxKg);
  }

  static double calculateProgressPercentage({
    required double startWeightKg,
    required double currentWeightKg,
    required double targetWeightKg,
  }) {
    if (startWeightKg == targetWeightKg) return 100.0;
    final totalDelta = (startWeightKg - targetWeightKg).abs();
    final currentDelta = (startWeightKg - currentWeightKg).abs();

    if ((targetWeightKg < startWeightKg && currentWeightKg > startWeightKg) ||
        (targetWeightKg > startWeightKg && currentWeightKg < startWeightKg)) {
      return 0.0;
    }

    final percent = (currentDelta / totalDelta) * 100.0;
    return percent.clamp(0.0, 100.0);
  }

  static double calculateRemainingKg({
    required double currentWeightKg,
    required double targetWeightKg,
  }) {
    final remaining = (currentWeightKg - targetWeightKg).abs();
    return (currentWeightKg == targetWeightKg) ? 0.0 : remaining;
  }

  /// Calculates detailed daily Integrity Score breakdown (0 to 100).
  static IntegrityScoreResult calculateIntegrityScoreDetailed({
    required bool gymAttended,
    required bool avoidedSugar,
    required bool avoidedJunk,
    required bool avoidedBiryaniFastFood,
    required bool avoidedPorno,
    required double sleepHours,
    required double studyHours,
    required bool leetcodeCompleted,
    required bool inRecoveryMode,
  }) {
    if (inRecoveryMode) {
      final categories = <IntegrityCategoryScore>[
        const IntegrityCategoryScore(
          category: 'Recovery Baseline',
          earned: 40,
          possible: 40,
          description: 'Active recovery mode enabled',
          isMet: true,
        ),
        IntegrityCategoryScore(
          category: 'Rest & Restoration',
          earned: sleepHours >= 7.0 ? 30 : 0,
          possible: 30,
          description: 'Sleep >= 7.0 hours',
          isMet: sleepHours >= 7.0,
        ),
        IntegrityCategoryScore(
          category: 'Dietary Baseline',
          earned: avoidedSugar ? 30 : 0,
          possible: 30,
          description: 'Avoided refined sugar & inflammatory foods',
          isMet: avoidedSugar,
        ),
      ];
      final total = categories.fold<int>(0, (sum, item) => sum + item.earned);
      return IntegrityScoreResult(
        totalScore: total.clamp(0, 100),
        inRecoveryMode: true,
        categories: categories,
      );
    }

    final categories = <IntegrityCategoryScore>[
      IntegrityCategoryScore(
        category: 'Physical Mastery',
        earned: gymAttended ? 20 : 0,
        possible: 20,
        description: 'Completed scheduled workout / training session',
        isMet: gymAttended,
      ),
      IntegrityCategoryScore(
        category: 'Zero Sugar',
        earned: avoidedSugar ? 15 : 0,
        possible: 15,
        description: 'No added sugars or sweetened beverages',
        isMet: avoidedSugar,
      ),
      IntegrityCategoryScore(
        category: 'Clean Nutrition',
        earned: (avoidedJunk && avoidedBiryaniFastFood) ? 15 : 0,
        possible: 15,
        description: 'Avoided fast food, junk food, and heavy takeout',
        isMet: (avoidedJunk && avoidedBiryaniFastFood),
      ),
      IntegrityCategoryScore(
        category: 'Dopamine Mastery',
        earned: avoidedPorno ? 15 : 0,
        possible: 15,
        description: 'No adult content or digital overstimulation',
        isMet: avoidedPorno,
      ),
      IntegrityCategoryScore(
        category: 'Rest & Recovery',
        earned: sleepHours >= 7.0 ? 15 : 0,
        possible: 15,
        description: 'Achieved 7+ hours of quality sleep',
        isMet: sleepHours >= 7.0,
      ),
      IntegrityCategoryScore(
        category: 'Cognitive Growth',
        earned: (studyHours >= 1.0 || leetcodeCompleted) ? 20 : 0,
        possible: 20,
        description: 'Deep study >= 1.0h or coding/skill practice',
        isMet: (studyHours >= 1.0 || leetcodeCompleted),
      ),
    ];

    final total = categories.fold<int>(0, (sum, item) => sum + item.earned);
    return IntegrityScoreResult(
      totalScore: total.clamp(0, 100),
      inRecoveryMode: false,
      categories: categories,
    );
  }

  static IntegrityScoreResult calculateIntegrityScoreDetailedFromData(CheckInCalcData data) {
    return calculateIntegrityScoreDetailed(
      gymAttended: data.workoutDone || data.gymAttended == 'yes',
      avoidedSugar: data.avoidedSugar,
      avoidedJunk: data.avoidedJunk,
      avoidedBiryaniFastFood: data.avoidedBiryaniFastFood,
      avoidedPorno: data.avoidedPorno,
      sleepHours: data.sleepHours,
      studyHours: data.studyHours,
      leetcodeCompleted: data.leetcodeCompleted,
      inRecoveryMode: data.inRecoveryMode,
    );
  }

  static int calculateIntegrityScoreFromData(CheckInCalcData data) {
    return calculateIntegrityScoreDetailedFromData(data).totalScore;
  }

  /// Calculates daily Integrity Score (0 to 100).
  static int calculateIntegrityScore({
    required bool gymAttended,
    required bool avoidedSugar,
    required bool avoidedJunk,
    required bool avoidedBiryaniFastFood,
    required bool avoidedPorno,
    required double sleepHours,
    required double studyHours,
    required bool leetcodeCompleted,
    required bool inRecoveryMode,
  }) {
    return calculateIntegrityScoreDetailed(
      gymAttended: gymAttended,
      avoidedSugar: avoidedSugar,
      avoidedJunk: avoidedJunk,
      avoidedBiryaniFastFood: avoidedBiryaniFastFood,
      avoidedPorno: avoidedPorno,
      sleepHours: sleepHours,
      studyHours: studyHours,
      leetcodeCompleted: leetcodeCompleted,
      inRecoveryMode: inRecoveryMode,
    ).totalScore;
  }

  /// Analyzes recent weight fluctuation over the past 5 days and explains spikes without panic.
  static String analyzeWeightChangeReason(List<CheckInCalcData> entries) {
    if (entries.isEmpty) return 'Consistent progress.';
    final sorted = List<CheckInCalcData>.from(entries)
      ..sort((a, b) => b.isoDate.compareTo(a.isoDate));

    if (sorted.length < 2) return 'Tracking baseline established.';
    final latest = sorted.first;
    final previous = sorted[1];

    if (latest.weightKg != null && previous.weightKg != null) {
      final diff = latest.weightKg! - previous.weightKg!;
      if (diff > 0.4) {
        if (latest.sleepHours < 6.5) {
          return 'Water retention due to poor sleep. Not fat gain.';
        } else if (!latest.avoidedBiryaniFastFood || !latest.avoidedJunk) {
          return 'Temporary sodium retention from restaurant/junk meal.';
        } else if (latest.workoutType.contains('Leg') || latest.workoutType.contains('Full')) {
          return 'Muscle glycogen & water replenishment after heavy workout.';
        }
        return 'Normal daily physiological fluctuation.';
      }
    }
    return 'Metabolic trend stable and on target.';
  }

  /// Predicts future self achievement dates based on target weight.
  static String predictFutureSelfDate({
    required double currentWeightKg,
    required double targetWeightKg,
    required double? weeklyAvgLossKg,
  }) {
    final remaining = currentWeightKg - targetWeightKg;
    if (remaining <= 0) return 'Achieved';

    final effectiveLoss = (weeklyAvgLossKg != null && weeklyAvgLossKg > 0.1)
        ? weeklyAvgLossKg
        : 0.35; // default healthy baseline 0.35 kg/wk

    final weeksNeeded = remaining / effectiveLoss;
    final targetDate = DateTime.now().add(Duration(days: (weeksNeeded * 7).round()));
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[targetDate.month - 1]} ${targetDate.day}';
  }

  /// Calculates consecutive daily check-in streak ending today or yesterday.
  /// Emergency rest preserves the streak!
  static int calculateStreak(List<CheckInCalcData> allEntries) {
    final validEntries = allEntries.where((e) => !e.isBootstrapRecord).toList();
    if (validEntries.isEmpty) return 0;
    final sorted = List<CheckInCalcData>.from(validEntries)
      ..sort((a, b) => b.isoDate.compareTo(a.isoDate));

    final Map<String, CheckInCalcData> map = {
      for (final e in sorted) e.isoDate: e
    };

    final today = AppDateUtils.todayIso;
    final yesterday = AppDateUtils.yesterdayIso;

    DateTime cursor;
    if (map.containsKey(today)) {
      cursor = AppDateUtils.fromIsoDate(today);
    } else if (map.containsKey(yesterday)) {
      cursor = AppDateUtils.fromIsoDate(yesterday);
    } else {
      return 0; // Streak broken
    }

    int streak = 0;
    while (true) {
      final iso = AppDateUtils.toIsoDate(cursor);
      if (map.containsKey(iso)) {
        streak++;
        cursor = cursor.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  static double calculateHabitConsistency(List<CheckInCalcData> entries) {
    if (entries.isEmpty) return 0.0;
    int totalPossible = entries.length * 6;
    int totalCompleted = 0;
    for (final e in entries) {
      if (e.workoutDone || e.gymAttended == 'yes' || e.gymAttended == 'emergency') totalCompleted++;
      if (e.avoidedSugar) totalCompleted++;
      if (e.avoidedJunk) totalCompleted++;
      if (e.avoidedBiryaniFastFood) totalCompleted++;
      if (e.avoidedPorno) totalCompleted++;
      if (e.leetcodeCompleted || e.studyHours > 0) totalCompleted++;
    }
    if (totalPossible == 0) return 0.0;
    return (totalCompleted / totalPossible) * 100.0;
  }

  static WeightTrendAnalysis analyzeWeightTrend(
    List<CheckInCalcData> entries,
    double targetWeightKg,
  ) {
    final validEntries = entries
        .where((e) => e.weightKg != null && e.weightKg! > 0)
        .toList()
      ..sort((a, b) => a.isoDate.compareTo(b.isoDate));

    if (validEntries.length < 2) {
      return const WeightTrendAnalysis(
        slopeKgPerDay: 0,
        direction: 'insufficient_data',
        hasSufficientData: false,
      );
    }

    final firstDate = AppDateUtils.fromIsoDate(validEntries.first.isoDate);
    final n = validEntries.length;

    double sumX = 0;
    double sumY = 0;
    double sumXY = 0;
    double sumX2 = 0;

    for (final entry in validEntries) {
      final days = AppDateUtils.fromIsoDate(entry.isoDate).difference(firstDate).inDays.toDouble();
      final weight = entry.weightKg!;
      sumX += days;
      sumY += weight;
      sumXY += days * weight;
      sumX2 += days * days;
    }

    final denominator = (n * sumX2 - sumX * sumX);
    if (denominator == 0) {
      return const WeightTrendAnalysis(
        slopeKgPerDay: 0,
        direction: 'stable',
        hasSufficientData: true,
      );
    }

    final slope = (n * sumXY - sumX * sumY) / denominator;
    final weeklyAvgLossKg = -slope * 7.0;

    String direction = 'plateau';
    if (slope <= -0.005) {
      direction = 'losing';
    } else if (slope >= 0.005) {
      direction = 'gaining';
    }

    DateTime? projectedCompletionDate;
    if (slope < 0) {
      final currentWeight = validEntries.last.weightKg!;
      final kgToTarget = currentWeight - targetWeightKg;
      if (kgToTarget > 0) {
        final daysNeeded = (kgToTarget / -slope).round();
        final lastDate = AppDateUtils.fromIsoDate(validEntries.last.isoDate);
        projectedCompletionDate = lastDate.add(Duration(days: daysNeeded));
      } else {
        projectedCompletionDate = AppDateUtils.fromIsoDate(validEntries.last.isoDate);
      }
    }

    return WeightTrendAnalysis(
      slopeKgPerDay: slope,
      direction: direction,
      weeklyAvgLossKg: weeklyAvgLossKg,
      projectedCompletionDate: projectedCompletionDate,
      hasSufficientData: true,
    );
  }
}
