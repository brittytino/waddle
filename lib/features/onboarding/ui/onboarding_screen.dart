import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/services/haptic_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../state/onboarding_notifier.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late TextEditingController _nameController;
  late TextEditingController _manifestoController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _manifestoController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _manifestoController.dispose();
    super.dispose();
  }

  Widget _buildStepIndicator(int currentStep) {
    return Row(
      children: [
        _buildStepPill(0, '1. Identity', currentStep),
        const SizedBox(width: 8),
        _buildStepPill(1, '2. Targets', currentStep),
        const SizedBox(width: 8),
        _buildStepPill(2, '3. Manifesto', currentStep),
      ],
    );
  }

  Widget _buildStepPill(int stepIndex, String label, int currentStep) {
    final isSelected = currentStep == stepIndex;
    final isCompleted = currentStep > stepIndex;

    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.accent.withOpacity(0.2)
              : isCompleted
                  ? AppColors.surface
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.accent
                : isCompleted
                    ? AppColors.accent.withOpacity(0.5)
                    : AppColors.getBorder(context),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(fontFamily: 'Inter', fontSize: 11,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w600,
              color: isSelected
                  ? AppColors.accent
                  : isCompleted
                      ? Colors.white
                      : AppColors.getTextSecondary(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSliderCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String valueStr,
    required double val,
    required double min,
    required double max,
    required String minLabel,
    required String maxLabel,
    required ValueChanged<double> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.getBorder(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppColors.accentMuted,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.accent, size: 16),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontFamily: 'Outfit', fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                      color: AppColors.getTextSecondary(context),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                valueStr,
                style: TextStyle(fontFamily: 'Outfit', fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: AppColors.accent,
              inactiveTrackColor: AppColors.chartGrid,
              thumbColor: AppColors.accent,
              overlayColor: AppColors.accent.withOpacity(0.15),
              trackHeight: 6,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            ),
            child: Slider(
              value: val.clamp(min, max),
              min: min,
              max: max,
              onChanged: (newVal) {
                AppHaptics.selectionClick();
                onChanged(newVal);
              },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                minLabel,
                style: TextStyle(fontFamily: 'Inter', fontSize: 10, color: AppColors.textTertiary),
              ),
              Text(
                maxLabel,
                style: TextStyle(fontFamily: 'Inter', fontSize: 10, color: AppColors.textTertiary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStep0(OnboardingState state, OnboardingNotifier notifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'INITIALIZE OPERATOR IDENTITY',
          style: TextStyle(fontFamily: 'Outfit', fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Your personal operating system requires baseline metrics to track your transformation.',
          style: TextStyle(fontFamily: 'Inter', fontSize: 13,
            color: AppColors.getTextSecondary(context),
            height: 1.4,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'OPERATOR NAME',
          style: TextStyle(fontFamily: 'Inter', fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.0,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _nameController,
          onChanged: (val) => notifier.updateProfile(userName: val),
          style: TextStyle(fontFamily: 'Inter', fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
          decoration: InputDecoration(
            hintText: 'Enter your name or alias',
            hintStyle: TextStyle(fontFamily: 'Inter', color: AppColors.getTextSecondary(context)),
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.surfaceBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: AppColors.surfaceBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.accent, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          ),
        ),
        const SizedBox(height: 24),
        _buildSliderCard(
          icon: Icons.monitor_weight_outlined,
          title: 'Current Weight',
          subtitle: 'Starting weight in kg',
          valueStr: '${state.startWeightKg.toStringAsFixed(1)} kg',
          val: state.startWeightKg,
          min: 40.0,
          max: 160.0,
          minLabel: '40 kg',
          maxLabel: '160 kg',
          onChanged: (val) => notifier.updateProfile(startWeightKg: (val * 2).round() / 2),
        ),
        const SizedBox(height: 12),
        _buildSliderCard(
          icon: Icons.flag_rounded,
          title: 'Goal Weight',
          subtitle: 'Target weight in kg',
          valueStr: '${state.targetWeightKg.toStringAsFixed(1)} kg',
          val: state.targetWeightKg,
          min: 40.0,
          max: 160.0,
          minLabel: '40 kg',
          maxLabel: '160 kg',
          onChanged: (val) => notifier.updateProfile(targetWeightKg: (val * 2).round() / 2),
        ),
        const SizedBox(height: 12),
        _buildSliderCard(
          icon: Icons.height_rounded,
          title: 'Height',
          subtitle: 'Height in cm',
          valueStr: '${state.heightCm.toStringAsFixed(0)} cm',
          val: state.heightCm,
          min: 130.0,
          max: 220.0,
          minLabel: '130 cm',
          maxLabel: '220 cm',
          onChanged: (val) => notifier.updateProfile(heightCm: val.roundToDouble()),
        ),
      ],
    );
  }

  Widget _buildStep1(OnboardingState state, OnboardingNotifier notifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'HABIT & DISCIPLINE STANDARDS',
          style: TextStyle(fontFamily: 'Outfit', fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Project 70 measures daily consistency. Define your daily targets for movement, hydration, sleep, and focus.',
          style: TextStyle(fontFamily: 'Inter', fontSize: 13,
            color: AppColors.getTextSecondary(context),
            height: 1.4,
          ),
        ),
        const SizedBox(height: 24),
        _buildSliderCard(
          icon: Icons.directions_walk_rounded,
          title: 'Daily Step Goal',
          subtitle: 'Steps per day',
          valueStr: '${state.dailyStepGoal} steps',
          val: state.dailyStepGoal.toDouble(),
          min: 3000,
          max: 20000,
          minLabel: '3k',
          maxLabel: '20k',
          onChanged: (val) => notifier.updateGoals(dailyStepGoal: (val / 500).round() * 500),
        ),
        const SizedBox(height: 12),
        _buildSliderCard(
          icon: Icons.water_drop_rounded,
          title: 'Hydration Target',
          subtitle: 'Daily water intake',
          valueStr: '${state.dailyWaterGoal.toStringAsFixed(1)} L',
          val: state.dailyWaterGoal,
          min: 1.0,
          max: 5.0,
          minLabel: '1.0L',
          maxLabel: '5.0L',
          onChanged: (val) => notifier.updateGoals(dailyWaterGoal: (val * 2).round() / 2),
        ),
        const SizedBox(height: 12),
        _buildSliderCard(
          icon: Icons.bedtime_rounded,
          title: 'Sleep Target',
          subtitle: 'Rest and recovery duration',
          valueStr: '${state.dailySleepGoal.toStringAsFixed(1)} h',
          val: state.dailySleepGoal,
          min: 5.0,
          max: 10.0,
          minLabel: '5.0h',
          maxLabel: '10.0h',
          onChanged: (val) => notifier.updateGoals(dailySleepGoal: (val * 2).round() / 2),
        ),
        const SizedBox(height: 12),
        _buildSliderCard(
          icon: LucideIcons.bookOpen,
          title: 'Study / Deep Focus Target',
          subtitle: 'Focused effort per day',
          valueStr: '${state.studyDurationGoal.toStringAsFixed(1)} h',
          val: state.studyDurationGoal,
          min: 0.5,
          max: 6.0,
          minLabel: '0.5h',
          maxLabel: '6.0h',
          onChanged: (val) => notifier.updateGoals(studyDurationGoal: (val * 2).round() / 2),
        ),
      ],
    );
  }

  Widget _buildStep2(OnboardingState state, OnboardingNotifier notifier) {
    final diff = (state.startWeightKg - state.targetWeightKg).toStringAsFixed(1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'THE TRANSFORMATION MANIFESTO',
          style: TextStyle(fontFamily: 'Outfit', fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Why are you embarking on this transformation? Write your personal promise. This will be displayed on your profile.',
          style: TextStyle(fontFamily: 'Inter', fontSize: 13,
            color: AppColors.getTextSecondary(context),
            height: 1.4,
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.getBorder(context)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(LucideIcons.quote, color: AppColors.accent, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Core Identity Promise',
                    style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _manifestoController,
                maxLines: 5,
                onChanged: (val) => notifier.updateManifesto(val),
                style: TextStyle(fontFamily: 'Inter', fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  height: 1.5,
                ),
                decoration: InputDecoration(
                  hintText: 'I am transforming from ${state.startWeightKg.toStringAsFixed(1)} kg to ${state.targetWeightKg.toStringAsFixed(1)} kg because...',
                  hintStyle: TextStyle(fontFamily: 'Inter', color: AppColors.getTextSecondary(context)),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.getSurface(context),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.accent.withOpacity(0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.verified_outlined, color: AppColors.accent, size: 26),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Target: -$diff kg Transformation',
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '100% deterministic intelligence. No excuses.',
                      style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                        color: AppColors.getTextSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingProvider);
    final notifier = ref.read(onboardingProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header bar
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
              child: _buildStepIndicator(state.step),
            ),
            Divider(color: AppColors.chartGrid, height: 1),
            // Main scrollable content
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  if (state.step == 0) _buildStep0(state, notifier),
                  if (state.step == 1) _buildStep1(state, notifier),
                  if (state.step == 2) _buildStep2(state, notifier),
                ],
              ),
            ),
            // Bottom Action Bar
            Container(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.chartGrid)),
              ),
              child: Row(
                children: [
                  if (state.step > 0)
                    Expanded(
                      flex: 1,
                      child: OutlinedButton(
                        onPressed: () => notifier.previousStep(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: BorderSide(color: AppColors.surfaceBorder),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          'Back',
                          style: TextStyle(fontFamily: 'Inter', fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  if (state.step > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: state.isSaving
                          ? null
                          : () async {
                              if (state.step < 2) {
                                notifier.nextStep();
                              } else {
                                final success = await notifier.completeOnboarding();
                                if (success && context.mounted) {
                                  context.go('/dashboard');
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: state.isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.black,
                              ),
                            )
                          : Text(
                              state.step < 2 ? 'Continue' : 'Initialize System 🚀',
                              style: TextStyle(fontFamily: 'Outfit', fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
