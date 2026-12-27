import 'dart:convert';

import 'package:flutter/material.dart';

import 'dates.dart';
import 'plan.dart';
import 'units.dart';

/// The user's settings, read from the key/value table.
class Profile {
  final Map<String, String> values;

  const Profile(this.values);

  double _num(String key, double fallback) => double.tryParse(values[key] ?? '') ?? fallback;
  bool _flag(String key, bool fallback) => values[key] == null ? fallback : values[key] == 'true';

  bool get ready => _flag('onboarding_completed', false);
  String get name => values['user_name'] ?? '';
  String get reason => values['manifesto_text'] ?? '';
  WeightUnit get unit => values['weight_unit'] == 'lb' ? WeightUnit.lb : WeightUnit.kg;
  double get heightCm => _num('height_cm', 170);
  double get startKg => _num('start_weight_kg', 80);
  double get goalKg => _num('target_weight_kg', 70);
  bool get gaining => goalKg > startKg;

  /// The plan as the user set it up.
  Plan get plan => Plan.decode(values['plan']).copyWith(gain: gaining);

  /// Last day of an easy week, or null.
  String? get easyUntil => (values['easy_until'] ?? '').compareTo(todayIso) >= 0 ? values['easy_until'] : null;

  /// What counts today.
  Plan get todayPlan => easyUntil == null ? plan : plan.eased;

  ({DateTime start, int minutes, String task})? get liveFocus {
    if ((values['live_focus'] ?? '').isEmpty) return null;
    final j = jsonDecode(values['live_focus']!) as Map<String, dynamic>;
    return (start: DateTime.fromMillisecondsSinceEpoch(j['start'] as int), minutes: j['minutes'] as int, task: j['task'] as String);
  }

  bool get streets => _flag('map_online', true);
  bool get voice => _flag('voice_splits', true);
  bool get musicNotes => _flag('music_notes', false);
  bool get slotReminders => _flag('slot_reminders', true);
  int get slotLead => _num('slot_lead', 15).round();
  bool get comebackNudges => _flag('comeback_nudges', true);
  bool get deskBreaks => _flag('desk_breaks', false);
  int get deskEvery => _num('desk_every', 60).round();
  int get deskFrom => _num('desk_from', 9).round();
  int get deskTo => _num('desk_to', 18).round();

  bool get haptics => _flag('haptics_enabled', true);
  String get theme => values['theme_mode'] ?? 'dark';
  ThemeMode get themeMode => switch (theme) {
        'light' => ThemeMode.light,
        'system' => ThemeMode.system,
        _ => ThemeMode.dark,
      };

  bool reminderOn(Reminder r) => _flag('${r.key}_reminder_enabled', r.onByDefault);
  TimeOfDay reminderTime(Reminder r) {
    final parts = (values['${r.key}_reminder_time'] ?? '').split(':').map(int.tryParse).toList();
    return parts.length == 2 && parts[0] != null && parts[1] != null
        ? TimeOfDay(hour: parts[0]!, minute: parts[1]!)
        : TimeOfDay(hour: r.hour, minute: 0);
  }
}

enum Reminder {
  morning(101, 'morning', 8, true, 'Weigh in', 'Step on the scale before breakfast.'),
  hydration(103, 'hydration', 14, false, 'Drink water', 'Half the day is gone. How is your water?'),
  workout(102, 'workout', 17, false, 'Move', 'A walk counts. Ten minutes is enough to start.'),
  evening(104, 'evening', 21, true, 'How did today go?', 'Two questions and a few taps. Good or bad, log it.'),
  night(105, 'night', 22, false, 'Phone down', 'Put it on charge in another room. Tomorrow starts now.');

  final int id;
  final String key;
  final int hour;
  final bool onByDefault;
  final String title;
  final String body;

  const Reminder(this.id, this.key, this.hour, this.onByDefault, this.title, this.body);
}
