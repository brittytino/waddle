import '../core/plan.dart';
import '../core/plugins.dart';

// Reads days logged by versions before 2.0, from the database or an old backup.

const _habits = {
  'cardio_done': 'cardio',
  'avoided_porno': 'adult',
  'no_instagram': 'instagram',
  'no_reels_shorts': 'reels',
  'no_doom_scrolling': 'doom',
  'leetcode_completed': 'coding',
};
const _trackers = {
  'study_hours': 'study',
  'ddia_mins': 'reading',
  'productivity': 'productivity',
  'daily_conversation_answer': 'reflection',
};

/// Everything the old version tracked, so nobody loses a tracker by updating.
Plan legacyPlan(Map<String, String> settings) {
  double goal(String key, double fallback) => double.tryParse(settings[key] ?? '') ?? fallback;
  return Plan.starter.copyWith(
    steps: () => goal('daily_step_goal', 8000).round(),
    water: () => goal('daily_water_goal_litres', 2.5),
    sleep: () => goal('daily_sleep_goal_hours', 7),
    habits: [...Plan.starter.habits, for (final id in _habits.values) Plugin.habit(id)],
    trackers: [
      Plugin.tracker('workoutType'),
      for (final id in _trackers.values)
        id == 'study' ? Plugin.tracker(id).withGoal(goal('study_duration_goal_hours', 2)) : Plugin.tracker(id),
    ],
  );
}

/// [row] uses the old column names. True may be stored as 1.
({List<String> habits, Map<String, Object> extras}) legacyAnswers(Map<String, Object?> row) {
  bool yes(String key) => row[key] == true || row[key] == 1;
  final gym = yes('workout_done') || row['gym_attended'] == 'yes';
  return (
    habits: [
      if (gym) 'workout',
      if (yes('avoided_sugar')) 'sugar',
      if (yes('avoided_junk') && (row['avoided_biryani_fast_food'] == null || yes('avoided_biryani_fast_food'))) 'clean',
      for (final MapEntry(:key, :value) in _habits.entries)
        if (yes(key)) value,
    ],
    extras: {
      if (gym && row['workout_type'] is String) 'workoutType': row['workout_type']!,
      for (final MapEntry(:key, :value) in _trackers.entries)
        if (row[key] case final Object v when v != 0 && v != '') value: v,
    },
  );
}
