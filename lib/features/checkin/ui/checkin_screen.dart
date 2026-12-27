import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_utils.dart';
import '../state/checkin_notifier.dart';
import 'widgets/weight_input_wheel.dart';
import 'widgets/habit_toggle_row.dart';
import 'widgets/slider_metric.dart';
import 'widgets/notes_input.dart';
import 'widgets/integrity_score_breakdown_modal.dart';

class CheckinScreen extends ConsumerStatefulWidget {
  final String dateIso;

  const CheckinScreen({super.key, required this.dateIso});

  @override
  ConsumerState<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends ConsumerState<CheckinScreen> {
  late final TextEditingController _notesController;
  late final TextEditingController _stepsController;

  final List<String> _workoutOptions = [
    'Push Day',
    'Pull Day',
    'Leg Day',
    'Full Body',
    'Heavy Cardio',
    'Emergency Rest',
  ];

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController();
    _stepsController = TextEditingController(text: '8000');
  }

  @override
  void dispose() {
    _notesController.dispose();
    _stepsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(checkinProvider(widget.dateIso));
    final notifier = ref.read(checkinProvider(widget.dateIso).notifier);

    if (formState.isLoaded &&
        formState.notes != null &&
        _notesController.text != formState.notes) {
      _notesController.text = formState.notes!;
    }

    final displayDate = widget.dateIso.isEmpty
        ? AppDateUtils.formatRelative(AppDateUtils.todayIso)
        : AppDateUtils.formatRelative(widget.dateIso);

    final bottomPadding = MediaQuery.of(context).viewInsets.bottom + 48;

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white),
          onPressed: () => context.pop(),
          tooltip: 'Close',
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$displayDate Check-in',
              style: TextStyle(fontFamily: 'Outfit', fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            Text(
              'Identity & Daily Audit Trail',
              style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                color: AppColors.getTextSecondary(context),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: ElevatedButton.icon(
              onPressed: formState.isSaving
                  ? null
                  : () async {
                      notifier.setNotes(_notesController.text.trim());
                      notifier.setStepCount(int.tryParse(_stepsController.text) ?? 8000);
                      final success = await notifier.save();
                      if (success && context.mounted) {
                        AppHaptics.successPattern();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                const Text('🔥', style: TextStyle(fontSize: 18)),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Check-in saved! Keep becoming the person who never quits.',
                                    style: const TextStyle(fontFamily: 'Inter', color: Colors.white, fontWeight: FontWeight.w500),
                                  ),
                                ),
                              ],
                            ),
                            backgroundColor: AppColors.accent,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            duration: const Duration(seconds: 3),
                          ),
                        );
                        context.pop();
                      } else if (!success && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Failed to save check-in. Please try again.',
                              style: TextStyle(fontFamily: 'Outfit', color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            backgroundColor: AppColors.error,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            duration: const Duration(seconds: 3),
                          ),
                        );
                      }
                    },
              icon: formState.isSaving
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                    )
                  : const Icon(Icons.check_rounded, size: 16, color: Colors.white),
              label: Text(
                formState.isSaving ? 'Saving...' : 'Save',
                style: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 13, color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
            ),
          ),
        ],
      ),
      body: !formState.isLoaded
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            )
          : ListView(
              padding: EdgeInsets.only(left: 20, right: 20, top: 16, bottom: bottomPadding),
              physics: const BouncingScrollPhysics(),
              children: [
                // 0. Live Integrity Score & Decision Journal Card
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.accent.withOpacity(0.2), width: 0.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () => IntegrityScoreBreakdownModal.show(context, formState.toCalcData()),
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: const BoxDecoration(color: AppColors.accentMuted, shape: BoxShape.circle),
                                        child: const Icon(Icons.shield_outlined, color: AppColors.accent, size: 18),
                                      ),
                                      const SizedBox(width: 10),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                'TODAY\'S INTEGRITY SCORE',
                                                style: TextStyle(fontFamily: 'Outfit', fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  letterSpacing: 1.2,
                                                  color: AppColors.accent,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              const Icon(Icons.info_outline_rounded, color: AppColors.accent, size: 13),
                                            ],
                                          ),
                                          Text(
                                            'Tap to view 100-pt pillar breakdown',
                                            style: TextStyle(fontFamily: 'Inter', fontSize: 9,
                                              color: AppColors.getTextSecondary(context),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '${formState.integrityScore} / 100',
                                    style: TextStyle(fontFamily: 'Outfit', fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.accent,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: formState.integrityScore / 100.0,
                                  minHeight: 8,
                                  backgroundColor: AppColors.getSurfaceElevated(context),
                                  color: AppColors.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            AppHaptics.mediumImpact();
                            notifier.incrementCravingResisted();
                          },
                          icon: const Icon(Icons.shield_rounded, size: 18, color: AppColors.accent),
                          label: Text(
                            '🛡️ Resisted Craving (${formState.cravingsResistedCount})',
                            style: TextStyle(fontFamily: 'Outfit', fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accent,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.accent, width: 1.2),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 1. Weight Input Wheel
                WeightInputWheel(
                  weightKg: formState.weightKg,
                  onChanged: notifier.updateWeight,
                ),
                const SizedBox(height: 24),

                // 2. Gym & Workouts Section
                _buildSectionHeader('🏋️‍♂️ GYM & WORKOUT ACCOUNTABILITY'),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.getBorder(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Did you go to the gym today?',
                        style: TextStyle(fontFamily: 'Outfit', fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildGymOptionChip(
                              label: 'Yes, Attended',
                              icon: Icons.fitness_center_rounded,
                              color: AppColors.success,
                              isSelected: formState.gymAttended == 'yes',
                              onTap: () {
                                notifier.setGymAttended('yes');
                                notifier.setWorkoutDone(true);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildGymOptionChip(
                              label: 'Emergency Rest',
                              icon: Icons.warning_amber_rounded,
                              color: AppColors.accent,
                              isSelected: formState.gymAttended == 'emergency',
                              onTap: () {
                                notifier.setGymAttended('emergency');
                                notifier.setWorkoutDone(true);
                                notifier.setWorkoutType('Emergency Rest');
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildGymOptionChip(
                              label: 'No',
                              icon: Icons.cancel_outlined,
                              color: AppColors.error,
                              isSelected: formState.gymAttended == 'no',
                              onTap: () {
                                notifier.setGymAttended('no');
                                notifier.setWorkoutDone(false);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Workout Category',
                        style: TextStyle(fontFamily: 'Inter', fontSize: 12,
                          color: AppColors.getTextSecondary(context),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppColors.getSurface(context),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.getBorder(context)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _workoutOptions.contains(formState.workoutType)
                                ? formState.workoutType
                                : _workoutOptions.first,
                            isExpanded: true,
                            dropdownColor: AppColors.getSurface(context),
                            style: TextStyle(fontFamily: 'Outfit', color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                            items: _workoutOptions.map((w) {
                              return DropdownMenuItem(value: w, child: Text(w));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) notifier.setWorkoutType(val);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: () => notifier.setCardioDone(!formState.cardioDone),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Cardio / Daily Walk Completed?',
                                    style: TextStyle(fontFamily: 'Outfit', fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    'Log outdoor walk or treadmill session',
                                    style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: AppColors.getTextSecondary(context)),
                                  ),
                                ],
                              ),
                              Switch(
                                value: formState.cardioDone,
                                activeColor: AppColors.accent,
                                onChanged: notifier.setCardioDone,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Daily Step Count',
                            style: TextStyle(fontFamily: 'Outfit', fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(
                            width: 120,
                            child: TextField(
                              controller: _stepsController,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.right,
                              style: TextStyle(fontFamily: 'Outfit', fontSize: 16,
                                color: AppColors.accent,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: const InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                suffixText: ' steps',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 3. Nutrition & Diet Section
                _buildSectionHeader('🥗 NUTRITION & DIET CONTROL'),
                const SizedBox(height: 10),
                HabitToggleList(
                  items: [
                    HabitToggleItem(
                      label: 'Followed Sugar Cut',
                      subtitle: 'Zero sweets, sugary soft drinks, or added refined sugar',
                      icon: LucideIcons.ban,
                      isSelected: formState.avoidedSugar,
                      onChanged: notifier.setAvoidedSugar,
                    ),
                    HabitToggleItem(
                      label: 'Avoided Biryani & Fast Food',
                      subtitle: 'Zero Biryani, Shawarma, deep fried snacks, or heavy restaurant food',
                      icon: LucideIcons.utensilsCrossed,
                      isSelected: formState.avoidedBiryaniFastFood,
                      onChanged: notifier.setAvoidedBiryaniFastFood,
                    ),
                    HabitToggleItem(
                      label: 'Avoided Processed Junk Food',
                      subtitle: 'Zero chips, packaged snacks, or ultra-processed foods',
                      icon: LucideIcons.shieldCheck,
                      isSelected: formState.avoidedJunk,
                      onChanged: notifier.setAvoidedJunk,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 4. Digital Discipline & Focus
                _buildSectionHeader('🧠 DIGITAL & MENTAL DISCIPLINE'),
                const SizedBox(height: 10),
                HabitToggleList(
                  items: [
                    HabitToggleItem(
                      label: 'No Fap & No Porn',
                      subtitle: '100% mental clarity and personal sexual discipline',
                      icon: LucideIcons.lock,
                      isSelected: formState.avoidedPorno,
                      onChanged: notifier.setAvoidedPorno,
                    ),
                    HabitToggleItem(
                      label: 'No Instagram',
                      subtitle: 'Zero checking or opening Instagram app today',
                      icon: LucideIcons.smartphone,
                      isSelected: formState.noInstagram,
                      onChanged: notifier.setNoInstagram,
                    ),
                    HabitToggleItem(
                      label: 'No Reels & Shorts',
                      subtitle: 'Zero watching YouTube Shorts or addictive short-form video',
                      icon: LucideIcons.videoOff,
                      isSelected: formState.noReelsShorts,
                      onChanged: notifier.setNoReelsShorts,
                    ),
                    HabitToggleItem(
                      label: 'No Doom Scrolling',
                      subtitle: 'Zero aimless feed scrolling or social media bingeing',
                      icon: LucideIcons.eyeOff,
                      isSelected: formState.noDoomScrolling,
                      onChanged: notifier.setNoDoomScrolling,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 5. Career & Learning Improvement Section
                _buildSectionHeader('📚 CAREER & INTELLECTUAL GROWTH'),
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
                      SliderMetricItem(
                        label: '⏱ Study Duration',
                        valueLabel: '${formState.studyHours.toStringAsFixed(1)} hrs',
                        value: formState.studyHours,
                        min: 0.0,
                        max: 12.0,
                        divisions: 24,
                        icon: LucideIcons.clock,
                        onChanged: notifier.setStudyHours,
                      ),
                      const SizedBox(height: 16),
                      SliderMetricItem(
                        label: '📖 DDIA Book Reading',
                        valueLabel: '${formState.ddiaMins} mins',
                        value: formState.ddiaMins.toDouble(),
                        min: 0.0,
                        max: 180.0,
                        divisions: 18,
                        icon: LucideIcons.bookOpen,
                        onChanged: (val) => notifier.setDdiaMins(val.round()),
                      ),
                      const SizedBox(height: 16),
                      InkWell(
                        onTap: () => notifier.setLeetcodeCompleted(!formState.leetcodeCompleted),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '💻 LeetCode Problem of the Day',
                                    style: TextStyle(fontFamily: 'Outfit', fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    'Completed daily coding challenge',
                                    style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: AppColors.getTextSecondary(context)),
                                  ),
                                ],
                              ),
                              Switch(
                                value: formState.leetcodeCompleted,
                                activeColor: AppColors.accent,
                                onChanged: notifier.setLeetcodeCompleted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 6. Hydration, Sleep & Productivity Sliders
                _buildSectionHeader('💧 WELLNESS & RECOVERY'),
                const SizedBox(height: 10),
                SliderMetricItem(
                  label: 'Water Intake',
                  valueLabel: '${formState.waterLitres.toStringAsFixed(1)} L',
                  value: formState.waterLitres,
                  min: 0.0,
                  max: 5.0,
                  divisions: 10,
                  icon: LucideIcons.droplet,
                  onChanged: notifier.setWaterLitres,
                ),
                const SizedBox(height: 12),
                SliderMetricItem(
                  label: 'Sleep Duration',
                  valueLabel: '${formState.sleepHours.toStringAsFixed(1)} hrs',
                  value: formState.sleepHours,
                  min: 0.0,
                  max: 12.0,
                  divisions: 24,
                  icon: LucideIcons.moon,
                  onChanged: notifier.setSleepHours,
                ),
                const SizedBox(height: 12),
                SliderMetricItem(
                  label: 'Productivity Level',
                  valueLabel: '${formState.productivity} / 5',
                  value: formState.productivity.toDouble(),
                  min: 1.0,
                  max: 5.0,
                  divisions: 4,
                  icon: LucideIcons.zap,
                  onChanged: (val) => notifier.setProductivity(val.round()),
                ),
                const SizedBox(height: 24),

                // 7. Personal Notes
                NotesInput(controller: _notesController),
              ],
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(fontFamily: 'Outfit', color: AppColors.accent,
        letterSpacing: 1.2,
        fontWeight: FontWeight.w600,
        fontSize: 11,
      ),
    );
  }

  Widget _buildGymOptionChip({
    required String label,
    required IconData icon,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : AppColors.getSurface(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? color : AppColors.getBorder(context),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? color : AppColors.getTextSecondary(context), size: 20),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Outfit', fontWeight: isSelected ? FontWeight.w600 : FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.getTextSecondary(context),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
