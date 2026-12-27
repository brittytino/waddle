import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/dates.dart';
import '../core/haptics.dart';
import '../core/plan.dart';
import '../core/theme.dart';
import '../data/database.dart';
import '../data/providers.dart';
import '../widgets/common.dart';
import '../widgets/depth.dart';
import '../widgets/weight_wheel.dart';

/// Everything about one day. Each change is saved straight away.
class LogScreen extends ConsumerWidget {
  final String date;

  const LogScreen({super.key, required this.date});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    final days = ref.watch(daysProvider).value;
    if (profile == null || days == null) return const Loading();
    final day = ref.watch(dayProvider(date));
    final journal = ref.read(journalProvider);
    final plan = date == todayIso ? profile.todayPlan : day.dayPlan;
    final logged = days.any((d) => d.date == date);

    // The most recent weight before this day is the best place to start the wheel.
    double suggested = profile.startKg;
    for (final d in days) {
      if (d.weightKg != null && d.date.compareTo(date) <= 0) suggested = d.weightKg!;
    }

    void edit(DayLog Function(DayLog) change) => journal.edit(date, change);

    final panels = <Widget>[
      Panel(
        color: AppColors.red,
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: Text('Weight', style: display(23, color: AppColors.ink))),
                if (day.weightKg != null)
                  TextButton(
                    onPressed: () => edit((d) => d.copyWith(weightKg: const Value(null))),
                    child: Text('Remove', style: body(15, color: AppColors.ink, weight: FontWeight.w600)),
                  ),
              ],
            ),
            if (day.weightKg == null)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: SolidButton('Add weight', icon: LucideIcons.scale, onTap: () => edit((d) => d.copyWith(weightKg: Value(suggested)))),
              )
            else
              WeightWheel(
                key: ValueKey((date, profile.unit)),
                kg: day.weightKg!,
                unit: profile.unit,
                onChanged: (kg) => edit((d) => d.copyWith(weightKg: Value(kg))),
              ),
          ],
        ),
      ),
      if (plan.habits.isNotEmpty)
        Panel(
          color: AppColors.blue,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Habits', style: display(23, color: AppColors.ink)),
              const SizedBox(height: 14),
              TileGrid(children: [
                for (final h in plan.habits.where((h) => h.plannedOn(dateOf(date).weekday)))
                  HabitTile(label: h.label, icon: h.iconData, done: day.done.contains(h.id), onTap: () => journal.toggleHabit(date, h.id)),
              ]),
            ],
          ),
        ),
      for (final t in plan.allTrackers)
        switch (t.kind) {
          TrackerKind.number => NumberTracker(tracker: t, date: date),
          TrackerKind.choice => _Choice(tracker: t, selected: day.answer(t.id), onPick: (v) => edit((d) => d.withAnswer(t.id, v))),
          TrackerKind.text => Tile(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.label, style: display(18)),
                  const SizedBox(height: 10),
                  _Notes(
                    key: ValueKey((date, t.id)),
                    hint: 'Write a line or two',
                    initial: day.answer(t.id) ?? '',
                    onSave: (v) => edit((d) => d.withAnswer(t.id, v.isEmpty ? null : v)),
                  ),
                ],
              ),
            ),
        },
      _Tracker(
        icon: LucideIcons.shieldCheck,
        label: 'Cravings resisted',
        value: '${day.cravingsResistedCount}',
        onMinus: day.cravingsResistedCount == 0 ? null : () => edit((d) => d.copyWith(cravingsResistedCount: (d.cravingsResistedCount - 1).clamp(0, 99))),
        onPlus: () => edit((d) => d.copyWith(cravingsResistedCount: (d.cravingsResistedCount + 1).clamp(0, 99))),
      ),
      Tile(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('How did it feel?', style: display(19)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final (i, (icon, label)) in _moods.indexed)
                  Semantics(
                    selected: day.mood == i + 1,
                    child: IconButton(
                      tooltip: label,
                      iconSize: 32,
                      onPressed: () {
                        Haptics.tick();
                        edit((d) => d.copyWith(mood: d.mood == i + 1 ? 0 : i + 1));
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: day.mood == i + 1 ? AppColors.yellow : null,
                        foregroundColor: day.mood == i + 1 ? AppColors.ink : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      icon: Icon(icon),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            _Notes(key: ValueKey(date), initial: day.notes ?? '', onSave: (t) => edit((d) => d.copyWith(notes: Value(t.isEmpty ? null : t)))),
          ],
        ),
      ),
      Tile(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: SwitchListTile(
          title: Text('Rest day', style: display(18)),
          subtitle: Text('Ill, travelling or worn out? Only water and sleep count.', style: body(14, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          value: day.restDay,
          onChanged: (v) => edit((d) => d.copyWith(restDay: v)),
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(friendlyDate(date)),
            Text(logged ? 'Score ${day.score} · saved' : 'Nothing logged yet', style: body(14, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
        toolbarHeight: 68,
        actions: [
          IconButton(
            tooltip: 'Previous day',
            icon: const Icon(LucideIcons.chevronLeft),
            onPressed: () => context.pushReplacement('/log/${isoOf(addDays(dateOf(date), -1))}'),
          ),
          IconButton(
            tooltip: 'Next day',
            icon: const Icon(LucideIcons.chevronRight),
            onPressed: date.compareTo(todayIso) >= 0 ? null : () => context.pushReplacement('/log/${isoOf(addDays(dateOf(date), 1))}'),
          ),
          if (logged)
            IconButton(
              tooltip: 'Delete this day',
              icon: const Icon(LucideIcons.trash2, size: 20),
              onPressed: () async {
                final sure = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: const Text('Delete this day?'),
                    content: Text('Everything logged for ${friendlyDate(date).toLowerCase()} will be gone.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Keep it')),
                      TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
                    ],
                  ),
                );
                if (sure != true) return;
                await journal.deleteDay(date);
                if (context.mounted) context.pop();
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 40),
        children: [
          for (final (i, p) in panels.indexed) Padding(padding: const EdgeInsets.only(bottom: 14), child: Entrance(index: i, child: p)),
        ],
      ),
    );
  }

  static const _moods = [
    (LucideIcons.angry, 'Awful'),
    (LucideIcons.frown, 'Hard'),
    (LucideIcons.meh, 'Okay'),
    (LucideIcons.smile, 'Good'),
    (LucideIcons.laugh, 'Great'),
  ];
}

String _trim(double v) => v.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');

/// Plus, minus and type-in for one amount.
class NumberTracker extends ConsumerWidget {
  final Tracker tracker;
  final String date;

  const NumberTracker({super.key, required this.tracker, required this.date});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = tracker;
    final value = ref.watch(dayProvider(date)).number(t.id);
    void save(double? Function(double? now) change) =>
        ref.read(journalProvider).edit(date, (d) => d.withNumber(t.id, change(d.number(t.id))));

    return _Tracker(
      icon: t.iconData,
      label: t.label,
      goal: t.goalText,
      reached: t.kept(value),
      value: value == null ? 'Not set' : t.format(value),
      onMinus: value == null ? null : () => save((v) => v == null || v <= 0 || (v <= t.step && !t.atMost) ? null : (v - t.step).clamp(0, t.max)),
      onPlus: () {
        var first = t.first ?? t.step;
        // Measurements start from the last one taken.
        if (t.goal == null && t.first != null) {
          for (final d in ref.read(daysProvider).value ?? const <DayLog>[]) {
            if (d.date.compareTo(date) < 0) first = d.number(t.id) ?? first;
          }
        }
        save((v) => v == null ? first : (v + t.step).clamp(0, t.max));
      },
      onType: () async {
        final typed = await askNumber(context, title: t.unit.isEmpty ? t.label : '${t.label} (${t.unit})', initial: value == null ? '' : _trim(value), min: 0, max: t.max);
        if (typed != null) save((_) => typed);
      },
    );
  }
}

class _Choice extends StatelessWidget {
  final Tracker tracker;
  final String? selected;
  final ValueChanged<String?> onPick;

  const _Choice({required this.tracker, required this.selected, required this.onPick});

  @override
  Widget build(BuildContext context) => Tile(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tracker.label, style: display(18)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                // Keeps an answer from an older version visible even if it is no longer offered.
                for (final o in {...tracker.options, if (selected != null) selected!})
                  ChoiceChip(label: Text(o), selected: o == selected, onSelected: (on) => onPick(on ? o : null)),
              ],
            ),
          ],
        ),
      );
}

class _Tracker extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? goal;
  final bool reached;
  final String value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  final VoidCallback? onType;

  const _Tracker({required this.icon, required this.label, this.goal, this.reached = false, required this.value, required this.onMinus, required this.onPlus, this.onType});

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Tile(
      child: Column(
        children: [
          Row(
            children: [
              Icon(reached ? LucideIcons.circleCheckBig : icon, size: 20, color: reached ? AppColors.green : muted),
              const SizedBox(width: 10),
              Expanded(child: Text(label, style: display(18))),
              if (goal != null) Text(goal!, style: body(14, color: muted)),
            ],
          ),
          const SizedBox(height: 10),
          Stepper3D(
            label: label,
            onMinus: onMinus,
            onPlus: onPlus,
            value: onType == null
                ? FittedBox(child: Text(value, style: display(27)))
                : TextButton(
                    onPressed: onType,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: FittedBox(child: Text(value, style: display(27, color: Theme.of(context).colorScheme.onSurface)))),
                        const SizedBox(width: 8),
                        Icon(LucideIcons.pencil, size: 15, color: muted),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Notes extends StatefulWidget {
  final String initial;
  final String hint;
  final ValueChanged<String> onSave;

  const _Notes({super.key, this.hint = 'Notes for this day', required this.initial, required this.onSave});

  @override
  State<_Notes> createState() => _NotesState();
}

class _NotesState extends State<_Notes> {
  late final _text = TextEditingController(text: widget.initial);
  late String _saved = widget.initial;

  void _save() {
    final t = _text.text.trim();
    if (t == _saved) return;
    _saved = t;
    widget.onSave(t);
  }

  @override
  void deactivate() {
    _save();
    super.deactivate();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
        onFocusChange: (focused) => focused ? null : _save(),
        child: TextField(
          controller: _text,
          minLines: 2,
          maxLines: 6,
          maxLength: 1000,
          buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
          textCapitalization: TextCapitalization.sentences,
          onTapOutside: (_) => FocusScope.of(context).unfocus(),
          decoration: InputDecoration(hintText: widget.hint, fillColor: Theme.of(context).colorScheme.surface),
        ),
      );
}

/// Asks for a number between [min] and [max]. Null when cancelled.
Future<double?> askNumber(BuildContext context, {required String title, required String initial, required double min, required double max}) =>
    showDialog<double>(context: context, builder: (_) => _NumberDialog(title: title, initial: initial, min: min, max: max));

class _NumberDialog extends StatefulWidget {
  final String title;
  final String initial;
  final double min;
  final double max;

  const _NumberDialog({required this.title, required this.initial, required this.min, required this.max});

  @override
  State<_NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends State<_NumberDialog> {
  late final _text = TextEditingController(text: widget.initial);
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final v = double.tryParse(_text.text.trim().replaceAll(',', '.'));
    if (v == null || v < widget.min || v > widget.max) {
      setState(() => _error = 'Enter a number from ${_trim(widget.min)} to ${_trim(widget.max)}');
    } else {
      Navigator.pop(context, v);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.title),
        content: TextField(
          controller: _text,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(errorText: _error),
          onSubmitted: (_) => _submit(),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(onPressed: _submit, child: const Text('Save')),
        ],
      );
}
