import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/logic.dart';
import '../core/profile.dart';
import '../core/theme.dart';
import '../core/units.dart';
import '../data/providers.dart';
import '../widgets/common.dart';
import '../widgets/weight_wheel.dart';

/// Name, height, start and goal. Any weight works, in kilograms or pounds.
class BodyDraft {
  String name;
  String reason;
  WeightUnit unit;
  double heightCm;
  double startKg;
  double goalKg;

  BodyDraft({this.name = '', this.reason = '', this.unit = WeightUnit.kg, this.heightCm = 170, this.startKg = 80, this.goalKg = 72});

  BodyDraft.of(Profile p)
      : name = p.name, reason = p.reason, unit = p.unit, heightCm = p.heightCm, startKg = p.startKg, goalKg = p.goalKg;

  bool get gaining => goalKg > startKg;

  /// Why these numbers cannot be used, or null when they are fine.
  String? get problem {
    if ((goalKg - startKg).abs() < 0.05) return 'Your goal is the same as your starting weight. Move one of them.';
    final highest = highestGainKg(heightCm);
    if (gaining && goalKg > highest + 0.05) {
      return 'That is more than this app will plan a gain to for your height. The highest is ${unit.format((highest * 10).floor() / 10)}.';
    }
    final lowest = lowestHealthyKg(heightCm);
    // Someone who is underweight may aim below the healthy range on the way up.
    if (!gaining && goalKg < lowest - 0.05) {
      return 'That goal is below a healthy weight for your height. The lowest this app will plan for is ${unit.format((lowest * 10).ceil() / 10)}.';
    }
    return null;
  }

  Map<String, String> toSettings() => {
        'user_name': name.trim(),
        'manifesto_text': reason.trim(),
        'weight_unit': unit.name,
        'height_cm': '$heightCm',
        'start_weight_kg': '$startKg',
        'target_weight_kg': '$goalKg',
      };
}

class BodyForm extends StatefulWidget {
  final BodyDraft draft;
  final VoidCallback onChanged;

  const BodyForm({super.key, required this.draft, required this.onChanged});

  @override
  State<BodyForm> createState() => _BodyFormState();
}

class _BodyFormState extends State<BodyForm> {
  late final _name = TextEditingController(text: widget.draft.name);
  late final _reason = TextEditingController(text: widget.draft.reason);

  @override
  void dispose() {
    _name.dispose();
    _reason.dispose();
    super.dispose();
  }

  void _set(VoidCallback change) {
    setState(change);
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.draft;
    final imperial = d.unit == WeightUnit.lb;
    final inches = (d.heightCm / 2.54).round();
    final problem = d.problem;
    const gap = SizedBox(height: 14);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _name,
          maxLength: 24,
          buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Your name (optional)'),
          onChanged: (v) => d.name = v,
        ),
        gap,
        SegmentedButton<WeightUnit>(
          segments: const [
            ButtonSegment(value: WeightUnit.kg, label: Text('Kilograms')),
            ButtonSegment(value: WeightUnit.lb, label: Text('Pounds')),
          ],
          selected: {d.unit},
          onSelectionChanged: (s) => _set(() => d.unit = s.first),
        ),
        gap,
        Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Height', style: display(19)),
              const SizedBox(height: 8),
              Stepper3D(
                label: 'height',
                value: Text(imperial ? '${inches ~/ 12} ft ${inches % 12} in' : '${d.heightCm.round()} cm', style: display(28)),
                onMinus: d.heightCm <= 120 ? null : () => _set(() => d.heightCm = imperial ? (inches - 1) * 2.54 : d.heightCm.roundToDouble() - 1),
                onPlus: d.heightCm >= 230 ? null : () => _set(() => d.heightCm = imperial ? (inches + 1) * 2.54 : d.heightCm.roundToDouble() + 1),
              ),
              Slider(value: d.heightCm.clamp(120, 230), min: 120, max: 230, onChanged: (v) => _set(() => d.heightCm = v.roundToDouble())),
            ],
          ),
        ),
        gap,
        Panel(
          color: AppColors.red,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Starting weight', style: display(20, color: AppColors.ink)),
              WeightWheel(key: ValueKey(('start', d.unit)), kg: d.startKg, unit: d.unit, onChanged: (v) => _set(() => d.startKg = v)),
            ],
          ),
        ),
        gap,
        Panel(
          color: AppColors.green,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Goal weight', style: display(20, color: AppColors.ink)),
              WeightWheel(key: ValueKey(('goal', d.unit)), kg: d.goalKg, unit: d.unit, onChanged: (v) => _set(() => d.goalKg = v)),
            ],
          ),
        ),
        gap,
        Text(
          problem ??
              (d.gaining
              ? 'That is ${d.unit.format(d.goalKg - d.startKg)} to gain. At a steady quarter percent a week, about ${_weeks(d)} weeks.'
              : 'That is ${d.unit.format(d.startKg - d.goalKg)} to lose. At a steady half percent a week, about ${_weeks(d)} weeks.'),
          style: body(16, weight: FontWeight.w600, color: problem == null ? null : Theme.of(context).colorScheme.error),
        ),
        gap,
        TextField(
          controller: _reason,
          minLines: 2,
          maxLines: 4,
          maxLength: 200,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Why are you doing this? (optional)'),
          onChanged: (v) => d.reason = v,
        ),
      ],
    );
  }

  static int _weeks(BodyDraft d) {
    var kg = d.startKg;
    var weeks = 0;
    while ((d.gaining ? kg < d.goalKg : kg > d.goalKg) && weeks < 999) {
      kg *= d.gaining ? 1.0025 : 0.995;
      weeks++;
    }
    return weeks;
  }
}

class BodyScreen extends ConsumerStatefulWidget {
  const BodyScreen({super.key});

  @override
  ConsumerState<BodyScreen> createState() => _BodyScreenState();
}

class _BodyScreenState extends ConsumerState<BodyScreen> {
  BodyDraft? _draft;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).value;
    if (profile == null) return const Loading();
    final draft = _draft ??= BodyDraft.of(profile);
    return Scaffold(
      appBar: AppBar(title: const Text('You and your goal')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 40),
        children: [
          BodyForm(draft: draft, onChanged: () => setState(() {})),
          const SizedBox(height: 14),
          SolidButton(
            'Save',
            onTap: draft.problem != null
                ? null
                : () async {
                    await ref.read(journalProvider).set(draft.toSettings());
                    if (context.mounted) context.pop();
                  },
          ),
        ],
      ),
    );
  }
}
