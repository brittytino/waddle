import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/companion.dart';
import '../core/dates.dart';
import '../core/plan.dart';
import '../core/plugins.dart';
import '../core/theme.dart';
import '../data/providers.dart';
import '../widgets/common.dart';
import '../widgets/depth.dart';
import '../widgets/penguin.dart';
import 'body_form.dart';
import 'plan_form.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _draft = BodyDraft();
  Plan? _edited;
  final _picked = <int>{};

  Plan get _plan => _edited ?? _suggested;

  static const _struggles = [
    (label: 'I go to the gym for a week, then stop', habits: ['workout', 'lift'], trackers: <String>[], settings: <String, String>{}),
    (label: 'I sit at a desk all day', habits: ['lunchwalk'], trackers: ['breaks'], settings: {'desk_breaks': 'true'}),
    (label: 'I scroll for hours', habits: ['doom'], trackers: ['screen'], settings: <String, String>{}),
    (label: 'I watch porn and want to stop', habits: ['adult'], trackers: <String>[], settings: <String, String>{}),
    (label: 'I go to bed too late', habits: <String>[], trackers: <String>[], settings: {'night_reminder_enabled': 'true'}),
    (label: 'I smoke', habits: ['smoke'], trackers: <String>[], settings: <String, String>{}),
  ];

  /// A starting plan for the chosen goal and the things picked above.
  Plan get _suggested {
    var plan = _draft.gaining ? Plan.gainStarter : Plan.starter;
    for (final i in _picked) {
      final s = _struggles[i];
      plan = plan.copyWith(
        habits: [
          // The gym three times a week. Every day is how it ends after one.
          for (final h in plan.habits) s.habits.contains(h.id) && (h.id == 'workout' || h.id == 'lift') ? h.on(const [1, 3, 5]) : h,
          for (final id in s.habits) if (id != 'lift' && !plan.has(id) && !(id == 'workout' && plan.has('lift'))) Plugin.habit(id),
        ],
        trackers: [...plan.trackers, for (final id in s.trackers) if (!plan.has(id)) Plugin.tracker(id)],
      );
    }
    return plan;
  }

  int _step = 0;
  bool _busy = false;

  Future<void> _finish() async {
    setState(() => _busy = true);
    final journal = ref.read(journalProvider);
    await ref.read(remindersProvider).askPermission();
    await journal.set({..._draft.toSettings(), for (final i in _picked) ..._struggles[i].settings, 'plan': _plan.encode(), 'onboarding_completed': 'true'});
    // The starting weight is the first weigh-in. The router then opens the Today screen.
    await journal.edit(todayIso, (d) => d.copyWith(weightKg: Value(_draft.startKg)));
  }

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final pages = <Widget>[
      Column(
        children: [
          const SizedBox(height: 30),
          const TiltCard(maxTilt: 0.3, child: Penguin(Mood.ready, size: 190)),
          const SizedBox(height: 34),
          Text('Start again. As often as you need', textAlign: TextAlign.center, style: display(35)),
          const SizedBox(height: 16),
          Text(
            'Waddle helps you lose or gain weight, and gets you moving again after a break. No account. Your data stays on this phone.',
            textAlign: TextAlign.center,
            style: body(18, color: muted),
          ),
          const SizedBox(height: 26),
          Text(
            'Waddle is not medical advice. If you are pregnant, have a health condition or have had an eating disorder, talk to a doctor before changing your weight.',
            textAlign: TextAlign.center,
            style: body(15, color: muted),
          ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('You and your goal', style: display(30)),
          const SizedBox(height: 18),
          BodyForm(draft: _draft, onChanged: () => setState(() {})),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('What trips you up?', style: display(30)),
          const SizedBox(height: 8),
          Text('Pick what sounds like you. It decides what Waddle asks about.', style: body(17, color: muted)),
          const SizedBox(height: 18),
          for (final (i, s) in _struggles.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Semantics(
                button: true,
                selected: _picked.contains(i),
                child: Slab(
                  color: _picked.contains(i) ? AppColors.yellow : Theme.of(context).colorScheme.surfaceContainer,
                  side: _picked.contains(i) ? AppColors.side(AppColors.yellow) : Theme.of(context).colorScheme.outlineVariant,
                  radius: 20,
                  down: _picked.contains(i),
                  onTap: () => setState(() {
                    _picked.contains(i) ? _picked.remove(i) : _picked.add(i);
                    _edited = null;
                  }),
                  child: Row(children: [
                    Icon(_picked.contains(i) ? LucideIcons.circleCheckBig : LucideIcons.circle, color: _picked.contains(i) ? AppColors.ink : muted),
                    const SizedBox(width: 14),
                    Expanded(child: Text(s.label, style: display(19, color: _picked.contains(i) ? AppColors.ink : null))),
                  ]),
                ),
              ),
            ),
        ],
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your daily plan', style: display(30)),
          const SizedBox(height: 18),
          PlanForm(plan: _plan.copyWith(gain: _draft.gaining), body: (kg: _draft.startKg, cm: _draft.heightCm), onChanged: (p) => setState(() => _edited = p)),
        ],
      ),
    ];

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) => didPop ? null : setState(() => _step--),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    for (var i = 0; i < pages.length; i++)
                      Expanded(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          height: 10,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: i <= _step ? [AppColors.red, AppColors.yellow, AppColors.blue, AppColors.green][i] : Theme.of(context).colorScheme.surfaceContainer,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  key: ValueKey(_step),
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                  child: Entrance(child: pages[_step]),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Row(
                  children: [
                    if (_step > 0) ...[
                      Expanded(child: SolidButton('Back', color: AppColors.cream, onTap: _busy ? null : () => setState(() => _step--))),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      flex: 2,
                      child: SolidButton(
                        ['Get started', 'Next', 'Next', 'Start day one'][_step],
                        onTap: _busy || (_step == 1 && _draft.problem != null) ? null : () => _step < 3 ? setState(() => _step++) : _finish(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
