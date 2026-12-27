import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_10y.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../core/companion.dart';
import '../core/dates.dart';
import '../core/profile.dart';
import '../core/schedule.dart';
import '../data/database.dart';

/// Local daily reminders. Nothing here touches the network.
class Reminders {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<bool> _init() async {
    if (_ready) return true;
    if (kIsWeb) return false;
    tz.initializeTimeZones();
    await _plugin.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@drawable/ic_notification'),
      iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
      macOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
      linux: LinuxInitializationSettings(defaultActionName: 'Open'),
    ));
    return _ready = true;
  }

  /// Asks for permission. Called once the user has finished setting up, not at launch.
  Future<void> askPermission() async {
    try {
      if (!await _init()) return;
      await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
      await _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(alert: true, sound: true);
    } catch (e) {
      debugPrint('Reminders: $e');
    }
  }

  /// Plans everything again from scratch. Reminders in [doneToday] start again tomorrow.
  Future<void> sync(Profile profile, {Set<Reminder> doneToday = const {}, List<DayLog> days = const [], List<Session> sessions = const []}) async {
    try {
      if (!await _init()) return;
      final list = profile.ready ? planned(profile, doneToday: doneToday, days: days, sessions: sessions) : <Planned>[];
      // Most taps change little here, and a full desk plan is a lot of notifications.
      final wanted = {for (final n in list) n.id: '${n.title}|${n.body}|${n.at}|${n.every.name}'};
      final set = _set ?? {for (final p in await _plugin.pendingNotificationRequests()) if (p.id != _timerId) p.id: ''};
      _set = set;
      for (final id in [for (final id in set.keys) if (!wanted.containsKey(id)) id]) {
        await _plugin.cancel(id);
        set.remove(id);
      }
      for (final n in list) {
        if (set[n.id] == wanted[n.id]) continue;
        await _plugin.zonedSchedule(
          n.id,
          n.title,
          n.body,
          tz.TZDateTime.from(n.at, tz.UTC),
          const NotificationDetails(
            android: AndroidNotificationDetails('daily', 'Daily reminders', channelDescription: 'Reminders you switched on in Waddle'),
            iOS: DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: switch (n.every) { Every.day => DateTimeComponents.time, Every.week => DateTimeComponents.dayOfWeekAndTime, Every.once => null },
        );
        set[n.id] = wanted[n.id]!;
      }
    } catch (e) {
      debugPrint('Reminders: $e');
    }
  }

  /// Tells the user that a focus block or rest is over, even with the screen off.
  Future<void> timer(DateTime? at, String title, String body) async {
    try {
      if (!await _init()) return;
      await _plugin.cancel(_timerId);
      if (at == null) return;
      await _plugin.zonedSchedule(
        _timerId, title, body, tz.TZDateTime.from(at, tz.UTC),
        const NotificationDetails(android: AndroidNotificationDetails('timer', 'Timers', importance: Importance.high, priority: Priority.high)),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      debugPrint('Reminders: $e');
    }
  }

  /// What the phone has been given so far, by id.
  Map<int, String>? _set;
  static const _timerId = 900;

  /// Everything that should be waiting in the phone's notification queue.
  static List<Planned> planned(Profile profile, {Set<Reminder> doneToday = const {}, List<DayLog> days = const [], List<Session> sessions = const []}) {
    final now = clock();
    DateTime on(int daysAhead, int hour, [int minute = 0]) => DateTime(now.year, now.month, now.day + daysAhead, hour, minute);
    final list = <Planned>[
      for (final r in Reminder.values)
        if (profile.reminderOn(r))
          (
            id: r.id, title: r.title, body: r.body, every: Every.day,
            at: nextAt(profile.reminderTime(r).hour, profile.reminderTime(r).minute, skipToday: doneToday.contains(r)),
          ),
    ];

    // Counted from the last day with any movement or entry, so opening the app and logging silences them.
    final moved = movedDates(days, sessions);
    if (profile.comebackNudges && moved.isNotEmpty) {
      final since = Gap.of(moved, profile.plan).days!;
      final off = movedAway(profile);
      // The first planned day after the last movement is the first that can be missed.
      var first = 1;
      while (!profile.plan.movingDays.contains(addDays(now, first - since).weekday) || off.contains(isoOf(addDays(now, first - since)))) {
        first++;
      }
      for (final (i, m) in comebackMessages.indexed) {
        final at = on(first + m.days - since, 18);
        if (at.isAfter(now)) list.add((id: 200 + i, title: m.title, body: m.body, at: at, every: Every.once));
      }
      final slip = slipperyDay(moved, profile.plan);
      if (slip != null) {
        var ahead = (slip.weekday - now.weekday) % 7;
        if (!on(ahead, 7, 30).isAfter(now)) ahead += 7;
        list.add((
          id: 220, at: on(ahead, 7, 30), every: Every.week,
          title: '${weekdayName(slip.weekday)} again',
          body: 'Your long breaks tend to begin today. The ten-minute version is enough.',
        ));
      }
    }

    // Two weeks of turns, so moving or skipping one changes only that one.
    if (profile.slotReminders) {
      var id = 400;
      for (var ahead = 0; ahead < 14; ahead++) {
        for (final t in turnsOn(profile, isoOf(addDays(now, ahead)), sessions)) {
          final at = on(ahead, 0, t.minute - profile.slotLead);
          if (t.done != null || t.skipped || t.movedTo != null || !at.isAfter(now) || id >= 480) continue;
          list.add((id: id++, title: t.slot.label, body: 'At ${timeText(t.minute)}. Something came up? Move it in the app.', at: at, every: Every.once));
        }
      }
    }

    if (profile.deskBreaks) {
      var id = 300;
      for (var weekday = 1; weekday <= 5; weekday++) {
        for (var m = profile.deskFrom * 60 + profile.deskEvery; m < profile.deskTo * 60; m += profile.deskEvery) {
          var ahead = (weekday - now.weekday) % 7;
          if (!on(ahead, 0, m).isAfter(now)) ahead += 7;
          final tip = deskTips[(id - 300) % deskTips.length];
          list.add((id: id++, title: 'Stand up', body: tip, at: on(ahead, 0, m), every: Every.week));
        }
      }
    }

    final backup = DateTime.tryParse(profile.values['backup_at'] ?? '');
    if (days.length >= 7) {
      var at = backup == null ? on(1, 19) : DateTime(backup.year, backup.month, backup.day + 14, 19);
      if (!at.isAfter(now)) at = on(1, 19);
      list.add((id: 230, title: 'Save a backup', body: 'Send yourself the file on WhatsApp or put it in Drive.', at: at, every: Every.once));
    }
    return list;
  }

  /// The next local [hour]:[minute], as an instant. The app syncs on every launch and
  /// save, which also corrects the time after travel or a clock change.
  static DateTime nextAt(int hour, int minute, {bool skipToday = false}) {
    final now = clock();
    final at = DateTime(now.year, now.month, now.day, hour, minute);
    return skipToday || !at.isAfter(now) ? DateTime(now.year, now.month, now.day + 1, hour, minute) : at;
  }
}

enum Every { once, day, week }

typedef Planned = ({int id, String title, String body, DateTime at, Every every});

const deskTips = [
  'Walk to the water and back.',
  'Look at something far away for 20 seconds.',
  'Ten slow squats next to the chair.',
  'Roll your shoulders back ten times.',
  'Take the next call standing.',
  'Stretch your wrists and fingers.',
  'Two minutes on the stairs.',
];
