import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/companion.dart';
import '../core/haptics.dart';
import '../core/logic.dart';
import '../core/plan.dart';
import '../core/plugins.dart';
import '../core/theme.dart';
import '../data/database.dart';
import '../data/providers.dart';
import '../widgets/common.dart';

final _text = body;

/// Choose habits and daily goals. Used in the first-run setup and from settings.
class PlanForm extends StatelessWidget {
  final Plan plan;
  final ValueChanged<Plan> onChanged;

  /// For working out calories.
  final ({double kg, double cm}) body;

  const PlanForm({super.key, required this.plan, required this.onChanged, required this.body});

  Future<void> _addOwn(BuildContext context) async {
    final label = await showDialog<String>(context: context, builder: (_) => const _HabitDialog());
    if (label != null) onChanged(plan.copyWith(habits: [...plan.habits, Habit.custom(label)]));
  }

  void _toggle(Habit h) {
    Haptics.tick();
    onChanged(plan.copyWith(habits: plan.has(h.id) ? plan.habits.where((x) => x.id != h.id).toList() : [...plan.habits, h]));
  }

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final offered = plan.gain ? Habit.gainSuggestions : Habit.suggestions;
    final own = plan.habits.where((h) => !offered.any((s) => s.id == h.id));
    String litres(double v) => v.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Habits', style: display(22)),
        const SizedBox(height: 4),
        Text('Pick a few you can really keep. Three to five is plenty.', style: _text(16, color: muted)),
        const SizedBox(height: 14),
        Panel(
          color: AppColors.blue,
          padding: const EdgeInsets.all(16),
          child: TileGrid(children: [
            for (final h in [...offered, ...own]) HabitTile(label: h.label, icon: h.iconData, done: plan.has(h.id), onTap: () => _toggle(h)),
            HabitTile(label: 'Add your own', icon: LucideIcons.plus, done: false, onTap: () => _addOwn(context)),
          ]),
        ),
        for (final h in plan.habits.where((h) => Habit.moving.contains(h.id)))
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Tile(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${h.label}: which days?', style: display(18)),
                const SizedBox(height: 4),
                Text('Only these days count as missed.', style: _text(15, color: muted)),
                const SizedBox(height: 10),
                Wrap(spacing: 7, runSpacing: 7, children: [
                  for (var day = 1; day <= 7; day++)
                    FilterChip(
                      label: Text(weekdayName(day).substring(0, 3)),
                      showCheckmark: false,
                      selected: h.plannedOn(day),
                      onSelected: (on) {
                        final days = {...h.days, if (on) day}..removeWhere((d) => !on && d == day);
                        if (days.isEmpty) return;
                        onChanged(plan.copyWith(habits: [for (final x in plan.habits) x.id == h.id ? h.on(days.toList()..sort()) : x]));
                      },
                    ),
                ]),
              ]),
            ),
          ),
        const SizedBox(height: 28),
        Text('Daily goals', style: display(22)),
        const SizedBox(height: 4),
        Text('Switch off anything you do not want to track.', style: _text(16, color: muted)),
        const SizedBox(height: 14),
        _Goal(
          label: 'Water',
          value: plan.water == null ? null : '${litres(plan.water!)} L',
          onSwitch: (on) => onChanged(plan.copyWith(water: () => on ? 2.5 : null)),
          onStep: (s) => onChanged(plan.copyWith(water: () => (plan.water! + s * 0.25).clamp(0.5, 6))),
        ),
        _Goal(
          label: 'Steps',
          value: plan.steps?.toString(),
          onSwitch: (on) => onChanged(plan.copyWith(steps: () => on ? 8000 : null)),
          onStep: (s) => onChanged(plan.copyWith(steps: () => (plan.steps! + s * 500).clamp(1000, 40000))),
        ),
        _Goal(
          label: 'Sleep',
          value: plan.sleep == null ? null : '${litres(plan.sleep!)} h',
          onSwitch: (on) => onChanged(plan.copyWith(sleep: () => on ? 7 : null)),
          onStep: (s) => onChanged(plan.copyWith(sleep: () => (plan.sleep! + s * 0.5).clamp(4, 12))),
        ),
        _Goal(
          label: 'Calories',
          hint: plan.gain ? 'Reach at least this many a day' : 'Stay at or under this many a day',
          value: plan.calories?.toString(),
          onSwitch: (on) => onChanged(plan.copyWith(calories: () => on ? (plan.gain ? 2600 : 2000) : null)),
          // Fewer than 1200 a day should only happen with a doctor involved.
          onStep: (s) => onChanged(plan.copyWith(calories: () => (plan.calories! + s * 50).clamp(1200, 5000))),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            icon: const Icon(LucideIcons.calculator, size: 18),
            label: const Text('Work out my calories'),
            onPressed: () async {
              final kcal = await showDialog<int>(context: context, builder: (_) => _CalorieDialog(kg: body.kg, cm: body.cm, gain: plan.gain));
              if (kcal != null) onChanged(plan.copyWith(calories: () => kcal.clamp(1200, 5000)));
            },
          ),
        ),
        for (final t in plan.trackers)
          if (t.kind == TrackerKind.number && t.goal != null)
            _Goal(
              label: t.label,
              hint: t.atMost ? 'Stay at or under' : null,
              value: t.format(t.goal!),
              onSwitch: (_) => onChanged(plan.copyWith(trackers: plan.trackers.where((x) => x.id != t.id).toList())),
              onStep: (s) => onChanged(plan.copyWith(trackers: [
                for (final x in plan.trackers) x.id == t.id ? x.withGoal((x.goal! + s * x.step).clamp(x.step, x.max)) : x,
              ])),
            ),
        Tile(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: SwitchListTile(
            title: Text('Waist', style: display(18)),
            subtitle: Text('Measure it now and then. It is not part of the score.', style: _text(14, color: muted)),
            value: plan.waist,
            onChanged: (v) => onChanged(plan.copyWith(waist: v)),
          ),
        ),
        const SizedBox(height: 28),
        Text('Plugins', style: display(22)),
        const SizedBox(height: 4),
        Text('Ready-made extras. Switch on a whole set, or open it and pick single items.', style: _text(16, color: muted)),
        const SizedBox(height: 14),
        for (final p in Plugin.all) _PluginCard(p, plan, onChanged),
        for (final t in plan.trackers.where((t) => t.id.startsWith('custom-')))
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Tile(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: SwitchListTile(
                secondary: Icon(t.iconData),
                title: Text(t.label, style: display(18)),
                subtitle: Text(t.goalText ?? 'Your own tracker', style: _text(14, color: muted)),
                value: true,
                onChanged: (_) => onChanged(plan.copyWith(trackers: plan.trackers.where((x) => x.id != t.id).toList())),
              ),
            ),
          ),
        SolidButton('Make your own tracker', icon: LucideIcons.plus, color: AppColors.green, onTap: () async {
          final t = await showDialog<Tracker>(context: context, builder: (_) => const _TrackerDialog());
          if (t != null) onChanged(plan.copyWith(trackers: [...plan.trackers, t]));
        }),
      ],
    );
  }
}

class _Goal extends StatelessWidget {
  final String label;
  final String? hint;
  final String? value;
  final ValueChanged<bool> onSwitch;
  final ValueChanged<int> onStep;

  const _Goal({required this.label, this.hint, required this.value, required this.onSwitch, required this.onStep});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Tile(
          padding: const EdgeInsets.fromLTRB(6, 4, 6, 4),
          child: Column(
            children: [
              SwitchListTile(
                title: Text(label, style: display(18)),
                subtitle: hint == null ? null : Text(hint!, style: body(14, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                value: value != null,
                onChanged: onSwitch,
              ),
              if (value != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                  child: Stepper3D(label: label, value: Text(value!, style: display(26)), onMinus: () => onStep(-1), onPlus: () => onStep(1)),
                ),
            ],
          ),
        ),
      );
}

class _PluginCard extends StatelessWidget {
  final Plugin plugin;
  final Plan plan;
  final ValueChanged<Plan> onChanged;

  const _PluginCard(this.plugin, this.plan, this.onChanged);

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final used = plugin.usedIn(plan);
    final total = plugin.ids.length;
    Widget item(String id, String label, String icon, String kind, Plan Function() add, Plan Function() remove) => CheckboxListTile(
          secondary: Icon(Habit.iconNamed(icon), size: 20),
          title: Text(label, style: body(16, weight: FontWeight.w600)),
          subtitle: Text(kind, style: body(14, color: muted)),
          value: plan.has(id),
          onChanged: (on) => onChanged(on! ? add() : remove()),
        );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Tile(
        padding: EdgeInsets.zero,
        child: ExpansionTile(
          shape: const Border(),
          leading: Icon(Habit.iconNamed(plugin.icon), color: used > 0 ? Theme.of(context).colorScheme.primary : muted),
          title: Text(plugin.name, style: display(18)),
          subtitle: Text(used == 0 || used == total ? plugin.about : '$used of $total switched on', style: body(14, color: muted)),
          trailing: Semantics(
            label: plugin.name,
            child: Switch(
              value: used > 0,
              onChanged: (on) {
                Haptics.tick();
                onChanged(on ? plugin.addTo(plan) : plugin.removeFrom(plan));
              },
            ),
          ),
          children: [
            for (final h in plugin.habits)
              item(h.id, h.label, h.icon, 'Tick off each day', () => plan.copyWith(habits: [...plan.habits, h]),
                  () => plan.copyWith(habits: plan.habits.where((x) => x.id != h.id).toList())),
            for (final t in plugin.trackers)
              item(t.id, t.label, t.icon, t.goalText ?? switch (t.kind) { TrackerKind.number => 'An amount', TrackerKind.choice => 'Pick one', TrackerKind.text => 'A short note' },
                  () => plan.copyWith(trackers: [...plan.trackers, t]), () => plan.copyWith(trackers: plan.trackers.where((x) => x.id != t.id).toList())),
          ],
        ),
      ),
    );
  }
}

class _TrackerDialog extends StatefulWidget {
  const _TrackerDialog();

  @override
  State<_TrackerDialog> createState() => _TrackerDialogState();
}

class _TrackerDialogState extends State<_TrackerDialog> {
  final _name = TextEditingController();
  final _unit = TextEditingController();
  final _goal = TextEditingController();
  bool _atMost = false;
  String? _nameError;
  String? _goalError;

  @override
  void dispose() {
    _name.dispose();
    _unit.dispose();
    _goal.dispose();
    super.dispose();
  }

  void _submit() {
    final typed = _goal.text.trim().replaceAll(',', '.');
    final goal = double.tryParse(typed);
    setState(() {
      _nameError = _name.text.trim().isEmpty ? 'Give it a name' : null;
      _goalError = typed.isNotEmpty && (goal == null || goal <= 0 || goal > 1000000) ? 'Enter a number above 0, or leave this empty' : null;
    });
    if (_nameError == null && _goalError == null) {
      Navigator.pop(context, Tracker.custom(_name.text, unit: _unit.text, goal: goal, atMost: _atMost));
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Your own tracker'),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _name, autofocus: true, maxLength: 28, decoration: InputDecoration(labelText: 'Name', errorText: _nameError)),
            const SizedBox(height: 6),
            TextField(controller: _unit, maxLength: 10, decoration: const InputDecoration(labelText: 'Unit, like min or cups (optional)')),
            const SizedBox(height: 6),
            TextField(
              controller: _goal,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: 'Daily goal (optional)', errorText: _goalError, errorMaxLines: 2),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('The goal is a limit'),
              value: _atMost,
              onChanged: (v) => setState(() => _atMost = v),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(onPressed: _submit, child: const Text('Add')),
        ],
      );
}

class _HabitDialog extends StatefulWidget {
  const _HabitDialog();

  @override
  State<_HabitDialog> createState() => _HabitDialogState();
}

class _HabitDialogState extends State<_HabitDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    if (_text.text.trim().isNotEmpty) Navigator.pop(context, _text.text.trim());
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: const Text('Your own habit'),
        content: TextField(
          controller: _text,
          autofocus: true,
          maxLength: 28,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'For example: No bread at dinner'),
          onSubmitted: (_) => _submit(),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(onPressed: _submit, child: const Text('Add')),
        ],
      );
}

class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    if (profile == null) return const Loading();
    var kg = profile.startKg;
    for (final d in ref.watch(daysProvider).value ?? const <DayLog>[]) {
      kg = d.weightKg ?? kg;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Your plan and plugins')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 40),
        children: [
          PlanForm(plan: profile.plan, body: (kg: kg, cm: profile.heightCm), onChanged: ref.read(journalProvider).savePlan),
          const SizedBox(height: 14),
          Text('Changes count from today. Days you already logged keep their score.', style: body(15, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 20),
          SolidButton('Done', onTap: () => context.pop()),
        ],
      ),
    );
  }
}

class _CalorieDialog extends StatefulWidget {
  final double kg;
  final double cm;
  final bool gain;

  const _CalorieDialog({required this.kg, required this.cm, required this.gain});

  @override
  State<_CalorieDialog> createState() => _CalorieDialogState();
}

class _CalorieDialogState extends State<_CalorieDialog> {
  int _age = 28;
  bool _male = true;
  double _activity = 1.375;

  @override
  Widget build(BuildContext context) {
    final kcal = caloriesFor(kg: widget.kg, cm: widget.cm, age: _age, male: _male, activity: _activity, gain: widget.gain);
    return AlertDialog(
      title: const Text('Your calories'),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Age', style: display(16)),
          const SizedBox(height: 6),
          Stepper3D(label: 'age', value: Text('$_age', style: display(24)), onMinus: _age <= 18 ? null : () => setState(() => _age--), onPlus: _age >= 90 ? null : () => setState(() => _age++)),
          const SizedBox(height: 14),
          Wrap(spacing: 8, children: [
            for (final (label, male) in const [('Male', true), ('Female', false)])
              ChoiceChip(label: Text(label), selected: _male == male, onSelected: (_) => setState(() => _male = male)),
          ]),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final (label, a) in const [('Desk all day', 1.2), ('1 to 3 workouts a week', 1.375), ('4 or more', 1.55)])
              ChoiceChip(label: Text(label), selected: _activity == a, onSelected: (_) => setState(() => _activity = a)),
          ]),
          const SizedBox(height: 16),
          Text('$kcal kcal a day', style: display(26)),
          Text(widget.gain ? 'About 10% above what you burn.' : 'About 15% below what you burn.', style: body(15)),
          Text('An estimate (Mifflin-St Jeor). Let the scale correct it after two weeks.', style: body(14, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(context, kcal), child: const Text('Use this')),
      ],
    );
  }
}
