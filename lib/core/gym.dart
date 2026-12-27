import 'dart:math' as math;

import '../data/database.dart';

/// One set. Weight is always in kilograms; 0 means body weight.
typedef GymSet = ({double kg, int reps});

typedef Routine = ({String name, String about, List<String> exercises, int sets, int reps});

const routines = <Routine>[
  (name: 'Ten-minute minimum', about: 'For days you do not feel like it', exercises: ['Squat, body weight', 'Push-up', 'Plank, seconds'], sets: 2, reps: 10),
  (name: 'Full body A', about: 'The simplest way back in', exercises: ['Squat', 'Bench press', 'Seated row', 'Plank, seconds'], sets: 3, reps: 8),
  (name: 'Full body B', about: 'Swap with A each visit', exercises: ['Deadlift', 'Overhead press', 'Lat pulldown', 'Leg curl'], sets: 3, reps: 8),
  (name: 'Push', about: 'Chest, shoulders, triceps', exercises: ['Bench press', 'Overhead press', 'Incline dumbbell press', 'Lateral raise', 'Triceps pushdown'], sets: 3, reps: 10),
  (name: 'Pull', about: 'Back and biceps', exercises: ['Lat pulldown', 'Seated row', 'Face pull', 'Biceps curl', 'Hammer curl'], sets: 3, reps: 10),
  (name: 'Legs', about: 'Everything below the belt', exercises: ['Squat', 'Romanian deadlift', 'Leg press', 'Leg curl', 'Calf raise'], sets: 3, reps: 10),
  (name: 'At home', about: 'No equipment', exercises: ['Squat, body weight', 'Push-up', 'Lunge', 'Glute bridge', 'Plank, seconds'], sets: 3, reps: 12),
];

const exercises = [
  'Squat', 'Deadlift', 'Romanian deadlift', 'Leg press', 'Lunge', 'Leg curl', 'Leg extension', 'Calf raise', 'Glute bridge', 'Hip thrust',
  'Bench press', 'Incline dumbbell press', 'Chest fly', 'Dip', 'Push-up', 'Overhead press', 'Lateral raise', 'Triceps pushdown',
  'Pull-up', 'Lat pulldown', 'Barbell row', 'Seated row', 'Face pull', 'Biceps curl', 'Hammer curl', 'Squat, body weight', 'Plank, seconds',
];

/// The sets of a saved workout, by exercise.
Map<String, List<GymSet>> setsOf(Session s) => {
      for (final MapEntry(:key, :value) in (s.info['sets'] as Map<String, dynamic>? ?? const {}).entries)
        key: [for (final x in value as List) (kg: ((x as List)[0] as num).toDouble(), reps: (x[1] as num).toInt())],
    };

/// What was done last time, or null.
List<GymSet>? lastTime(List<Session> sessions, String exercise) {
  for (final s in sessions.reversed) {
    if (s.kind == 'gym') {
      final sets = setsOf(s)[exercise];
      if (sets != null && sets.isNotEmpty) return sets;
    }
  }
  return null;
}

/// Compares sets with different repetitions (Epley's one-rep estimate).
double strengthOf(GymSet s) => s.kg == 0 ? s.reps.toDouble() : s.kg * (1 + s.reps / 30);

double bestOf(Iterable<GymSet> sets) => sets.map(strengthOf).fold(0, math.max);
