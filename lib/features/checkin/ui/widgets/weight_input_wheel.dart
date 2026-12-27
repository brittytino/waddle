import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/p70_card.dart';

class WeightInputWheel extends StatelessWidget {
  final double? weightKg;
  final ValueChanged<double?> onChanged;
  final double defaultWeight;

  const WeightInputWheel({
    super.key,
    required this.weightKg,
    required this.onChanged,
    this.defaultWeight = 82.0,
  });

  void _increment(double delta) {
    AppHaptics.selectionClick();
    final current = weightKg ?? defaultWeight;
    final updated = (current + delta).clamp(40.0, 200.0);
    onChanged(double.parse(updated.toStringAsFixed(1)));
  }

  @override
  Widget build(BuildContext context) {
    final displayWeight = weightKg ?? defaultWeight;

    return P70Card(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TODAY’S WEIGHT',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textTertiary,
                      letterSpacing: 1.0,
                    ),
              ),
              TextButton(
                onPressed: () {
                  AppHaptics.lightImpact();
                  onChanged(weightKg == null ? defaultWeight : null);
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  weightKg == null ? 'Log Weight' : 'Skip Weight Today',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.accentLight,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (weightKg == null) ...[
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'No weight logged for this day.\nHabit and discipline tracking remain active.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ),
            ),
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStepperBtn(context, LucideIcons.minus, () => _increment(-0.1), 'Decrease 0.1 kg'),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          displayWeight.toStringAsFixed(1),
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                fontSize: 48,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'kg',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Goal: 70.0 kg',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.textTertiary,
                          ),
                    ),
                  ],
                ),
                _buildStepperBtn(context, LucideIcons.plus, () => _increment(0.1), 'Increase 0.1 kg'),
              ],
            ),
            const SizedBox(height: 16),
            Slider(
              value: displayWeight.clamp(60.0, 95.0),
              min: 60.0,
              max: 95.0,
              divisions: 350,
              onChanged: (val) {
                AppHaptics.selectionClick();
                onChanged(double.parse(val.toStringAsFixed(1)));
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStepperBtn(
    BuildContext context,
    IconData icon,
    VoidCallback onPressed,
    String tooltip,
  ) {
    return Material(
      color: AppColors.surfaceElevated,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Icon(icon, color: AppColors.textPrimary, size: 24),
        ),
      ),
    );
  }
}
