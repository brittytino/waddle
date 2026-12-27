import 'plan.dart';

/// A ready-made set of habits and trackers that can be switched on in one tap.
/// To add one, append it to [all]. Ids are stored with each day, so never reuse or rename them.
class Plugin {
  final String name;
  final String about;
  final String icon;
  final List<Habit> habits;
  final List<Tracker> trackers;

  const Plugin(this.name, this.about, this.icon, {this.habits = const [], this.trackers = const []});

  Iterable<String> get ids => habits.map((h) => h.id).followedBy(trackers.map((t) => t.id));

  /// How many of its items [plan] uses.
  int usedIn(Plan plan) => ids.where(plan.has).length;

  Plan addTo(Plan plan) => plan.copyWith(
        habits: [...plan.habits, for (final h in habits) if (!plan.has(h.id)) h],
        trackers: [...plan.trackers, for (final t in trackers) if (!plan.has(t.id)) t],
      );

  Plan removeFrom(Plan plan) => plan.copyWith(
        habits: [for (final h in plan.habits) if (!ids.contains(h.id)) h],
        trackers: [for (final t in plan.trackers) if (!ids.contains(t.id)) t],
      );

  static Habit habit(String id) => all.expand((p) => p.habits).firstWhere((h) => h.id == id);
  static Tracker tracker(String id) => all.expand((p) => p.trackers).firstWhere((t) => t.id == id);

  static const all = [
    Plugin('Workouts', 'What you trained and for how long', 'dumbbell', habits: [
      Habit('cardio', 'Cardio', 'run'),
      Habit('stretch', 'Stretching', 'stretch'),
    ], trackers: [
      Tracker('workoutType', 'Workout', 'dumbbell', kind: TrackerKind.choice, options: ['Push Day', 'Pull Day', 'Leg Day', 'Full Body', 'Cardio', 'Sport', 'Yoga']),
      Tracker('activeMinutes', 'Active minutes', 'clock', unit: 'min', step: 5, max: 1440, goal: 30),
    ]),
    Plugin('Distance', 'Filled in when you track a walk, run or ride', 'walk', trackers: [
      Tracker('distance', 'Distance', 'walk', unit: 'km', step: 0.5, max: 500, goal: 3),
    ]),
    Plugin('Food diary', 'Protein, fibre, fruit and what you ate', 'food', trackers: [
      Tracker('proteinGrams', 'Protein', 'protein', unit: 'g', step: 5, max: 500, goal: 90),
      Tracker('fibreGrams', 'Fibre', 'veg', unit: 'g', step: 5, max: 200, goal: 25),
      Tracker('fruitVeg', 'Fruit and vegetables', 'veg', unit: 'portions', max: 30, goal: 5),
      Tracker('meals', 'What I ate', 'plate', kind: TrackerKind.text),
    ]),
    Plugin('Eating window', 'Hours between your last and first meal', 'clock', trackers: [
      Tracker('fasting', 'Overnight fast', 'clock', unit: 'h', step: 0.5, max: 24, first: 12, goal: 12),
    ]),
    Plugin('Body measurements', 'See change the scale misses', 'ruler', trackers: [
      Tracker('hips', 'Hips', 'ruler', unit: 'cm', step: 0.5, max: 250, first: 100),
      Tracker('chest', 'Chest', 'ruler', unit: 'cm', step: 0.5, max: 250, first: 100),
      Tracker('thigh', 'Thigh', 'ruler', unit: 'cm', step: 0.5, max: 150, first: 55),
      Tracker('arm', 'Upper arm', 'ruler', unit: 'cm', step: 0.5, max: 100, first: 32),
      Tracker('bodyFat', 'Body fat', 'percent', unit: '%', step: 0.5, max: 75, first: 25),
    ]),
    Plugin('Health', 'Pulse, blood pressure and medicine', 'heart', habits: [
      Habit('medicine', 'Took my medicine', 'pill'),
    ], trackers: [
      Tracker('pulse', 'Resting pulse', 'heart', unit: 'bpm', max: 250, first: 65),
      Tracker('systolic', 'Blood pressure, upper', 'heart', unit: 'mmHg', max: 300, first: 120),
      Tracker('diastolic', 'Blood pressure, lower', 'heart', unit: 'mmHg', max: 200, first: 80),
    ]),
    Plugin('Study and work', 'Focus time, coding and productivity', 'study', habits: [
      Habit('coding', 'Coding problem', 'code'),
    ], trackers: [
      Tracker('study', 'Study', 'study', unit: 'h', step: 0.5, max: 24, goal: 2),
      Tracker('productivity', 'Productivity, 1 to 5', 'gauge', max: 5, first: 3),
    ]),
    Plugin('Desk life', 'For days spent at a screen', 'gauge', habits: [
      Habit('posture', 'Desk stretch', 'stretch'),
      Habit('lunchwalk', 'Lunch away from the desk', 'plate'),
      Habit('logoff', 'Logged off on time', 'clock'),
    ], trackers: [
      Tracker('breaks', 'Breaks standing up', 'walk', max: 40, goal: 5),
    ]),
    Plugin('Reading', 'Minutes with a book', 'book', trackers: [
      Tracker('reading', 'Reading', 'book', unit: 'min', step: 5, max: 1440, goal: 20),
    ]),
    Plugin('Screen time', 'Less scrolling, fewer late snacks', 'phone', habits: [
      Habit('instagram', 'No Instagram', 'phone'),
      Habit('reels', 'No reels or shorts', 'video'),
      Habit('doom', 'No doom scrolling', 'scroll'),
    ], trackers: [
      Tracker('screen', 'Screen time', 'phone', unit: 'h', step: 0.5, max: 24, goal: 3, atMost: true),
    ]),
    Plugin('Self-control', 'No porn, no smoking. Asked about each evening', 'shield', habits: [
      Habit('smoke', 'No smoking', 'smoke'),
      Habit('adult', 'No porn', 'shield'),
    ], trackers: [
      Tracker('coffee', 'Coffee', 'coffee', unit: 'cups', max: 30, goal: 3, atMost: true),
    ]),
    Plugin('Mind and evening', 'Calm, daylight and a daily question', 'brain', habits: [
      Habit('daylight', 'Time outdoors', 'sun'),
    ], trackers: [
      Tracker('meditation', 'Meditation', 'brain', unit: 'min', step: 5, max: 600, goal: 10),
      Tracker('reflection', 'What helped you today?', 'pen', kind: TrackerKind.text),
    ]),
  ];
}
