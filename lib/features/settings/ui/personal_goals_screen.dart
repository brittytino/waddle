import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/calculations.dart';
import '../../../../core/utils/date_utils.dart';
import '../state/settings_notifier.dart';

class PersonalGoalsScreen extends ConsumerStatefulWidget {
  const PersonalGoalsScreen({super.key});

  @override
  ConsumerState<PersonalGoalsScreen> createState() => _PersonalGoalsScreenState();
}

class _PersonalGoalsScreenState extends ConsumerState<PersonalGoalsScreen> {
  double _startKg = 80.0;
  double _targetKg = 70.0;
  double _heightCm = 175.0;
  String _targetDateIso = '2026-12-31';
  int _stepGoal = 8000;
  double _waterGoal = 2.5;
  double _sleepGoal = 7.0;
  double _studyGoal = 2.0;
  bool _initialized = false;

  void _syncWithState(Map<String, String> values) {
    if (_initialized) return;
    _startKg = double.tryParse(values['start_weight_kg'] ?? '80.0') ?? 80.0;
    _targetKg = double.tryParse(values['target_weight_kg'] ?? '70.0') ?? 70.0;
    _heightCm = double.tryParse(values['height_cm'] ?? '175.0') ?? 175.0;
    _targetDateIso = values['target_date_iso'] ?? '2026-12-31';
    _stepGoal = int.tryParse(values['daily_step_goal'] ?? '8000') ?? 8000;
    _waterGoal = double.tryParse(values['daily_water_goal_litres'] ?? '2.5') ?? 2.5;
    _sleepGoal = double.tryParse(values['daily_sleep_goal_hours'] ?? '7.0') ?? 7.0;
    _studyGoal = double.tryParse(values['study_duration_goal_hours'] ?? '2.0') ?? 2.0;
    _initialized = true;
  }

  Future<void> _pickTargetDate(BuildContext context, SettingsNotifier notifier) async {
    AppHaptics.lightImpact();
    final initial = DateTime.tryParse(_targetDateIso) ?? DateTime(2026, 9, 18);
    final selected = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now(),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.accent,
              onPrimary: Colors.black,
              surface: AppColors.surface,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (selected != null) {
      final iso = AppDateUtils.toIsoDate(selected);
      setState(() => _targetDateIso = iso);
      AppHaptics.mediumImpact();
    }
  }

  Future<void> _saveAll(SettingsNotifier notifier) async {
    AppHaptics.mediumImpact();
    await notifier.updateSetting('start_weight_kg', _startKg.toStringAsFixed(1));
    await notifier.updateSetting('target_weight_kg', _targetKg.toStringAsFixed(1));
    await notifier.updateSetting('height_cm', _heightCm.toStringAsFixed(1));
    await notifier.updateSetting('target_date_iso', _targetDateIso);
    await notifier.updateSetting('daily_step_goal', _stepGoal.toString());
    await notifier.updateSetting('daily_water_goal_litres', _waterGoal.toStringAsFixed(1));
    await notifier.updateSetting('daily_sleep_goal_hours', _sleepGoal.toStringAsFixed(1));
    await notifier.updateSetting('study_duration_goal_hours', _studyGoal.toStringAsFixed(1));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Goal & Body Metrics saved successfully!',
            style: TextStyle(fontFamily: 'Outfit', color: Colors.black, fontWeight: FontWeight.w600),
          ),
          backgroundColor: AppColors.accent,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final stateAsync = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Personal Goals & Body Metrics',
              style: TextStyle(fontFamily: 'Outfit', fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
            ),
            Text(
              'Update your goals. Track your transformation.',
              style: TextStyle(fontFamily: 'Inter', fontSize: 12, color: AppColors.getTextSecondary(context)),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: ElevatedButton.icon(
              onPressed: () => _saveAll(notifier),
              icon: const Icon(Icons.check_rounded, size: 16, color: Colors.black),
              label: Text('Save Changes', style: TextStyle(fontFamily: 'Outfit', fontWeight: FontWeight.w600, fontSize: 12, color: Colors.black)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
            ),
          ),
        ],
      ),
      body: stateAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.accent)),
        error: (e, st) => Center(child: Text('Error loading goals: $e')),
        data: (state) {
          _syncWithState(state.values);

          final targetLossKg = (_startKg - _targetKg).clamp(0.0, 50.0);
          final bmi = AppCalculations.calculateBmi(_startKg, _heightCm);
          final daysRemaining = AppDateUtils.differenceInDays(AppDateUtils.todayIso, _targetDateIso).abs();

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            physics: const BouncingScrollPhysics(),
            children: [
              // 1. MISSION METRICS SUMMARY CARD WITH MASCOT PNG
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.accent.withOpacity(0.4), width: 1.2),
                ),
                child: Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(color: AppColors.accentMuted, shape: BoxShape.circle),
                              child: const Icon(Icons.track_changes_rounded, color: AppColors.accent, size: 20),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'MISSION METRICS SUMMARY',
                                  style: TextStyle(fontFamily: 'Outfit', fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.accent, letterSpacing: 1),
                                ),
                                Text(
                                  'Small steps. Big transformation.',
                                  style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: AppColors.getTextSecondary(context)),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        // 3 Metric Cards Row
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(color: AppColors.getSurface(context), borderRadius: BorderRadius.circular(16)),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.local_fire_department_rounded, size: 14, color: AppColors.accent),
                                        const SizedBox(width: 4),
                                        Text('Target Loss', style: TextStyle(fontFamily: 'Inter', fontSize: 10, color: AppColors.getTextSecondary(context))),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text('${targetLossKg.toStringAsFixed(1)} kg', style: TextStyle(fontFamily: 'Outfit', fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
                                    const SizedBox(height: 2),
                                    Text('${_startKg.toStringAsFixed(1)} → ${_targetKg.toStringAsFixed(1)} kg', style: TextStyle(fontFamily: 'Inter', fontSize: 9, color: AppColors.getTextSecondary(context))),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(color: AppColors.getSurface(context), borderRadius: BorderRadius.circular(16)),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.favorite_border_rounded, size: 14, color: AppColors.accent),
                                        const SizedBox(width: 4),
                                        Text('Estimated BMI', style: TextStyle(fontFamily: 'Inter', fontSize: 10, color: AppColors.getTextSecondary(context))),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(bmi.toStringAsFixed(1), style: TextStyle(fontFamily: 'Outfit', fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
                                    const SizedBox(height: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(color: const Color(0xFF1B3D2B), borderRadius: BorderRadius.circular(6)),
                                      child: Text('Overweight', style: TextStyle(fontFamily: 'Outfit', fontSize: 9, fontWeight: FontWeight.w600, color: AppColors.success)),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(color: AppColors.getSurface(context), borderRadius: BorderRadius.circular(16)),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.calendar_today_rounded, size: 14, color: AppColors.accent),
                                        const SizedBox(width: 4),
                                        Text('Days Remaining', style: TextStyle(fontFamily: 'Inter', fontSize: 10, color: AppColors.getTextSecondary(context))),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    RichText(
                                      text: TextSpan(
                                        style: TextStyle(fontFamily: 'Outfit', fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
                                        children: [
                                          TextSpan(text: '$daysRemaining ', style: const TextStyle(color: AppColors.accent)),
                                          const TextSpan(text: 'Days', style: TextStyle(fontSize: 12, color: Colors.white)),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text('Target: ${AppDateUtils.formatFriendly(_targetDateIso)}', style: TextStyle(fontFamily: 'Inter', fontSize: 9, color: AppColors.getTextSecondary(context))),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Healthy BMI Range indicator bar
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Healthy BMI Range (${_heightCm.toStringAsFixed(0)} cm)', style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: AppColors.getTextSecondary(context))),
                            Text('52.8 – 71.1 kg', style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: 0.65,
                            minHeight: 8,
                            backgroundColor: AppColors.getSurfaceElevated(context),
                            color: AppColors.accent,
                          ),
                        ),
                      ],
                    ),

                    // Mascot PNG Waving Aura on top right
                    Positioned(
                      top: 0,
                      right: 0,
                      width: 56,
                      height: 56,
                      child: ClipOval(
                        child: Image.asset('logo.png', width: 56, height: 56, fit: BoxFit.cover),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 2. EDIT TARGET PARAMETERS SECTION
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.edit_outlined, color: AppColors.accent, size: 16),
                      const SizedBox(width: 6),
                      Text('EDIT TARGET PARAMETERS', style: TextStyle(fontFamily: 'Outfit', fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.accent, letterSpacing: 1)),
                    ],
                  ),
                  Text('Info: Changes apply instantly', style: TextStyle(fontFamily: 'Inter', fontSize: 10, color: AppColors.getTextSecondary(context))),
                ],
              ),
              const SizedBox(height: 12),

              // Parameter 1: Starting Weight
              _buildSliderCard(
                icon: Icons.unarchive_outlined,
                title: 'Starting Weight',
                subtitle: 'Your weight when journey began',
                valueStr: '${_startKg.toStringAsFixed(1)} kg',
                val: _startKg,
                min: 60.0,
                max: 110.0,
                minLabel: '60 kg',
                maxLabel: '110 kg',
                onChanged: (v) => setState(() => _startKg = (v * 10).roundToDouble() / 10),
              ),
              const SizedBox(height: 12),

              // Parameter 2: Target Goal Weight
              _buildSliderCard(
                icon: Icons.emoji_events_outlined,
                title: 'Target Goal Weight',
                subtitle: 'Your mission target weight',
                valueStr: '${_targetKg.toStringAsFixed(1)} kg',
                val: _targetKg,
                min: 50.0,
                max: 95.0,
                minLabel: '50 kg',
                maxLabel: '95 kg',
                onChanged: (v) => setState(() => _targetKg = (v * 10).roundToDouble() / 10),
              ),
              const SizedBox(height: 12),

              // Parameter 3: Height
              _buildSliderCard(
                icon: Icons.accessibility_new_rounded,
                title: 'Height',
                subtitle: 'Used for BMI & health calculations',
                valueStr: '${_heightCm.toStringAsFixed(0)} cm',
                val: _heightCm,
                min: 140.0,
                max: 205.0,
                minLabel: '140 cm',
                maxLabel: '205 cm',
                onChanged: (v) => setState(() => _heightCm = v.roundToDouble()),
              ),
              const SizedBox(height: 12),

              // Parameter 4: Target Completion Date Picker & Tip
              Container(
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
                          decoration: const BoxDecoration(color: AppColors.accentMuted, shape: BoxShape.circle),
                          child: const Icon(Icons.calendar_today_rounded, color: AppColors.accent, size: 16),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Target Completion Date', style: TextStyle(fontFamily: 'Outfit', fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
                            Text('Your goal deadline', style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: AppColors.getTextSecondary(context))),
                          ],
                        ),
                        const Spacer(),
                        Text(AppDateUtils.formatFriendly(_targetDateIso), style: TextStyle(fontFamily: 'Outfit', fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.accent)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => _pickTargetDate(context, notifier),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(color: AppColors.getSurface(context), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.getBorder(context))),
                              child: Row(
                                children: [
                                  const Icon(Icons.calendar_month_rounded, color: AppColors.accent, size: 20),
                                  const SizedBox(width: 10),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Target Date', style: TextStyle(fontFamily: 'Inter', fontSize: 9, color: AppColors.getTextSecondary(context))),
                                      Text(AppDateUtils.formatFriendly(_targetDateIso), style: TextStyle(fontFamily: 'Outfit', fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: AppColors.habitActiveBg, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.accent.withOpacity(0.3))),
                            child: Row(
                              children: [
                                const Icon(Icons.local_fire_department_rounded, color: AppColors.accent, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text('Stay consistent.\nYour future self will thank you!', style: TextStyle(fontFamily: 'Inter', fontSize: 10, color: AppColors.accent, height: 1.2)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Habit & Discipline Targets Section
              Row(
                children: [
                  const Icon(LucideIcons.target, color: AppColors.accent, size: 16),
                  const SizedBox(width: 6),
                  Text('HABIT & DISCIPLINE TARGETS', style: TextStyle(fontFamily: 'Outfit', fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.accent, letterSpacing: 1)),
                ],
              ),
              const SizedBox(height: 10),
              _buildSliderCard(
                icon: Icons.directions_walk_rounded,
                title: 'Daily Step Goal',
                subtitle: 'Steps per day',
                valueStr: '$_stepGoal steps',
                val: _stepGoal.toDouble(),
                min: 3000,
                max: 20000,
                minLabel: '3k',
                maxLabel: '20k',
                onChanged: (val) => setState(() => _stepGoal = (val / 500).round() * 500),
              ),
              const SizedBox(height: 12),
              _buildSliderCard(
                icon: Icons.water_drop_rounded,
                title: 'Daily Hydration Goal',
                subtitle: 'Water intake target',
                valueStr: '${_waterGoal.toStringAsFixed(1)} L',
                val: _waterGoal,
                min: 1.0,
                max: 5.0,
                minLabel: '1.0L',
                maxLabel: '5.0L',
                onChanged: (val) => setState(() => _waterGoal = (val * 2).round() / 2),
              ),
              const SizedBox(height: 12),
              _buildSliderCard(
                icon: Icons.bedtime_rounded,
                title: 'Daily Sleep Goal',
                subtitle: 'Rest and recovery target',
                valueStr: '${_sleepGoal.toStringAsFixed(1)} h',
                val: _sleepGoal,
                min: 5.0,
                max: 10.0,
                minLabel: '5.0h',
                maxLabel: '10.0h',
                onChanged: (val) => setState(() => _sleepGoal = (val * 2).round() / 2),
              ),
              const SizedBox(height: 12),
              _buildSliderCard(
                icon: LucideIcons.bookOpen,
                title: 'Daily Study / Skill Goal',
                subtitle: 'Deep focus duration',
                valueStr: '${_studyGoal.toStringAsFixed(1)} h',
                val: _studyGoal,
                min: 0.5,
                max: 6.0,
                minLabel: '0.5h',
                maxLabel: '6.0h',
                onChanged: (val) => setState(() => _studyGoal = (val * 2).round() / 2),
              ),
              const SizedBox(height: 16),

              // Quick Presets Row
              Text('QUICK PRESETS', style: TextStyle(fontFamily: 'Outfit', fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.getTextSecondary(context), letterSpacing: 1)),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildPresetChip('-5 kg', () => setState(() => _targetKg = (_startKg - 5).clamp(50, 100))),
                  const SizedBox(width: 8),
                  _buildPresetChip('-10 kg', () => setState(() => _targetKg = (_startKg - 10).clamp(50, 100))),
                  const SizedBox(width: 8),
                  _buildPresetChip('-12 kg (Goal) ✓', () => setState(() => _targetKg = 70.0), selected: true),
                  const SizedBox(width: 8),
                  _buildPresetChip('+ Custom', () {}),
                ],
              ),
              const SizedBox(height: 20),

              // Giant Save Changes Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _saveAll(notifier),
                  icon: const Icon(Icons.archive_outlined, color: Colors.black, size: 20),
                  label: Text('Save Changes', style: TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.w900, color: Colors.black)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // 3. WEIGHT PROGRESS PREVIEW CARD
              Row(
                children: [
                  const Icon(Icons.show_chart_rounded, color: AppColors.accent, size: 16),
                  const SizedBox(width: 6),
                  Text('WEIGHT PROGRESS PREVIEW', style: TextStyle(fontFamily: 'Outfit', fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.accent, letterSpacing: 1)),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.getBorder(context)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Start', style: TextStyle(fontFamily: 'Inter', fontSize: 10, color: AppColors.getTextSecondary(context))),
                            Text('${_startKg.toStringAsFixed(1)} kg', style: TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('Goal', style: TextStyle(fontFamily: 'Inter', fontSize: 10, color: AppColors.getTextSecondary(context))),
                            Text('${_targetKg.toStringAsFixed(1)} kg', style: TextStyle(fontFamily: 'Outfit', fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Sloped progress visual
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        CustomPaint(
                          size: const Size(double.infinity, 40),
                          painter: _WeightSlopePainter(),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.habitActiveBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.accent, width: 1)),
                          child: Text('${targetLossKg.toStringAsFixed(1)} kg to go', style: TextStyle(fontFamily: 'Outfit', fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.accent)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Today', style: TextStyle(fontFamily: 'Inter', fontSize: 10, color: AppColors.getTextSecondary(context))),
                        Text(AppDateUtils.formatFriendly(_targetDateIso), style: TextStyle(fontFamily: 'Inter', fontSize: 10, color: AppColors.getTextSecondary(context))),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 4. MASCOT MOTIVATIONAL CARD
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.getBorder(context)),
                ),
                child: Row(
                  children: [
                    ClipOval(
                      child: Image.asset('logo.png', width: 48, height: 48, fit: BoxFit.cover),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Stay focused, ${stateAsync.asData?.value.userName ?? 'Operator'}! 🔥', style: TextStyle(fontFamily: 'Outfit', fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
                          Text('Small daily actions lead to massive transformation.', style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: AppColors.getTextSecondary(context))),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(color: AppColors.getSurface(context), borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        children: [
                          Text('Keep it up!', style: TextStyle(fontFamily: 'Outfit', fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.accent)),
                          Text('Discipline • Consistency', style: TextStyle(fontFamily: 'Inter', fontSize: 8, color: AppColors.getTextSecondary(context))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 5. BOTTOM SECURITY FOOTER
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.getBackground(context), borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.accent.withOpacity(0.3))),
                child: Row(
                  children: [
                    const Icon(Icons.shield_outlined, color: AppColors.accent, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text('All changes are saved locally and will instantly update your progress, analytics, and insights.', style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: AppColors.getTextSecondary(context))),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          );
        },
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
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: AppColors.accentMuted, shape: BoxShape.circle),
                child: Icon(icon, color: AppColors.accent, size: 16),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontFamily: 'Outfit', fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
                  Text(subtitle, style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: AppColors.getTextSecondary(context))),
                ],
              ),
              const Spacer(),
              Text(valueStr, style: TextStyle(fontFamily: 'Outfit', fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.accent)),
            ],
          ),
          const SizedBox(height: 10),
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 4,
              activeTrackColor: AppColors.accent,
              inactiveTrackColor: AppColors.getBorder(context),
              thumbColor: AppColors.accent,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            ),
            child: Slider(
              value: val.clamp(min, max),
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(minLabel, style: TextStyle(fontFamily: 'Inter', fontSize: 10, color: AppColors.getTextSecondary(context))),
              Text(maxLabel, style: TextStyle(fontFamily: 'Inter', fontSize: 10, color: AppColors.getTextSecondary(context))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPresetChip(String label, VoidCallback onTap, {bool selected = false}) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.accent : AppColors.getSurface(context),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? AppColors.accent : AppColors.getBorder(context)),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(fontFamily: 'Outfit', fontSize: 11,
                fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
                color: selected ? Colors.black : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WeightSlopePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = AppColors.accent
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()..color = AppColors.accent;

    final startPoint = Offset(10, 10);
    final endPoint = Offset(size.width - 10, size.height - 10);

    canvas.drawLine(startPoint, endPoint, linePaint);
    canvas.drawCircle(startPoint, 5, dotPaint);
    canvas.drawCircle(endPoint, 5, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
