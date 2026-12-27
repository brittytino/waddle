import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/services/haptic_service.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/p70_app_bar.dart';
import '../state/settings_notifier.dart';

class NotificationsSettingsScreen extends ConsumerWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const P70AppBar(
        title: 'NOTIFICATION PROTOCOLS',
        subtitle: 'Offline-first automated daily reminders',
      ),
      body: settingsAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.accent),
        ),
        error: (e, _) => Center(
          child: Text('Error loading preferences: $e', style: TextStyle(fontFamily: 'Inter', color: Colors.white)),
        ),
        data: (state) {
          final morningEnabled = state.morningReminderEnabled;
          final morningTime = state.morningReminderTime;

          final workoutEnabled = state.workoutReminderEnabled;
          final workoutTime = state.workoutReminderTime;

          final hydrationEnabled = state.hydrationReminderEnabled;
          final hydrationTime = state.hydrationReminderTime;

          final eveningEnabled = state.eveningReminderEnabled;
          final eveningTime = state.eveningReminderTime;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoBanner(context),
                const SizedBox(height: 24),

                Text(
                  'DAILY ACCOUNTABILITY SCHEDULES',
                  style: TextStyle(fontFamily: 'Outfit', fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.5,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(height: 12),

                _buildReminderCard(
                  context: context,
                  title: 'Sunrise Protocol',
                  description: 'Morning weigh-in, hydration baseline, and daily focus focus.',
                  icon: LucideIcons.sun,
                  enabled: morningEnabled,
                  timeStr: morningTime,
                  onToggle: (val) async {
                    AppHaptics.lightImpact();
                    await notifier.updateSetting('morning_reminder_enabled', val.toString());
                  },
                  onPickTime: () => _pickTime(context, morningTime, (newTime) {
                    notifier.updateSetting('morning_reminder_time', newTime);
                  }),
                ),
                const SizedBox(height: 12),

                _buildReminderCard(
                  context: context,
                  title: 'Training Protocol',
                  description: 'Scheduled workout check. Protect physical standards.',
                  icon: LucideIcons.dumbbell,
                  enabled: workoutEnabled,
                  timeStr: workoutTime,
                  onToggle: (val) async {
                    AppHaptics.lightImpact();
                    await notifier.updateSetting('workout_reminder_enabled', val.toString());
                  },
                  onPickTime: () => _pickTime(context, workoutTime, (newTime) {
                    notifier.updateSetting('workout_reminder_time', newTime);
                  }),
                ),
                const SizedBox(height: 12),

                _buildReminderCard(
                  context: context,
                  title: 'Hydration Check',
                  description: 'Midday hydration alert to maintain cognitive alertness.',
                  icon: LucideIcons.droplet,
                  enabled: hydrationEnabled,
                  timeStr: hydrationTime,
                  onToggle: (val) async {
                    AppHaptics.lightImpact();
                    await notifier.updateSetting('hydration_reminder_enabled', val.toString());
                  },
                  onPickTime: () => _pickTime(context, hydrationTime, (newTime) {
                    notifier.updateSetting('hydration_reminder_time', newTime);
                  }),
                ),
                const SizedBox(height: 12),

                _buildReminderCard(
                  context: context,
                  title: 'Night Reflection & Integrity Score',
                  description: 'Close out today\'s decision journal and review 100-pt Integrity Score.',
                  icon: LucideIcons.moon,
                  enabled: eveningEnabled,
                  timeStr: eveningTime,
                  onToggle: (val) async {
                    AppHaptics.lightImpact();
                    await notifier.updateSetting('evening_reminder_enabled', val.toString());
                  },
                  onPickTime: () => _pickTime(context, eveningTime, (newTime) {
                    notifier.updateSetting('evening_reminder_time', newTime);
                  }),
                ),
                const SizedBox(height: 28),

                // Test notification button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      AppHaptics.mediumImpact();
                      final service = ref.read(notificationServiceProvider);
                      await service.init();
                      final now = DateTime.now().add(const Duration(seconds: 3));
                      await service.scheduleDailyReminder(
                        id: 999,
                        title: 'Project 70 Protocol Test',
                        body: 'Offline-first reminders are active and scheduled.',
                        hour: now.hour,
                        minute: now.minute,
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Test reminder scheduled in 3 seconds'),
                            backgroundColor: AppColors.accent,
                          ),
                        );
                      }
                    },
                    icon: const Icon(LucideIcons.bellRing, size: 18),
                    label: Text(
                      'Test Instant Reminder',
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.getSurfaceElevated(context),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.getBackground(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.accent.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(LucideIcons.bell, color: AppColors.accent, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '100% Offline Notification Engine',
                  style: TextStyle(fontFamily: 'Outfit', fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'All reminders are scheduled locally on your device. Zero internet connection required.',
                  style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                    color: AppColors.getTextSecondary(context),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderCard({
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    required bool enabled,
    required String timeStr,
    required ValueChanged<bool> onToggle,
    required VoidCallback onPickTime,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: enabled ? AppColors.accent.withOpacity(0.35) : AppColors.getSurface(context),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: enabled ? AppColors.habitActiveBg : AppColors.getBackground(context),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: enabled ? AppColors.accent : const Color(0xFF636878),
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontFamily: 'Outfit', fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: enabled ? Colors.white : AppColors.getTextSecondary(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(fontFamily: 'Inter', fontSize: 11,
                    color: AppColors.getTextSecondary(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Switch(
                value: enabled,
                activeColor: AppColors.accent,
                onChanged: onToggle,
              ),
              if (enabled)
                InkWell(
                  onTap: onPickTime,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.accent),
                    ),
                    child: Text(
                      timeStr,
                      style: TextStyle(fontFamily: 'Outfit', fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickTime(
    BuildContext context,
    String currentTimeStr,
    ValueChanged<String> onSelected,
  ) async {
    final parts = currentTimeStr.split(':');
    final initialHour = int.tryParse(parts[0]) ?? 7;
    final initialMinute = int.tryParse(parts[1]) ?? 0;

    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initialHour, minute: initialMinute),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.accent,
              onPrimary: Colors.black,
              surface: Color(0xFF1E212D),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      onSelected('$hh:$mm');
    }
  }
}
