import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../features/settings/data/settings_repository.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// Initializes timezone data and notification platform settings.
  Future<void> init() async {
    if (_initialized) return;

    try {
      tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('UTC'));
    } catch (e) {
      debugPrint('Timezone init error: $e');
    }

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const linuxSettings = LinuxInitializationSettings(defaultActionName: 'Open');

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
      linux: linuxSettings,
    );

    try {
      await _plugin.initialize(initSettings);

      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin != null) {
        await androidPlugin.requestNotificationsPermission();
        await androidPlugin.requestExactAlarmsPermission();
      }

      _initialized = true;
    } catch (e) {
      debugPrint('Notification init error: $e');
    }
  }

  /// Cancels all scheduled reminders.
  Future<void> cancelAll() async {
    if (!_initialized) await init();
    try {
      await _plugin.cancelAll();
    } catch (e) {
      debugPrint('Cancel notifications error: $e');
    }
  }

  /// Schedules a daily reminder at [hour]:[minute].
  Future<void> scheduleDailyReminder({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    if (!_initialized) await init();
    try {
      final now = tz.TZDateTime.now(tz.local);
      var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      const androidDetails = AndroidNotificationDetails(
        'p70_daily_channel',
        'Daily Operating System Reminders',
        channelDescription: 'Morning, workout, hydration, and evening check-in reminders',
        importance: Importance.high,
        priority: Priority.high,
      );
      const iosDetails = DarwinNotificationDetails();
      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        notificationDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('Schedule reminder error ($id): $e');
    }
  }

  /// Schedules all user reminders based on their preferences in Drift database.
  /// Dynamically skips today's reminder if [isWorkoutCompleted], [isHydrationCompleted],
  /// or [isEveningCompleted] is true.
  Future<void> syncWithSettings(
    SettingsRepository settingsRepo, {
    bool isWorkoutCompleted = false,
    bool isHydrationCompleted = false,
    bool isEveningCompleted = false,
  }) async {
    await cancelAll();

    final morningEnabled = await _getBoolSetting(settingsRepo, 'morning_reminder_enabled', true);
    if (morningEnabled) {
      final time = await _getTimeSetting(settingsRepo, 'morning_reminder_time', 7, 0);
      await scheduleDailyReminder(
        id: 101,
        title: 'Sunrise Protocol',
        body: 'Log your morning weight, hydration target, and daily discipline focus.',
        hour: time.hour,
        minute: time.minute,
      );
    }

    final workoutEnabled = await _getBoolSetting(settingsRepo, 'workout_reminder_enabled', true);
    if (workoutEnabled && !isWorkoutCompleted) {
      final time = await _getTimeSetting(settingsRepo, 'workout_reminder_time', 17, 30);
      await scheduleDailyReminder(
        id: 102,
        title: 'Training Protocol',
        body: 'Time for your scheduled workout session. Protect your physical standards.',
        hour: time.hour,
        minute: time.minute,
      );
    }

    final hydrationEnabled = await _getBoolSetting(settingsRepo, 'hydration_reminder_enabled', true);
    if (hydrationEnabled && !isHydrationCompleted) {
      final time = await _getTimeSetting(settingsRepo, 'hydration_reminder_time', 14, 0);
      await scheduleDailyReminder(
        id: 103,
        title: 'Hydration Check',
        body: 'Are you on track for your daily water target? Stay hydrated and alert.',
        hour: time.hour,
        minute: time.minute,
      );
    }

    final eveningEnabled = await _getBoolSetting(settingsRepo, 'evening_reminder_enabled', true);
    if (eveningEnabled && !isEveningCompleted) {
      final time = await _getTimeSetting(settingsRepo, 'evening_reminder_time', 21, 30);
      await scheduleDailyReminder(
        id: 104,
        title: 'Night Reflection & Integrity Score',
        body: 'Close out today\'s decision journal and review your 100-point Integrity Score.',
        hour: time.hour,
        minute: time.minute,
      );
    }
  }

  Future<bool> _getBoolSetting(SettingsRepository repo, String key, bool defaultValue) async {
    final val = await repo.getSetting(key);
    if (val == null) return defaultValue;
    return val.toLowerCase() == 'true';
  }

  Future<({int hour, int minute})> _getTimeSetting(
    SettingsRepository repo,
    String key,
    int defaultHour,
    int defaultMinute,
  ) async {
    final val = await repo.getSetting(key);
    if (val == null || !val.contains(':')) {
      return (hour: defaultHour, minute: defaultMinute);
    }
    final parts = val.split(':');
    final h = int.tryParse(parts[0]) ?? defaultHour;
    final m = int.tryParse(parts[1]) ?? defaultMinute;
    return (hour: h, minute: m);
  }
}
