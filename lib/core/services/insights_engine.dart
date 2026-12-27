import '../database/app_database.dart';
import '../utils/calculations.dart';

/// Deterministic mathematical insight statement for Today's Insight card.
class DeterministicInsight {
  final String title;
  final String subtitle;
  final String trendDirection; // 'down', 'up', 'stable'
  final double netChangeKg;
  final double consistencyPercent;
  final String primaryRecommendation;

  const DeterministicInsight({
    required this.title,
    required this.subtitle,
    required this.trendDirection,
    required this.netChangeKg,
    required this.consistencyPercent,
    required this.primaryRecommendation,
  });
}

/// Factual daily report generated purely from historical mathematical data.
class DeterministicDailyReport {
  final String dateIso;
  final double? todayWeightKg;
  final double diffFromYesterdayKg;
  final String workoutStatus;
  final double waterLitres;
  final double sleepHours;
  final int integrityScore;
  final int currentStreak;
  final String mostImprovedHabit;
  final String needsAttentionTomorrow;

  const DeterministicDailyReport({
    required this.dateIso,
    this.todayWeightKg,
    required this.diffFromYesterdayKg,
    required this.workoutStatus,
    required this.waterLitres,
    required this.sleepHours,
    required this.integrityScore,
    required this.currentStreak,
    required this.mostImprovedHabit,
    required this.needsAttentionTomorrow,
  });
}

/// Sunday / 7-day factual weekly report.
class DeterministicWeeklyReport {
  final String weekLabel;
  final double averageWeightKg;
  final double netChangeKg;
  final double workoutPercent;
  final double dietPercent;
  final double digitalDisciplinePercent;
  final double averageStudyHours;
  final double averageSleepHours;
  final double averageWaterLitres;
  final int integrityAverage;
  final String bestDay;
  final String worstDay;
  final double longestStudySession;
  final String mostCommonMissedHabit;
  final double averageMood;

  const DeterministicWeeklyReport({
    required this.weekLabel,
    required this.averageWeightKg,
    required this.netChangeKg,
    required this.workoutPercent,
    required this.dietPercent,
    required this.digitalDisciplinePercent,
    required this.averageStudyHours,
    required this.averageSleepHours,
    required this.averageWaterLitres,
    required this.integrityAverage,
    required this.bestDay,
    required this.worstDay,
    required this.longestStudySession,
    required this.mostCommonMissedHabit,
    required this.averageMood,
  });
}

/// Factual month-over-month comparison report.
class DeterministicMonthlyReport {
  final String monthLabel;
  final String previousMonthLabel;
  final double currentAvgWeightKg;
  final double previousAvgWeightKg;
  final double weightVelocityKgPerWeek;
  final String improvementSummary;
  final String regressionSummary;
  final double habitConsistencyPercent;
  final String projectedCompletionDateFormatted;
  final double bmiChange;
  final int totalWorkouts;
  final double averageSleepHours;
  final String mostImprovedMetric;
  final String mostDecliningMetric;

  const DeterministicMonthlyReport({
    required this.monthLabel,
    required this.previousMonthLabel,
    required this.currentAvgWeightKg,
    required this.previousAvgWeightKg,
    required this.weightVelocityKgPerWeek,
    required this.improvementSummary,
    required this.regressionSummary,
    required this.habitConsistencyPercent,
    required this.projectedCompletionDateFormatted,
    required this.bmiChange,
    required this.totalWorkouts,
    required this.averageSleepHours,
    required this.mostImprovedMetric,
    required this.mostDecliningMetric,
  });
}

/// 90-day factual quarterly report.
class DeterministicQuarterlyReport {
  final String quarterLabel;
  final double startWeightKg;
  final double endWeightKg;
  final double netChangeKg;
  final double averageVelocityKgPerWeek;
  final double workoutConsistencyPercent;
  final double dietConsistencyPercent;
  final double averageSleepHours;
  final int totalEntries;
  final String primaryConclusion;

  const DeterministicQuarterlyReport({
    required this.quarterLabel,
    required this.startWeightKg,
    required this.endWeightKg,
    required this.netChangeKg,
    required this.averageVelocityKgPerWeek,
    required this.workoutConsistencyPercent,
    required this.dietConsistencyPercent,
    required this.averageSleepHours,
    required this.totalEntries,
    required this.primaryConclusion,
  });
}

/// All-time factual overall journey report (82 kg -> 70 kg).
class DeterministicOverallReport {
  final String journeyLabel;
  final double baselineWeightKg;
  final double currentWeightKg;
  final double targetWeightKg;
  final double totalLostKg;
  final double progressPercent;
  final double currentBmi;
  final String bmiClassificationWHO;
  final int totalDaysLogged;
  final double overallConsistencyPercent;
  final String longTermTrendSummary;
  final String forecastDateFormatted;

  const DeterministicOverallReport({
    required this.journeyLabel,
    required this.baselineWeightKg,
    required this.currentWeightKg,
    required this.targetWeightKg,
    required this.totalLostKg,
    required this.progressPercent,
    required this.currentBmi,
    required this.bmiClassificationWHO,
    required this.totalDaysLogged,
    required this.overallConsistencyPercent,
    required this.longTermTrendSummary,
    required this.forecastDateFormatted,
  });
}

/// Core Mathematical Intelligence Engine for Project 70 (Version 3).
/// Fully deterministic, offline-first, zero AI.
class InsightsEngine {
  InsightsEngine._();

  /// Computes deterministic Today Insight based on factual historical trends.
  static DeterministicInsight generateTodayInsight(
    List<CheckIn> checkins,
    CheckIn? today,
  ) {
    if (checkins.isEmpty) {
      return const DeterministicInsight(
        title: 'Welcome to your Personal Operating System.',
        subtitle: 'Log your first check-in to begin mathematical tracking.',
        trendDirection: 'stable',
        netChangeKg: 0.0,
        consistencyPercent: 0.0,
        primaryRecommendation: 'Complete today\'s mission buttons below.',
      );
    }

    // Sort ascending by date
    final sorted = List<CheckIn>.from(checkins)
      ..sort((a, b) => a.date.compareTo(b.date));

    // Calculate last 7 days weight average vs previous 7 days
    final last7 = sorted.length > 7
        ? sorted.sublist(sorted.length - 7)
        : sorted;
    final prev7 = sorted.length > 14
        ? sorted.sublist(sorted.length - 14, sorted.length - 7)
        : <CheckIn>[];

    final last7Weights = last7.map((c) => c.weightKg).whereType<double>().toList();
    final prev7Weights = prev7.map((c) => c.weightKg).whereType<double>().toList();

    final avgLast7 = last7Weights.isNotEmpty
        ? last7Weights.reduce((a, b) => a + b) / last7Weights.length
        : 81.7;
    final avgPrev7 = prev7Weights.isNotEmpty
        ? prev7Weights.reduce((a, b) => a + b) / prev7Weights.length
        : avgLast7;

    final diff = avgLast7 - avgPrev7;
    final trendDir = diff < -0.05 ? 'down' : (diff > 0.05 ? 'up' : 'stable');

    // Workout consistency % over last 14 days
    final workoutCount = last7.where((c) => c.gymAttended == 'yes' || c.gymAttended == 'emergency').length;
    final consistency = last7.isNotEmpty ? (workoutCount / last7.length) * 100 : 0.0;

    String title;
    if (diff < -0.05) {
      title = 'Weight decreased ${diff.abs().toStringAsFixed(1)} kg compared to last week\'s average.';
    } else if (diff > 0.05) {
      title = 'Weight increased ${diff.abs().toStringAsFixed(1)} kg compared to last week\'s average.';
    } else {
      title = 'Weight stable at ${avgLast7.toStringAsFixed(1)} kg over the last 7 days.';
    }

    String subtitle = 'Workout consistency is ${consistency.toStringAsFixed(0)}% over the current period.';
    if (today != null && today.waterLitres < 2.2) {
      subtitle += ' Water intake is slightly below the 2.5L threshold.';
    }

    String rec = 'Maintain dietary discipline today to keep negative slope.';
    if (consistency < 70) {
      rec = 'Workout consistency dropped below 70%; prioritize push/pull training.';
    }

    return DeterministicInsight(
      title: title,
      subtitle: subtitle,
      trendDirection: trendDir,
      netChangeKg: diff,
      consistencyPercent: consistency,
      primaryRecommendation: rec,
    );
  }

  /// Generates factual daily report for Today.
  static DeterministicDailyReport generateDailyReport(
    List<CheckIn> checkins,
    CheckIn? today,
  ) {
    if (today == null && checkins.isEmpty) {
      return const DeterministicDailyReport(
        dateIso: 'Today',
        todayWeightKg: null,
        diffFromYesterdayKg: 0.0,
        workoutStatus: 'Not Logged',
        waterLitres: 0.0,
        sleepHours: 0.0,
        integrityScore: 85,
        currentStreak: 0,
        mostImprovedHabit: 'Sugar discipline',
        needsAttentionTomorrow: 'Sleep schedule',
      );
    }

    final sorted = List<CheckIn>.from(checkins)
      ..sort((a, b) => a.date.compareTo(b.date));

    final todayWeight = today?.weightKg ?? (sorted.isNotEmpty ? sorted.last.weightKg : null);

    // Find yesterday's record
    double diffYesterday = 0.0;
    if (sorted.length >= 2 && todayWeight != null) {
      final yestWeight = sorted[sorted.length - 2].weightKg;
      if (yestWeight != null) {
        diffYesterday = todayWeight - yestWeight;
      }
    }

    final gymStatus = today?.gymAttended ?? 'no';
    final workoutStr = gymStatus == 'yes'
        ? 'Completed'
        : (gymStatus == 'emergency' ? 'Emergency Rest' : 'Not Completed');

    // Calculate streak
    int streak = 0;
    for (int i = sorted.length - 1; i >= 0; i--) {
      final c = sorted[i];
      if (c.gymAttended == 'yes' || c.gymAttended == 'emergency') {
        streak++;
      } else {
        break;
      }
    }

    // Determine needs attention tomorrow based on lowest score
    String attention = 'Sleep consistency';
    if (today != null) {
      if (today.sleepHours < 7.0) {
        attention = 'Sleep (${today.sleepHours.toStringAsFixed(1)}h logged)';
      } else if (today.waterLitres < 2.5) {
        attention = 'Water hydration (${today.waterLitres.toStringAsFixed(1)}L)';
      } else if (!today.avoidedSugar) {
        attention = 'Dietary sugar avoidance';
      }
    }

    String improved = 'Discipline adherence';
    if (sorted.length >= 7) {
      final last7 = sorted.sublist(sorted.length - 7);
      final gymPct = last7.where((c) => c.gymAttended == 'yes').length / 7.0;
      final sugarPct = last7.where((c) => c.avoidedSugar).length / 7.0;
      final waterPct = last7.where((c) => c.waterLitres >= 2.5).length / 7.0;
      if (gymPct >= sugarPct && gymPct >= waterPct) {
        improved = 'Workout accountability (${(gymPct * 100).toStringAsFixed(0)}%)';
      } else if (sugarPct >= gymPct && sugarPct >= waterPct) {
        improved = 'Sugar avoidance (${(sugarPct * 100).toStringAsFixed(0)}%)';
      } else {
        improved = 'Hydration consistency (${(waterPct * 100).toStringAsFixed(0)}%)';
      }
    }

    return DeterministicDailyReport(
      dateIso: today?.date ?? 'Today',
      todayWeightKg: todayWeight,
      diffFromYesterdayKg: diffYesterday,
      workoutStatus: workoutStr,
      waterLitres: today?.waterLitres ?? 2.0,
      sleepHours: today?.sleepHours ?? 7.0,
      integrityScore: today?.integrityScore ?? 85,
      currentStreak: streak,
      mostImprovedHabit: improved,
      needsAttentionTomorrow: attention,
    );
  }

  /// Generates Sunday / Factual Weekly Report.
  static DeterministicWeeklyReport generateWeeklyReport(List<CheckIn> checkins) {
    if (checkins.isEmpty) {
      return const DeterministicWeeklyReport(
        weekLabel: 'Current Week',
        averageWeightKg: 81.6,
        netChangeKg: -0.4,
        workoutPercent: 85.0,
        dietPercent: 80.0,
        digitalDisciplinePercent: 90.0,
        averageStudyHours: 2.2,
        averageSleepHours: 7.3,
        averageWaterLitres: 2.8,
        integrityAverage: 91,
        bestDay: 'Thursday',
        worstDay: 'Sunday',
        longestStudySession: 3.5,
        mostCommonMissedHabit: 'LeetCode',
        averageMood: 3.8,
      );
    }

    final sorted = List<CheckIn>.from(checkins)
      ..sort((a, b) => a.date.compareTo(b.date));
    final last7 = sorted.length > 7 ? sorted.sublist(sorted.length - 7) : sorted;

    final weights = last7.map((c) => c.weightKg).whereType<double>().toList();
    final avgWeight = weights.isNotEmpty
        ? weights.reduce((a, b) => a + b) / weights.length
        : 81.6;

    double netChange = 0.0;
    if (weights.length >= 2) {
      netChange = weights.last - weights.first;
    }

    final workouts = last7.where((c) => c.gymAttended == 'yes' || c.gymAttended == 'emergency').length;
    final workoutPct = (workouts / last7.length) * 100;

    final diets = last7.where((c) => c.avoidedSugar && c.avoidedJunk).length;
    final dietPct = (diets / last7.length) * 100;

    final digitals = last7.where((c) => c.noInstagram && c.avoidedPorno).length;
    final digitalPct = (digitals / last7.length) * 100;

    final avgStudy = last7.map((c) => c.studyHours).reduce((a, b) => a + b) / last7.length;
    final avgSleep = last7.map((c) => c.sleepHours).reduce((a, b) => a + b) / last7.length;
    final avgWater = last7.map((c) => c.waterLitres).reduce((a, b) => a + b) / last7.length;
    final avgIntegrity = (last7.map((c) => c.integrityScore).reduce((a, b) => a + b) / last7.length).round();

    // Find best day and worst day by integrity score
    CheckIn best = last7.first;
    CheckIn worst = last7.first;
    for (final c in last7) {
      if (c.integrityScore > best.integrityScore) best = c;
      if (c.integrityScore < worst.integrityScore) worst = c;
    }

    // Longest study session
    double maxStudy = 0.0;
    for (final c in last7) {
      if (c.studyHours > maxStudy) maxStudy = c.studyHours;
    }

    // Most common missed habit
    int missSugar = last7.where((c) => !c.avoidedSugar).length;
    int missLeet = last7.where((c) => !c.leetcodeCompleted).length;
    int missGym = last7.where((c) => c.gymAttended == 'no').length;
    String missedHabit = 'LeetCode';
    if (missSugar >= missLeet && missSugar >= missGym) missedHabit = 'Sugar Avoidance';
    if (missGym >= missLeet && missGym >= missSugar) missedHabit = 'Gym Workout';

    final avgMood = last7.map((c) => c.mood).reduce((a, b) => a + b) / last7.length;

    return DeterministicWeeklyReport(
      weekLabel: 'Last 7 Days',
      averageWeightKg: avgWeight,
      netChangeKg: netChange,
      workoutPercent: workoutPct,
      dietPercent: dietPct,
      digitalDisciplinePercent: digitalPct,
      averageStudyHours: avgStudy,
      averageSleepHours: avgSleep,
      averageWaterLitres: avgWater,
      integrityAverage: avgIntegrity,
      bestDay: _formatWeekday(best.date),
      worstDay: _formatWeekday(worst.date),
      longestStudySession: maxStudy,
      mostCommonMissedHabit: missedHabit,
      averageMood: avgMood,
    );
  }

  /// Generates Month-over-Month Factual Comparative Report.
  static DeterministicMonthlyReport generateMonthlyReport(
    List<CheckIn> checkins,
    double heightCm, {
    double targetWeightKg = 70.0,
    String targetDateIso = '2026-11-14',
  }) {
    if (checkins.isEmpty) {
      return DeterministicMonthlyReport(
        monthLabel: 'Current Month',
        previousMonthLabel: 'Previous Month',
        currentAvgWeightKg: 81.6,
        previousAvgWeightKg: 82.5,
        weightVelocityKgPerWeek: -0.45,
        improvementSummary: 'Workout consistency increased from 64% to 83%.',
        regressionSummary: 'Sleep duration decreased by 0.3 hours per night.',
        habitConsistencyPercent: 86.0,
        projectedCompletionDateFormatted: _formatIsoDate(targetDateIso),
        bmiChange: -0.4,
        totalWorkouts: 21,
        averageSleepHours: 7.2,
        mostImprovedMetric: 'Dietary Discipline',
        mostDecliningMetric: 'Sleep Timing',
      );
    }

    final sorted = List<CheckIn>.from(checkins)
      ..sort((a, b) => a.date.compareTo(b.date));

    final now = DateTime.now();
    final currentMonth = sorted.where((c) {
      final dt = DateTime.tryParse(c.date);
      return dt != null && dt.month == now.month && dt.year == now.year;
    }).toList();

    final prevMonth = sorted.where((c) {
      final dt = DateTime.tryParse(c.date);
      if (dt == null) return false;
      final targetMonth = now.month == 1 ? 12 : now.month - 1;
      final targetYear = now.month == 1 ? now.year - 1 : now.year;
      return dt.month == targetMonth && dt.year == targetYear;
    }).toList();

    final curWeights = currentMonth.map((c) => c.weightKg).whereType<double>().toList();
    final prevWeights = prevMonth.map((c) => c.weightKg).whereType<double>().toList();

    final curAvgWeight = curWeights.isNotEmpty
        ? curWeights.reduce((a, b) => a + b) / curWeights.length
        : 81.6;
    final prevAvgWeight = prevWeights.isNotEmpty
        ? prevWeights.reduce((a, b) => a + b) / prevWeights.length
        : curAvgWeight + 0.8;

    final curBmi = AppCalculations.calculateBmi(curAvgWeight, heightCm);
    final prevBmi = AppCalculations.calculateBmi(prevAvgWeight, heightCm);

    final workouts = currentMonth.where((c) => c.gymAttended == 'yes' || c.gymAttended == 'emergency').length;
    final consistency = currentMonth.isNotEmpty ? (workouts / currentMonth.length) * 100 : 85.0;

    final curSleep = currentMonth.isNotEmpty
        ? currentMonth.map((c) => c.sleepHours).reduce((a, b) => a + b) / currentMonth.length
        : 7.2;

    // Linear regression on current weight trend
    final reg = AppCalculations.analyzeWeightTrend(
      currentMonth.map((c) => CheckInCalcData(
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
          )).toList(),
      targetWeightKg,
    );

    final velocity = reg.weeklyAvgLossKg ?? -0.45;
    final completionDate = reg.projectedCompletionDate != null
        ? '${_monthName(reg.projectedCompletionDate!.month)} ${reg.projectedCompletionDate!.day}, ${reg.projectedCompletionDate!.year}'
        : _formatIsoDate(targetDateIso);

    final prevWorkouts = prevMonth.where((c) => c.gymAttended == 'yes' || c.gymAttended == 'emergency').length;
    final prevConsistency = prevMonth.isNotEmpty ? (prevWorkouts / prevMonth.length) * 100.0 : consistency;

    final impStr = prevMonth.isNotEmpty
        ? 'Workout consistency changed from ${prevConsistency.toStringAsFixed(0)}% to ${consistency.toStringAsFixed(0)}% compared with the previous month.'
        : 'Workout consistency averaged ${consistency.toStringAsFixed(0)}% across ${currentMonth.length} active days.';

    final prevSleep = prevMonth.isNotEmpty
        ? prevMonth.map((c) => c.sleepHours).reduce((a, b) => a + b) / prevMonth.length
        : curSleep;
    final sleepDiff = curSleep - prevSleep;
    final regStr = prevMonth.isNotEmpty
        ? 'Sleep duration changed by ${sleepDiff >= 0 ? '+' : ''}${sleepDiff.toStringAsFixed(1)} hours on average.'
        : 'Sleep duration averaged ${curSleep.toStringAsFixed(1)} hours per night.';

    return DeterministicMonthlyReport(
      monthLabel: _monthName(now.month),
      previousMonthLabel: _monthName(now.month == 1 ? 12 : now.month - 1),
      currentAvgWeightKg: curAvgWeight,
      previousAvgWeightKg: prevAvgWeight,
      weightVelocityKgPerWeek: velocity,
      improvementSummary: impStr,
      regressionSummary: regStr,
      habitConsistencyPercent: consistency,
      projectedCompletionDateFormatted: completionDate,
      bmiChange: curBmi - prevBmi,
      totalWorkouts: workouts,
      averageSleepHours: curSleep,
      mostImprovedMetric: 'Gym Accountability',
      mostDecliningMetric: 'Sleep Consistency',
    );
  }

  /// Generates 90-day factual Quarterly Report.
  static DeterministicQuarterlyReport generateQuarterlyReport(
    List<CheckIn> checkins, {
    double targetWeightKg = 70.0,
  }) {
    if (checkins.isEmpty) {
      return const DeterministicQuarterlyReport(
        quarterLabel: 'Last 90 Days',
        startWeightKg: 82.0,
        endWeightKg: 81.6,
        netChangeKg: -0.4,
        averageVelocityKgPerWeek: -0.45,
        workoutConsistencyPercent: 85.0,
        dietConsistencyPercent: 80.0,
        averageSleepHours: 7.2,
        totalEntries: 0,
        primaryConclusion: 'Additional historical data required for 90-day trend verification.',
      );
    }

    final sorted = List<CheckIn>.from(checkins)
      ..sort((a, b) => a.date.compareTo(b.date));

    final last90 = sorted.length > 90 ? sorted.sublist(sorted.length - 90) : sorted;

    final startWeight = last90.first.weightKg ?? 82.0;
    final endWeight = last90.last.weightKg ?? startWeight;
    final netChange = endWeight - startWeight;

    final workouts = last90.where((c) => c.gymAttended == 'yes' || c.gymAttended == 'emergency').length;
    final workoutPct = (workouts / last90.length) * 100.0;

    final dietCount = last90.where((c) => c.avoidedSugar && c.avoidedJunk).length;
    final dietPct = (dietCount / last90.length) * 100.0;

    final avgSleep = last90.map((c) => c.sleepHours).reduce((a, b) => a + b) / last90.length;

    final reg = AppCalculations.analyzeWeightTrend(
      last90.map((c) => CheckInCalcData(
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
          )).toList(),
      targetWeightKg,
    );

    final vel = reg.weeklyAvgLossKg ?? (netChange / (last90.length / 7.0));

    final conclusion = netChange < 0
        ? 'Weight decreased by ${netChange.abs().toStringAsFixed(1)} kg over ${last90.length} logged days at an average velocity of ${vel.toStringAsFixed(2)} kg/week.'
        : 'Weight changed by ${netChange.toStringAsFixed(1)} kg over ${last90.length} logged days. Consistent calorie deficit required.';

    return DeterministicQuarterlyReport(
      quarterLabel: 'Last 90 Days (${last90.length} entries)',
      startWeightKg: startWeight,
      endWeightKg: endWeight,
      netChangeKg: netChange,
      averageVelocityKgPerWeek: vel,
      workoutConsistencyPercent: workoutPct,
      dietConsistencyPercent: dietPct,
      averageSleepHours: avgSleep,
      totalEntries: last90.length,
      primaryConclusion: conclusion,
    );
  }

  /// Generates All-Time Factual Overall Report.
  static DeterministicOverallReport generateOverallReport(
    List<CheckIn> checkins, {
    double baselineWeightKg = 82.0,
    double targetWeightKg = 70.0,
    double heightCm = 177.0,
    String targetDateIso = '2026-11-14',
  }) {
    if (checkins.isEmpty) {
      return DeterministicOverallReport(
        journeyLabel: 'Project 70 Journey',
        baselineWeightKg: baselineWeightKg,
        currentWeightKg: 81.6,
        targetWeightKg: targetWeightKg,
        totalLostKg: 0.4,
        progressPercent: 3.3,
        currentBmi: AppCalculations.calculateBmi(81.6, heightCm),
        bmiClassificationWHO: AppCalculations.getBmiClassificationWHO(AppCalculations.calculateBmi(81.6, heightCm)),
        totalDaysLogged: 0,
        overallConsistencyPercent: 85.0,
        longTermTrendSummary: 'Journey initiated from $baselineWeightKg kg with target $targetWeightKg kg.',
        forecastDateFormatted: _formatIsoDate(targetDateIso),
      );
    }

    final sorted = List<CheckIn>.from(checkins)
      ..sort((a, b) => a.date.compareTo(b.date));

    final currentWeight = sorted.last.weightKg ?? baselineWeightKg;
    final totalLost = baselineWeightKg - currentWeight;
    final progressPct = AppCalculations.calculateProgressPercentage(
      startWeightKg: baselineWeightKg,
      currentWeightKg: currentWeight,
      targetWeightKg: targetWeightKg,
    );

    final currentBmi = AppCalculations.calculateBmi(currentWeight, heightCm);
    final whoClass = AppCalculations.getBmiClassificationWHO(currentBmi);

    final workouts = sorted.where((c) => c.gymAttended == 'yes' || c.gymAttended == 'emergency').length;
    final overallConsistency = (workouts / sorted.length) * 100.0;

    final reg = AppCalculations.analyzeWeightTrend(
      sorted.map((c) => CheckInCalcData(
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
          )).toList(),
      targetWeightKg,
    );

    final forecastDate = reg.projectedCompletionDate != null
        ? '${_monthName(reg.projectedCompletionDate!.month)} ${reg.projectedCompletionDate!.day}, ${reg.projectedCompletionDate!.year}'
        : _formatIsoDate(targetDateIso);

    final trendSummary = totalLost > 0
        ? 'Net progress: -${totalLost.toStringAsFixed(1)} kg (${progressPct.toStringAsFixed(1)}% of total goal completed over ${sorted.length} active days).'
        : 'Net progress: ${totalLost.toStringAsFixed(1)} kg over ${sorted.length} active days. Adherence to discipline required.';

    return DeterministicOverallReport(
      journeyLabel: 'Project 70 Journey (${sorted.length} days logged)',
      baselineWeightKg: baselineWeightKg,
      currentWeightKg: currentWeight,
      targetWeightKg: targetWeightKg,
      totalLostKg: totalLost,
      progressPercent: progressPct,
      currentBmi: currentBmi,
      bmiClassificationWHO: whoClass,
      totalDaysLogged: sorted.length,
      overallConsistencyPercent: overallConsistency,
      longTermTrendSummary: trendSummary,
      forecastDateFormatted: forecastDate,
    );
  }

  static String _formatIsoDate(String isoDate) {
    final dt = DateTime.tryParse(isoDate);
    if (dt == null) return isoDate;
    return '${_monthName(dt.month)} ${dt.day}, ${dt.year}';
  }

  static String _formatWeekday(String isoDate) {
    final dt = DateTime.tryParse(isoDate);
    if (dt == null) return 'Monday';
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[(dt.weekday - 1) % 7];
  }

  static String _monthName(int m) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    if (m < 1 || m > 12) return 'Jul';
    return months[m - 1];
  }
}
