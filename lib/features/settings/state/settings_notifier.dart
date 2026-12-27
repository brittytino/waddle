import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_providers.dart';
import '../../dashboard/state/dashboard_notifier.dart';
import '../../progress/state/progress_notifier.dart';
import '../data/settings_repository.dart';

part 'settings_notifier.g.dart';

class SettingsScreenState {
  final Map<String, String> values;
  final bool isBackingUp;
  final String? backupMessage;

  const SettingsScreenState({
    required this.values,
    this.isBackingUp = false,
    this.backupMessage,
  });

  ThemeMode get themeMode {
    final mode = values['theme_mode'] ?? 'dark';
    if (mode == 'light') return ThemeMode.light;
    if (mode == 'system') return ThemeMode.system;
    return ThemeMode.dark;
  }

  bool get isAmoled => (values['theme_mode'] ?? 'dark') == 'amoled';

  String get manifestoText =>
      values['manifesto_text'] ??
      'I am doing this to become healthier, build unbreakable confidence, and become the person who never quits.';

  bool get hapticsEnabled => (values['haptics_enabled'] ?? 'true') == 'true';

  String get userName => values['user_name'] ?? 'User';
  double get heightCm => double.tryParse(values['height_cm'] ?? '175.0') ?? 175.0;
  double get startWeightKg => double.tryParse(values['start_weight_kg'] ?? '80.0') ?? 80.0;
  double get targetWeightKg => double.tryParse(values['target_weight_kg'] ?? '70.0') ?? 70.0;
  String get targetDateIso => values['target_date_iso'] ?? '2026-12-31';

  bool get onboardingCompleted => (values['onboarding_completed'] ?? 'false') == 'true';
  String get challengeStartDate => values['challenge_start_date'] ?? '2026-07-26';
  String get workoutCategories =>
      values['workout_categories'] ??
      'Push Day, Pull Day, Leg Day, Full Body, Cardio, Heavy Cardio, Emergency Rest';
  double get dailyWaterGoalLitres => double.tryParse(values['daily_water_goal_litres'] ?? '2.5') ?? 2.5;
  double get dailySleepGoalHours => double.tryParse(values['daily_sleep_goal_hours'] ?? '7.0') ?? 7.0;
  int get dailyStepGoal => int.tryParse(values['daily_step_goal'] ?? '8000') ?? 8000;
  double get studyDurationGoalHours => double.tryParse(values['study_duration_goal_hours'] ?? '2.0') ?? 2.0;
  bool get notificationsEnabled => (values['notifications_enabled'] ?? 'true') == 'true';
  bool get morningReminderEnabled => (values['morning_reminder_enabled'] ?? 'true') == 'true';
  bool get workoutReminderEnabled => (values['workout_reminder_enabled'] ?? 'true') == 'true';
  bool get hydrationReminderEnabled => (values['hydration_reminder_enabled'] ?? 'true') == 'true';
  bool get eveningReminderEnabled => (values['evening_reminder_enabled'] ?? 'true') == 'true';
  String get morningReminderTime => values['morning_reminder_time'] ?? '08:00';
  String get workoutReminderTime => values['workout_reminder_time'] ?? '17:00';
  String get hydrationReminderTime => values['hydration_reminder_time'] ?? '14:00';
  String get eveningReminderTime => values['evening_reminder_time'] ?? '21:00';

  SettingsScreenState copyWith({
    Map<String, String>? values,
    bool? isBackingUp,
    String? backupMessage,
  }) {
    return SettingsScreenState(
      values: values ?? this.values,
      isBackingUp: isBackingUp ?? this.isBackingUp,
      backupMessage: backupMessage ?? this.backupMessage,
    );
  }
}

@riverpod
class SettingsNotifier extends _$SettingsNotifier {
  @override
  Future<SettingsScreenState> build() async {
    final all = await ref.watch(watchAllSettingsProvider.future);
    return SettingsScreenState(values: all);
  }

  Future<void> updateSetting(String key, String value) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.updateSetting(key, value);
    ref.invalidate(dashboardProvider);
    ref.invalidate(progressProvider);
    ref.invalidateSelf();
  }

  Future<void> setThemeMode(String mode) async {
    await updateSetting('theme_mode', mode);
  }

  Future<void> setHapticsEnabled(bool enabled) async {
    await updateSetting('haptics_enabled', enabled ? 'true' : 'false');
  }

  Future<String> exportLocalBackupJson() async {
    state = AsyncValue.data(state.requireValue.copyWith(isBackingUp: true, backupMessage: 'Exporting database...'));
    try {
      final db = ref.read(appDatabaseProvider);
      final allCheckIns = await db.getAllCheckIns();
      final list = allCheckIns.map((c) => {
            'date': c.date,
            'weightKg': c.weightKg,
            'gymAttended': c.gymAttended,
            'workoutType': c.workoutType,
            'cardioDone': c.cardioDone,
            'stepCount': c.stepCount,
            'workoutDone': c.workoutDone,
            'avoidedSugar': c.avoidedSugar,
            'avoidedJunk': c.avoidedJunk,
            'avoidedBiryaniFastFood': c.avoidedBiryaniFastFood,
            'avoidedPorno': c.avoidedPorno,
            'noInstagram': c.noInstagram,
            'noReelsShorts': c.noReelsShorts,
            'noDoomScrolling': c.noDoomScrolling,
            'studyHours': c.studyHours,
            'ddiaMins': c.ddiaMins,
            'leetcodeCompleted': c.leetcodeCompleted,
            'integrityScore': c.integrityScore,
            'productivity': c.productivity,
            'waterLitres': c.waterLitres,
            'sleepHours': c.sleepHours,
            'mood': c.mood,
            'notes': c.notes,
          }).toList();

      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/project70_backup.json');
      await file.writeAsString(jsonEncode(list));

      state = AsyncValue.data(state.requireValue.copyWith(
        isBackingUp: false,
        backupMessage: 'Backup saved to ${file.path}',
      ));
      return file.path;
    } catch (e) {
      state = AsyncValue.data(state.requireValue.copyWith(
        isBackingUp: false,
        backupMessage: 'Backup export error: $e',
      ));
      return '';
    }
  }
}
