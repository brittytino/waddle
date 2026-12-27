import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/services/haptic_service.dart';
import '../../settings/data/settings_repository.dart';

part 'onboarding_notifier.g.dart';

class OnboardingState {
  final int step; // 0: Profile & Weight, 1: Discipline Targets, 2: Manifesto
  final String userName;
  final double startWeightKg;
  final double targetWeightKg;
  final double heightCm;
  final String targetDateIso;
  final int dailyStepGoal;
  final double dailyWaterGoal;
  final double dailySleepGoal;
  final double studyDurationGoal;
  final String manifestoText;
  final bool isSaving;

  const OnboardingState({
    this.step = 0,
    this.userName = '',
    this.startWeightKg = 80.0,
    this.targetWeightKg = 70.0,
    this.heightCm = 175.0,
    this.targetDateIso = '2026-12-31',
    this.dailyStepGoal = 8000,
    this.dailyWaterGoal = 2.5,
    this.dailySleepGoal = 7.0,
    this.studyDurationGoal = 2.0,
    this.manifestoText = '',
    this.isSaving = false,
  });

  OnboardingState copyWith({
    int? step,
    String? userName,
    double? startWeightKg,
    double? targetWeightKg,
    double? heightCm,
    String? targetDateIso,
    int? dailyStepGoal,
    double? dailyWaterGoal,
    double? dailySleepGoal,
    double? studyDurationGoal,
    String? manifestoText,
    bool? isSaving,
  }) {
    return OnboardingState(
      step: step ?? this.step,
      userName: userName ?? this.userName,
      startWeightKg: startWeightKg ?? this.startWeightKg,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      heightCm: heightCm ?? this.heightCm,
      targetDateIso: targetDateIso ?? this.targetDateIso,
      dailyStepGoal: dailyStepGoal ?? this.dailyStepGoal,
      dailyWaterGoal: dailyWaterGoal ?? this.dailyWaterGoal,
      dailySleepGoal: dailySleepGoal ?? this.dailySleepGoal,
      studyDurationGoal: studyDurationGoal ?? this.studyDurationGoal,
      manifestoText: manifestoText ?? this.manifestoText,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

@riverpod
class OnboardingNotifier extends _$OnboardingNotifier {
  @override
  OnboardingState build() {
    return const OnboardingState();
  }

  void setStep(int step) {
    AppHaptics.lightImpact();
    state = state.copyWith(step: step);
  }

  void nextStep() {
    if (state.step < 2) {
      setStep(state.step + 1);
    }
  }

  void previousStep() {
    if (state.step > 0) {
      setStep(state.step - 1);
    }
  }

  void updateProfile({
    String? userName,
    double? startWeightKg,
    double? targetWeightKg,
    double? heightCm,
    String? targetDateIso,
  }) {
    state = state.copyWith(
      userName: userName,
      startWeightKg: startWeightKg,
      targetWeightKg: targetWeightKg,
      heightCm: heightCm,
      targetDateIso: targetDateIso,
    );
  }

  void updateGoals({
    int? dailyStepGoal,
    double? dailyWaterGoal,
    double? dailySleepGoal,
    double? studyDurationGoal,
  }) {
    state = state.copyWith(
      dailyStepGoal: dailyStepGoal,
      dailyWaterGoal: dailyWaterGoal,
      dailySleepGoal: dailySleepGoal,
      studyDurationGoal: studyDurationGoal,
    );
  }

  void updateManifesto(String text) {
    state = state.copyWith(manifestoText: text);
  }

  Future<bool> completeOnboarding() async {
    if (state.isSaving) return false;
    state = state.copyWith(isSaving: true);
    await AppHaptics.mediumImpact();

    try {
      final repo = ref.read(settingsRepositoryProvider);
      final nameToSave = state.userName.trim().isNotEmpty ? state.userName.trim() : 'Operator';
      final manifestoToSave = state.manifestoText.trim().isNotEmpty
          ? state.manifestoText.trim()
          : 'Transform from ${state.startWeightKg.toStringAsFixed(1)} kg to ${state.targetWeightKg.toStringAsFixed(1)} kg over the coming months while building discipline, consistency, and identity through daily actions.';

      await repo.updateSetting('user_name', nameToSave);
      await repo.updateSetting('start_weight_kg', state.startWeightKg.toStringAsFixed(1));
      await repo.updateSetting('target_weight_kg', state.targetWeightKg.toStringAsFixed(1));
      await repo.updateSetting('height_cm', state.heightCm.toStringAsFixed(1));
      await repo.updateSetting('target_date_iso', state.targetDateIso);
      await repo.updateSetting('daily_step_goal', state.dailyStepGoal.toString());
      await repo.updateSetting('daily_water_goal_litres', state.dailyWaterGoal.toStringAsFixed(1));
      await repo.updateSetting('daily_sleep_goal_hours', state.dailySleepGoal.toStringAsFixed(1));
      await repo.updateSetting('study_duration_goal_hours', state.studyDurationGoal.toStringAsFixed(1));
      await repo.updateSetting('manifesto_text', manifestoToSave);
      await repo.updateSetting('theme_mode', 'dark');
      await repo.updateSetting('is_amoled', 'false');
      await repo.updateSetting('morning_reminder_enabled', 'true');
      await repo.updateSetting('workout_reminder_enabled', 'true');
      await repo.updateSetting('hydration_reminder_enabled', 'true');
      await repo.updateSetting('evening_reminder_enabled', 'true');
      await repo.updateSetting('onboarding_completed', 'true');

      await AppHaptics.successPattern();
      state = state.copyWith(isSaving: false);
      return true;
    } catch (e) {
      state = state.copyWith(isSaving: false);
      return false;
    }
  }
}
