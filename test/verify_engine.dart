// ignore_for_file: avoid_print
import 'package:p70/core/utils/calculations.dart';
import 'package:p70/core/utils/date_utils.dart';

void main() {
  print('=== STARTING PROJECT 70 DETERMINISTIC INTEGRITY SCORE & DATE ENGINE AUDIT ===\n');

  // 1. Test Perfect Check-In -> 100 points, APPLE HEALTH ELITE
  {
    const data = CheckInCalcData(
      isoDate: '2026-07-28',
      gymAttended: 'yes',
      workoutDone: true,
      waterLitres: 3.0,
      sleepHours: 8.0,
      avoidedSugar: true,
      avoidedJunk: true,
      avoidedPorno: true,
      productivity: 5,
      mood: 5,
      studyHours: 2.0,
      leetcodeCompleted: true,
    );

    final result = AppCalculations.calculateIntegrityScoreDetailedFromData(data);
    assert(result.totalScore == 100, 'Expected 100, got ${result.totalScore}');
    assert(result.tierLabel == 'ELITE OPERATOR', 'Expected ELITE OPERATOR, got ${result.tierLabel}');
    assert(result.categories.length == 6, 'Expected 6 categories, got ${result.categories.length}');
    assert(result.categories[0].earned == 20, 'Expected Physical Mastery 20 pts');
    assert(result.categories[1].earned == 15, 'Expected Zero Sugar 15 pts');
    assert(result.categories[2].earned == 15, 'Expected Clean Nutrition 15 pts');
    assert(result.categories[3].earned == 15, 'Expected Dopamine Mastery 15 pts');
    assert(result.categories[4].earned == 15, 'Expected Rest & Recovery 15 pts');
    assert(result.categories[5].earned == 20, 'Expected Cognitive Growth 20 pts');

    print('✓ Test 1 Passed: Perfect Check-In yields 100/100 (ELITE OPERATOR across 6 categories)');
  }

  // 2. Test Recovery Mode Check-In -> 100 points (40 + 30 + 30 across 3 categories)
  {
    const data = CheckInCalcData(
      isoDate: '2026-07-28',
      gymAttended: 'no',
      workoutDone: false,
      waterLitres: 2.5,
      sleepHours: 8.0,
      avoidedSugar: true,
      avoidedJunk: true,
      avoidedPorno: true,
      productivity: 4,
      mood: 4,
      studyHours: 0.0,
      inRecoveryMode: true,
    );

    final result = AppCalculations.calculateIntegrityScoreDetailedFromData(data);
    assert(result.totalScore == 100, 'Expected 100 in recovery mode, got ${result.totalScore}');
    assert(result.inRecoveryMode == true, 'Expected inRecoveryMode to be true');
    assert(result.categories.length == 3, 'Expected 3 recovery categories');
    assert(result.categories[0].earned == 40, 'Expected Recovery Baseline 40 pts');
    assert(result.categories[1].earned == 30, 'Expected Rest & Restoration 30 pts');
    assert(result.categories[2].earned == 30, 'Expected Dietary Baseline 30 pts');

    print('✓ Test 2 Passed: Recovery Mode correctly calculates recovery baseline (100/100 across 3 categories)');
  }

  // 3. Test Missing Gym -> -20 pts -> Total = 80
  {
    const data = CheckInCalcData(
      isoDate: '2026-07-28',
      gymAttended: 'no',
      workoutDone: false,
      waterLitres: 3.0,
      sleepHours: 8.0,
      avoidedSugar: true,
      avoidedJunk: true,
      avoidedPorno: true,
      productivity: 5,
      mood: 5,
      studyHours: 2.0,
      leetcodeCompleted: true,
    );

    final result = AppCalculations.calculateIntegrityScoreDetailedFromData(data);
    assert(result.totalScore == 80, 'Expected 80, got ${result.totalScore}');
    assert(result.categories[0].earned == 0, 'Expected Gym 0 pts');
    assert(result.tierLabel == 'HIGH INTEGRITY', 'Expected HIGH INTEGRITY, got ${result.tierLabel}');

    print('✓ Test 3 Passed: Missing gym workout removes 20 pts (80/100 HIGH INTEGRITY)');
  }

  // 4. Test Zero Activity Check-In -> 0 points, RESET NEEDED
  {
    const data = CheckInCalcData(
      isoDate: '2026-07-28',
      gymAttended: 'no',
      workoutDone: false,
      waterLitres: 0.0,
      sleepHours: 0.0,
      avoidedSugar: false,
      avoidedJunk: false,
      avoidedPorno: false,
      productivity: 1,
      mood: 1,
      studyHours: 0.0,
      leetcodeCompleted: false,
    );

    final result = AppCalculations.calculateIntegrityScoreDetailedFromData(data);
    assert(result.totalScore == 0, 'Expected 0, got ${result.totalScore}');
    assert(result.tierLabel == 'RESET NEEDED', 'Expected RESET NEEDED, got ${result.tierLabel}');

    print('✓ Test 4 Passed: Zero activity check-in yields 0/100 (RESET NEEDED)');
  }

  // 5. Test Legacy calculateIntegrityScore integer match
  {
    const data = CheckInCalcData(
      isoDate: '2026-07-28',
      gymAttended: 'yes',
      workoutDone: true,
      waterLitres: 2.1,
      sleepHours: 6.0,
      avoidedSugar: true,
      avoidedJunk: true,
      avoidedPorno: true,
      productivity: 4,
      mood: 4,
      studyHours: 0.0,
      leetcodeCompleted: false,
    );

    final detailed = AppCalculations.calculateIntegrityScoreDetailedFromData(data);
    final integerScore = AppCalculations.calculateIntegrityScoreFromData(data);
    assert(integerScore == detailed.totalScore, 'Legacy integer must match detailed totalScore');

    print('✓ Test 5 Passed: Backward-compatible integer score matches detailed engine score (${detailed.totalScore}/100)');
  }

  // 6. Test AppDateUtils formatting & parsing
  {
    final date = DateTime(2026, 7, 28);
    final iso = AppDateUtils.toIsoDate(date);
    assert(iso == '2026-07-28', 'Expected 2026-07-28, got $iso');

    final parsed = AppDateUtils.fromIsoDate('2026-07-28');
    assert(parsed.year == 2026 && parsed.month == 7 && parsed.day == 28, 'Parsed date mismatch');

    final todayIso = AppDateUtils.todayIso;
    assert(AppDateUtils.formatRelative(todayIso) == 'Today', 'Expected Today for current ISO date');

    final yestIso = AppDateUtils.yesterdayIso;
    assert(AppDateUtils.formatRelative(yestIso) == 'Yesterday', 'Expected Yesterday for previous ISO date');

    print('✓ Test 6 Passed: AppDateUtils ISO serialization, parsing, and relative formatting');
  }

  // 7. Test Bidirectional Progress Percentage & Remaining Kg
  {
    final lossProgress = AppCalculations.calculateProgressPercentage(
      startWeightKg: 80.0,
      currentWeightKg: 75.0,
      targetWeightKg: 70.0,
    );
    assert(lossProgress == 50.0, 'Expected 50.0% progress for weight loss, got $lossProgress');

    final gainProgress = AppCalculations.calculateProgressPercentage(
      startWeightKg: 70.0,
      currentWeightKg: 75.0,
      targetWeightKg: 80.0,
    );
    assert(gainProgress == 50.0, 'Expected 50.0% progress for weight gain, got $gainProgress');

    final remainingLoss = AppCalculations.calculateRemainingKg(
      currentWeightKg: 75.0,
      targetWeightKg: 70.0,
    );
    assert(remainingLoss == 5.0, 'Expected 5.0 kg remaining, got $remainingLoss');

    print('✓ Test 7 Passed: Bidirectional calculateProgressPercentage and calculateRemainingKg');
  }

  print('\n=== ALL 7 AUDIT TEST SUITES PASSED SUCCESSFULLY ===');
}
