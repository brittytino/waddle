import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'schedule.dart';

/// Something the user ticks off each day.
class Habit {
  final String id;
  final String label;
  final String icon;

  /// Weekdays it is planned for, 1 for Monday to 7 for Sunday.
  final List<int> days;

  const Habit(this.id, this.label, this.icon, {this.days = everyDay});

  static const everyDay = [1, 2, 3, 4, 5, 6, 7];

  /// Ticking one of these means you moved that day.
  static const moving = {'workout', 'cardio', 'walk', 'lift'};

  /// Things to stay away from. The app asks about these in the evening.
  static const avoiding = {'adult', 'doom', 'reels', 'instagram', 'smoke', 'alcohol'};

  Habit on(List<int> days) => Habit(id, label, icon, days: days);
  bool plannedOn(int weekday) => days.contains(weekday);

  /// A habit the user typed in themselves.
  factory Habit.custom(String label) =>
      Habit('custom-${DateTime.now().microsecondsSinceEpoch}', label.trim(), 'star');

  factory Habit.fromJson(Map<String, dynamic> j) =>
      Habit(j['id'] as String, j['label'] as String, j['icon'] as String? ?? 'star',
          days: (j['days'] as List?)?.cast<int>() ?? everyDay);

  Map<String, dynamic> toJson() => {'id': id, 'label': label, 'icon': icon, if (days.length < 7) 'days': days};

  IconData get iconData => iconNamed(icon);

  static const _icons = <String, IconData>{
    'dumbbell': LucideIcons.dumbbell,
    'walk': LucideIcons.footprints,
    'sugar': LucideIcons.candyOff,
    'food': LucideIcons.salad,
    'drink': LucideIcons.cupSoda,
    'protein': LucideIcons.beef,
    'veg': LucideIcons.carrot,
    'night': LucideIcons.moon,
    'alcohol': LucideIcons.wineOff,
    'plate': LucideIcons.utensils,
    'cook': LucideIcons.cookingPot,
    'run': LucideIcons.heartPulse,
    'stretch': LucideIcons.personStanding,
    'phone': LucideIcons.smartphone,
    'video': LucideIcons.clapperboard,
    'scroll': LucideIcons.mouse,
    'shield': LucideIcons.shieldCheck,
    'code': LucideIcons.code,
    'book': LucideIcons.bookOpen,
    'study': LucideIcons.graduationCap,
    'clock': LucideIcons.clock,
    'ruler': LucideIcons.ruler,
    'percent': LucideIcons.percent,
    'heart': LucideIcons.heartPulse,
    'pill': LucideIcons.pill,
    'smoke': LucideIcons.cigaretteOff,
    'coffee': LucideIcons.coffee,
    'pen': LucideIcons.notebookPen,
    'brain': LucideIcons.brain,
    'gauge': LucideIcons.gauge,
    'water': LucideIcons.glassWater,
    'bed': LucideIcons.bedDouble,
    'flame': LucideIcons.flame,
    'sun': LucideIcons.sun,
    'star': LucideIcons.star,
  };

  static IconData iconNamed(String name) => _icons[name] ?? LucideIcons.star;

  static const suggestions = [
    Habit('workout', 'Exercise', 'dumbbell'),
    Habit('sugar', 'No added sugar', 'sugar'),
    Habit('clean', 'No fast food', 'food'),
    Habit('drinks', 'No sugary drinks', 'drink'),
    Habit('protein', 'Protein each meal', 'protein'),
    Habit('veg', 'Vegetables twice', 'veg'),
    Habit('late', 'No late snacks', 'night'),
    Habit('walk', 'Walk after eating', 'walk'),
    Habit('portion', 'Smaller portions', 'plate'),
    Habit('cook', 'Home-cooked meals', 'cook'),
    Habit('alcohol', 'No alcohol', 'alcohol'),
  ];

  static const gainSuggestions = [
    Habit('lift', 'Lift weights', 'dumbbell'),
    Habit('meals3', 'Three full meals', 'plate'),
    Habit('snack', 'One extra snack', 'cook'),
    Habit('protein', 'Protein each meal', 'protein'),
    Habit('milk', 'Milk or a shake', 'drink'),
    Habit('walk', 'Walk after eating', 'walk'),
    Habit('veg', 'Vegetables twice', 'veg'),
    Habit('clean', 'No fast food', 'food'),
    Habit('sugar', 'No added sugar', 'sugar'),
    Habit('alcohol', 'No alcohol', 'alcohol'),
  ];
}

enum TrackerKind { number, choice, text }

/// Something the user writes down each day: an amount, one of a few options, or a sentence.
class Tracker {
  final String id;
  final String label;
  final String icon;
  final TrackerKind kind;
  final String unit;
  final double step;
  final double max;

  /// What the first tap on plus fills in.
  final double? first;

  /// Counts towards the score when set.
  final double? goal;

  /// The goal is a limit to stay under, not something to reach.
  final bool atMost;
  final List<String> options;

  const Tracker(this.id, this.label, this.icon,
      {this.kind = TrackerKind.number, this.unit = '', this.step = 1, this.max = 1000, this.first, this.goal, this.atMost = false, this.options = const []});

  factory Tracker.custom(String label, {String unit = '', double? goal, bool atMost = false}) => Tracker(
        'custom-${DateTime.now().microsecondsSinceEpoch}', label.trim(), 'star',
        unit: unit.trim(), goal: goal, atMost: atMost, max: 1000000,
        // About ten taps to the goal.
        step: goal == null || goal <= 15 ? 1 : (goal / 10).roundToDouble(),
      );

  factory Tracker.fromJson(Map<String, dynamic> j) => Tracker(
        j['id'] as String, j['label'] as String, j['icon'] as String? ?? 'star',
        kind: TrackerKind.values.asNameMap()[j['kind']] ?? TrackerKind.number,
        unit: j['unit'] as String? ?? '',
        step: (j['step'] as num? ?? 1).toDouble(),
        max: (j['max'] as num? ?? 1000).toDouble(),
        first: (j['first'] as num?)?.toDouble(),
        goal: (j['goal'] as num?)?.toDouble(),
        atMost: j['atMost'] as bool? ?? false,
        options: [for (final o in j['options'] as List? ?? const []) o as String],
      );

  Map<String, dynamic> toJson() => {
        'id': id, 'label': label, 'icon': icon, 'kind': kind.name, 'unit': unit, 'step': step, 'max': max,
        'first': first, 'goal': goal, 'atMost': atMost, 'options': options,
      };

  Tracker withGoal(double? goal) =>
      Tracker(id, label, icon, kind: kind, unit: unit, step: step, max: max, first: first, goal: goal, atMost: atMost, options: options);

  IconData get iconData => Habit.iconNamed(icon);

  bool kept(double? value) => goal != null && value != null && (atMost ? value <= goal! : value >= goal!);

  String format(double v) {
    final n = NumberFormat('#,##0.##', 'en').format(v);
    return unit.isEmpty ? n : '$n $unit';
  }

  /// "Goal 8,000" or "Up to 2,000", or null without a goal.
  String? get goalText => goal == null ? null : '${atMost ? 'Up to' : 'Goal'} ${format(goal!)}';
}

/// What one person tracks and aims for. A target of null means it is not tracked.
/// Each logged day keeps its own copy, so changing the plan never rewrites the past.
class Plan {
  final List<Habit> habits;
  final int? steps;
  final double? water;
  final double? sleep;
  final int? calories;
  final bool waist;

  /// Trackers added by plugins or made by the user.
  final List<Tracker> trackers;

  /// The week: what is planned on which days and when. May be empty.
  final List<Slot> slots;

  /// Aiming to gain weight. Turns the calorie limit into a goal to reach.
  final bool gain;

  const Plan({this.habits = const [], this.trackers = const [], this.slots = const [], this.steps, this.water, this.sleep, this.calories, this.waist = false, this.gain = false});

  static final starter = Plan(habits: Habit.suggestions.sublist(0, 3), steps: 8000, water: 2.5, sleep: 7);
  static final gainStarter = Plan(habits: Habit.gainSuggestions.sublist(0, 3), water: 2.5, sleep: 8, gain: true);

  factory Plan.decode(String? source) {
    if (source == null || source.isEmpty) return starter;
    try {
      final j = jsonDecode(source) as Map<String, dynamic>;
      return Plan(
        habits: [for (final h in j['habits'] as List? ?? const []) Habit.fromJson(h as Map<String, dynamic>)],
        steps: (j['steps'] as num?)?.toInt(),
        water: (j['water'] as num?)?.toDouble(),
        sleep: (j['sleep'] as num?)?.toDouble(),
        calories: (j['calories'] as num?)?.toInt(),
        waist: j['waist'] as bool? ?? false,
        gain: j['gain'] as bool? ?? false,
        slots: [for (final s in j['slots'] as List? ?? const []) Slot.fromJson(s as Map<String, dynamic>)],
        trackers: [for (final t in j['trackers'] as List? ?? const []) Tracker.fromJson(t as Map<String, dynamic>)],
      );
    } catch (_) {
      return starter;
    }
  }

  String encode() => jsonEncode({
        'habits': [for (final h in habits) h.toJson()],
        'steps': steps,
        'water': water,
        'sleep': sleep,
        'calories': calories,
        'waist': waist,
        'gain': gain,
        'trackers': [for (final t in trackers) t.toJson()],
        if (slots.isNotEmpty) 'slots': [for (final s in slots) s.toJson()],
      });

  Plan copyWith({
    List<Habit>? habits,
    int? Function()? steps,
    double? Function()? water,
    double? Function()? sleep,
    int? Function()? calories,
    bool? waist,
    bool? gain,
    List<Tracker>? trackers,
    List<Slot>? slots,
  }) =>
      Plan(
        habits: habits ?? this.habits,
        steps: steps == null ? this.steps : steps(),
        water: water == null ? this.water : water(),
        sleep: sleep == null ? this.sleep : sleep(),
        calories: calories == null ? this.calories : calories(),
        waist: waist ?? this.waist,
        gain: gain ?? this.gain,
        trackers: trackers ?? this.trackers,
        slots: slots ?? this.slots,
      );

  bool has(String id) => habits.any((h) => h.id == id) || trackers.any((t) => t.id == id);

  /// Weekdays with something active planned. All of them when nothing is.
  Set<int> get movingDays {
    if (slots.isNotEmpty) return {for (final s in slots) ...s.days};
    final days = {for (final h in habits) if (Habit.moving.contains(h.id)) ...h.days};
    return days.isEmpty ? {...Habit.everyDay} : days;
  }

  /// A lighter version for the first week back: at most two habits plus the
  /// things to avoid, and half of every amount to reach.
  Plan get eased {
    final first = [...habits.where((h) => Habit.moving.contains(h.id)), ...habits.where((h) => !Habit.moving.contains(h.id) && !Habit.avoiding.contains(h.id))];
    return copyWith(
      habits: [...first.take(2), ...habits.where((h) => Habit.avoiding.contains(h.id))],
      steps: () => steps == null ? null : (steps! / 1000).ceil() * 500,
      trackers: [for (final t in trackers) t.goal == null || t.atMost ? t : t.withGoal((t.goal! / t.step / 2).ceil() * t.step)],
    );
  }

  /// The built-in trackers that are switched on, then the added ones.
  List<Tracker> get allTrackers => [
        if (water != null) Tracker('water', 'Water', 'water', unit: 'L', step: 0.25, max: 10, goal: water),
        if (steps != null) Tracker('steps', 'Steps', 'walk', step: 500, max: 100000, goal: steps!.toDouble()),
        if (sleep != null) Tracker('sleep', 'Sleep last night', 'bed', unit: 'h', step: 0.5, max: 24, first: sleep, goal: sleep),
        if (calories != null) Tracker('calories', 'Calories', 'flame', step: 50, max: 20000, goal: calories!.toDouble(), atMost: !gain),
        if (waist) const Tracker('waist', 'Waist', 'ruler', unit: 'cm', step: 0.5, max: 250, first: 90),
        ...trackers,
      ];
}
