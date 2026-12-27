import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/haptic_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../state/checkin_notifier.dart';
import 'integrity_score_breakdown_modal.dart';

class NightReflectionModal extends ConsumerStatefulWidget {
  final String dateIso;

  const NightReflectionModal({super.key, required this.dateIso});

  @override
  ConsumerState<NightReflectionModal> createState() => _NightReflectionModalState();
}

class _NightReflectionModalState extends ConsumerState<NightReflectionModal> {
  late TextEditingController _weightController;
  late TextEditingController _notesController;
  late TextEditingController _answerController;
  int _selectedMood = 3; // 1: Sad, 2: Neutral, 3: Happy, 4: Very Happy
  bool _isFinished = false;
  bool _isGeneratingCard = false;
  String _atlasObservation = '';

  @override
  void initState() {
    super.initState();
    final state = ref.read(checkinProvider(widget.dateIso));
    _weightController = TextEditingController(
      text: state.weightKg != null ? state.weightKg!.toStringAsFixed(1) : '',
    );
    _notesController = TextEditingController(text: state.notes ?? '');
    _answerController = TextEditingController(text: state.dailyConversationAnswer ?? '');
  }

  @override
  void dispose() {
    _weightController.dispose();
    _notesController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _finishToday() async {
    AppHaptics.heavyImpact();
    setState(() => _isGeneratingCard = true);

    final notifier = ref.read(checkinProvider(widget.dateIso).notifier);
    final weightVal = double.tryParse(_weightController.text.trim());
    if (weightVal != null && weightVal > 0) {
      notifier.updateWeight(weightVal);
    }
    if (_notesController.text.trim().isNotEmpty) {
      notifier.setNotes(_notesController.text.trim());
    }
    if (_answerController.text.trim().isNotEmpty) {
      notifier.setDailyConversationAnswer(_answerController.text.trim());
    }

    await notifier.save();

    final state = ref.read(checkinProvider(widget.dateIso));
    final gymStr = state.gymAttended == 'yes' ? 'Gym workout completed' : 'Rest day logged';
    final integrityStr = 'Integrity score: ${state.integrityScore}/100';
    setState(() {
      _atlasObservation =
          'Daily Win: $gymStr. $integrityStr. You remained disciplined and protected your standards today.';
      _isFinished = true;
      _isGeneratingCard = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(checkinProvider(widget.dateIso));

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF0F1015),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.accent.withOpacity(0.5), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withOpacity(0.1),
              blurRadius: 36,
              spreadRadius: 2,
            ),
          ],
        ),
        child: _isFinished ? _buildReflectionCard(state) : _buildReflectionForm(state),
      ),
    );
  }

  Widget _buildReflectionForm(CheckinFormState state) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top drag handle bar
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF323644),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Header Row with Moon Icon & Close Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: const BoxDecoration(
                      color: AppColors.accentMuted,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.nightlight_round, color: AppColors.accent, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NIGHT REFLECTION',
                        style: TextStyle(fontFamily: 'Outfit', fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.5,
                          color: AppColors.accent,
                        ),
                      ),
                      Text(
                        'How was today?',
                        style: TextStyle(fontFamily: 'Outfit', fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF1B1D27),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                  padding: EdgeInsets.zero,
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: Color(0xFF8E93A0), size: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Atlas Daily Question Card with Mascot PNG
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF14151C),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.accent.withOpacity(0.4), width: 1.2),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Mascot PNG inside glowing box frame
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1C190D),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.accent, width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withOpacity(0.2),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.asset(
                      'logo.png',
                      width: 58,
                      height: 58,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.auto_awesome,
                        color: AppColors.accent,
                        size: 28,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ATLAS DAILY QUESTION',
                        style: TextStyle(fontFamily: 'Outfit', fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        state.dailyConversationPrompt ?? 'What helped you stay disciplined today?',
                        style: TextStyle(fontFamily: 'Outfit', fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _answerController,
                        style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Your answer...',
                          hintStyle: TextStyle(fontFamily: 'Inter', color: const Color(0xFF636978), fontSize: 13),
                          filled: true,
                          fillColor: const Color(0xFF1D202B),
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // TODAY'S LOG Section Title
          Text(
            'TODAY\'S LOG',
            style: TextStyle(fontFamily: 'Outfit', fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
              color: AppColors.getTextSecondary(context),
            ),
          ),
          const SizedBox(height: 10),

          // TODAY'S LOG 2x2 Grid
          Row(
            children: [
              // Weight Log Card
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF14151C),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.getBorder(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.scale_outlined, size: 14, color: AppColors.accent),
                          const SizedBox(width: 6),
                          Text(
                            'Current Weight (kg)',
                            style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: AppColors.getTextSecondary(context)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _weightController.text.isNotEmpty ? _weightController.text : '--',
                        style: TextStyle(fontFamily: 'Outfit', fontSize: 26, fontWeight: FontWeight.w600, color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      // Equalizer bar graphic
                      Row(
                        children: List.generate(
                          12,
                          (i) => Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 1),
                              height: (i % 3 == 0 ? 14 : i % 2 == 0 ? 20 : 8).toDouble(),
                              color: AppColors.accent.withOpacity(i > 8 ? 0.3 : 0.8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Sleep Log Card
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF14151C),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.getBorder(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.bed_outlined, size: 14, color: AppColors.accent),
                          const SizedBox(width: 6),
                          Text(
                            'Sleep (hours)',
                            style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: AppColors.getTextSecondary(context)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      RichText(
                        text: TextSpan(
                          style: TextStyle(fontFamily: 'Outfit', fontSize: 26, fontWeight: FontWeight.w600, color: Colors.white),
                          children: [
                            TextSpan(text: '${state.sleepHours} '),
                            const TextSpan(text: 'h', style: TextStyle(fontSize: 16, color: Color(0xFF8E93A0))),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => ref.read(checkinProvider(widget.dateIso).notifier).setSleepHours((state.sleepHours - 0.5).clamp(2.0, 14.0)),
                            child: const Icon(Icons.remove_circle_outline, color: Color(0xFF8E93A0), size: 18),
                          ),
                          Expanded(
                            child: SliderTheme(
                              data: SliderThemeData(
                                trackHeight: 3,
                                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                                activeTrackColor: AppColors.accent,
                                inactiveTrackColor: AppColors.getBorder(context),
                                thumbColor: AppColors.accent,
                              ),
                              child: Slider(
                                value: state.sleepHours.clamp(2.0, 14.0),
                                min: 2.0,
                                max: 14.0,
                                onChanged: (v) => ref.read(checkinProvider(widget.dateIso).notifier).setSleepHours(v),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => ref.read(checkinProvider(widget.dateIso).notifier).setSleepHours((state.sleepHours + 0.5).clamp(2.0, 14.0)),
                            child: const Icon(Icons.add_circle_outline, color: Color(0xFF8E93A0), size: 18),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            children: [
              // Water Log Card
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF14151C),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.getBorder(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.water_drop_outlined, size: 14, color: AppColors.accent),
                          const SizedBox(width: 6),
                          Text(
                            'Water (liters)',
                            style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: AppColors.getTextSecondary(context)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      RichText(
                        text: TextSpan(
                          style: TextStyle(fontFamily: 'Outfit', fontSize: 26, fontWeight: FontWeight.w600, color: Colors.white),
                          children: [
                            TextSpan(text: '${state.waterLitres} '),
                            const TextSpan(text: 'L', style: TextStyle(fontSize: 16, color: Color(0xFF8E93A0))),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => ref.read(checkinProvider(widget.dateIso).notifier).setWaterLitres((state.waterLitres - 0.2).clamp(0.5, 6.0)),
                            child: const Icon(Icons.remove_circle_outline, color: Color(0xFF8E93A0), size: 18),
                          ),
                          Expanded(
                            child: SliderTheme(
                              data: SliderThemeData(
                                trackHeight: 3,
                                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                                activeTrackColor: AppColors.accent,
                                inactiveTrackColor: AppColors.getBorder(context),
                                thumbColor: AppColors.accent,
                              ),
                              child: Slider(
                                value: state.waterLitres.clamp(0.5, 6.0),
                                min: 0.5,
                                max: 6.0,
                                onChanged: (v) => ref.read(checkinProvider(widget.dateIso).notifier).setWaterLitres(v),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => ref.read(checkinProvider(widget.dateIso).notifier).setWaterLitres((state.waterLitres + 0.2).clamp(0.5, 6.0)),
                            child: const Icon(Icons.add_circle_outline, color: Color(0xFF8E93A0), size: 18),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Mood & Energy Card
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF14151C),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.getBorder(context)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.sentiment_satisfied_alt_outlined, size: 14, color: AppColors.accent),
                          const SizedBox(width: 6),
                          Text(
                            'Mood & Energy',
                            style: TextStyle(fontFamily: 'Inter', fontSize: 11, color: AppColors.getTextSecondary(context)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildMoodEmoji(1, '😞'),
                          _buildMoodEmoji(2, '😐'),
                          _buildMoodEmoji(3, '😊'),
                          _buildMoodEmoji(4, '😁'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // NOTES (OPTIONAL) Section
          Text(
            'NOTES (OPTIONAL)',
            style: TextStyle(fontFamily: 'Outfit', fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
              color: AppColors.getTextSecondary(context),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF14151C),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.getBorder(context)),
            ),
            child: Row(
              children: [
                const Icon(Icons.edit_note_rounded, color: AppColors.accent, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _notesController,
                    style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'How was your day? Anything on your mind?',
                      hintStyle: TextStyle(fontFamily: 'Inter', color: const Color(0xFF636978), fontSize: 12),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Giant Yellow Gradient FINISH TODAY Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFC700), Color(0xFFF5B800)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withOpacity(0.3),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: _isGeneratingCard ? null : _finishToday,
                icon: const Icon(Icons.check_circle, color: Colors.black, size: 20),
                label: Text(
                  'FINISH TODAY',
                  style: TextStyle(fontFamily: 'Outfit', fontSize: 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    color: Colors.black,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Security Footnote
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, color: Color(0xFF717786), size: 12),
              const SizedBox(width: 6),
              Text(
                'Your data is private and secure',
                style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                  color: const Color(0xFF717786),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMoodEmoji(int index, String emoji) {
    final isSelected = _selectedMood == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedMood = index),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isSelected ? AppColors.habitActiveBg : Colors.transparent,
          border: Border.all(
            color: isSelected ? AppColors.accent : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.accent.withOpacity(0.4),
                    blurRadius: 8,
                  ),
                ]
              : [],
        ),
        child: Text(
          emoji,
          style: TextStyle(fontSize: isSelected ? 22 : 18),
        ),
      ),
    );
  }

  Widget _buildReflectionCard(CheckinFormState state) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'REFLECTION COMPLETE',
              style: TextStyle(fontFamily: 'Outfit', fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
                color: AppColors.accent,
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),

        Center(
          child: Text(
            'Day Completed.',
            style: TextStyle(fontFamily: 'Outfit', fontSize: 26,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 20),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            GestureDetector(
              onTap: () => IntegrityScoreBreakdownModal.show(context, state.toCalcData()),
              child: _buildStatItem('INTEGRITY SCORE', '${state.integrityScore}', AppColors.accent),
            ),
            _buildStatItem('WEIGHT TREND', state.weightKg != null ? '${state.weightKg} kg' : '-- kg', AppColors.accentLight),
            _buildStatItem('SLEEP', '${state.sleepHours} h', Colors.white),
          ],
        ),
        const SizedBox(height: 24),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF14151C),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.accent.withOpacity(0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.shield_rounded, color: AppColors.accent, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'ATLAS OBSERVATION',
                    style: TextStyle(fontFamily: 'Outfit', fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.5,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                _atlasObservation,
                style: TextStyle(fontFamily: 'Inter', fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.black,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            child: Text(
              'DONE FOR THE NIGHT',
              style: TextStyle(fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 1),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(fontFamily: 'Outfit', fontSize: 22,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(fontFamily: 'Outfit', fontSize: 10,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
            color: AppColors.getTextSecondary(context),
          ),
        ),
      ],
    );
  }
}
