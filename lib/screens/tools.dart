import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/companion.dart';
import '../core/dates.dart';
import '../core/haptics.dart';
import '../core/movement.dart';
import '../core/theme.dart';
import '../data/database.dart';
import '../data/providers.dart';
import '../services/reminders.dart';
import '../widgets/common.dart';
import '../widgets/depth.dart';
import '../widgets/penguin.dart';

/// Work in blocks and get up in between.
class FocusScreen extends ConsumerStatefulWidget {
  const FocusScreen({super.key});

  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen> {
  final _task = TextEditingController();
  int _minutes = 25;
  Session? _done;
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _settle();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || ref.read(profileProvider).value?.liveFocus == null) return;
      setState(() {});
      _settle();
    });
  }

  bool _settling = false;
  Future<void> _settle({bool stop = false}) async {
    if (_settling) return;
    _settling = true;
    final s = await ref.read(journalProvider).settleFocus(stop: stop);
    _settling = false;
    if (s != null && mounted) setState(() => _done = s);
  }

  @override
  void dispose() {
    _tick.cancel();
    _task.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final live = ref.watch(profileProvider).value?.liveFocus;
    final blocks = [for (final s in ref.watch(sessionsProvider).value ?? const <Session>[]) if (s.kind == 'focus' && s.date == todayIso) s];
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final left = live == null ? 0 : (live.minutes * 60 - clock().difference(live.start).inSeconds).clamp(0, 99999);

    return Scaffold(
      appBar: AppBar(title: const Text('Focus')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Panel(
            color: AppColors.violet,
            child: Column(children: [
              if (live != null) ...[
                Text(live.task.isEmpty ? 'One thing at a time' : live.task, textAlign: TextAlign.center, style: display(22, color: Colors.white)),
                const SizedBox(height: 10),
                Text(clockText(left), style: display(72, color: Colors.white)),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(7),
                  child: LinearProgressIndicator(value: 1 - left / (live.minutes * 60), minHeight: 14, color: AppColors.yellow, backgroundColor: const Color(0x33FFFFFF)),
                ),
                const SizedBox(height: 12),
                Text('You can lock the phone. Waddle tells you when it is over.', textAlign: TextAlign.center, style: body(15, color: Colors.white)),
                const SizedBox(height: 16),
                SolidButton('Stop', color: AppColors.cream, onTap: () => _settle(stop: true)),
              ] else ...[
                Text(_done == null ? 'What are you working on?' : 'Block done. Get up now', textAlign: TextAlign.center, style: display(24, color: Colors.white)),
                const SizedBox(height: 14),
                if (_done != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Text(deskTips[blocks.length % deskTips.length], textAlign: TextAlign.center, style: body(17, color: Colors.white, weight: FontWeight.w600)),
                  ),
                TextField(
                  controller: _task,
                  maxLength: 60,
                  style: body(17, color: AppColors.ink),
                  buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
                  decoration: InputDecoration(hintText: 'Fix the login bug', hintStyle: body(17, color: const Color(0xFF4A4F5C)), filled: true, fillColor: AppColors.cream),
                ),
                const SizedBox(height: 14),
                Wrap(spacing: 8, alignment: WrapAlignment.center, children: [
                  for (final m in [15, 25, 50, 90])
                    ChoiceChip(label: Text('$m min'), selected: _minutes == m, onSelected: (_) => setState(() => _minutes = m)),
                ]),
                const SizedBox(height: 14),
                SolidButton('Start', icon: LucideIcons.play, onTap: () {
                  setState(() => _done = null);
                  ref.read(journalProvider).startFocus(_minutes, _task.text.trim());
                }),
              ],
            ]),
          ),
          const SizedBox(height: 18),
          Text(blocks.isEmpty ? 'No blocks yet today' : '${blocks.length} ${blocks.length == 1 ? 'block' : 'blocks'} today, ${clockText(blocks.fold(0, (a, s) => a + s.seconds))}', style: display(20)),
          for (final s in blocks.reversed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(LucideIcons.check),
              title: Text((s.info['task'] as String? ?? '').isEmpty ? 'Focus block' : s.info['task'] as String, style: body(17, weight: FontWeight.w600)),
              trailing: Text(clockText(s.seconds), style: body(15, color: muted)),
            ),
        ],
      ),
    );
  }
}

/// What an avoided habit is called while the urge is there.
const urges = {
  'adult': 'Porn',
  'doom': 'Scrolling',
  'reels': 'Reels or shorts',
  'instagram': 'Instagram',
  'smoke': 'Smoking',
  'alcohol': 'Drinking',
  'snack-urge': 'Snacking',
};

/// What sets it off, and what to change next time.
const triggers = {
  'In bed with the phone': 'Charge the phone outside the bedroom tonight.',
  'Bored': 'Decide now what you do instead the next time you are bored.',
  'Stressed': 'Walk for ten minutes first, then decide.',
  'Lonely': 'Call or message someone before you open anything else.',
  'Tired': 'Tired is a reason to sleep, not to scroll. Go to bed earlier tonight.',
  'Saw something online': 'Unfollow or mute the account it came from.',
};

/// The trigger that shows up most, once there are at least three slips.
({String trigger, int times, int of})? topTrigger(Iterable<Session> urges) {
  final count = <String, int>{};
  for (final s in urges) {
    final t = s.info['trigger'] as String?;
    if (!s.won && t != null && t.isNotEmpty) count[t] = (count[t] ?? 0) + 1;
  }
  final all = count.values.fold(0, (a, b) => a + b);
  if (all < 3) return null;
  final top = count.entries.reduce((a, b) => b.value > a.value ? b : a);
  return top.value < 2 ? null : (trigger: top.key, times: top.value, of: all);
}

/// Asks what set it off and writes the slip down. Returns the trigger.
Future<String?> recordSlip(BuildContext context, WidgetRef ref, String what, {String? date, int seconds = 0}) async {
  final trigger = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (c) => SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text('What set it off?', style: display(24)),
            const SizedBox(height: 4),
            Text('Nobody sees this but you. It helps to spot the pattern.', style: body(16)),
            const SizedBox(height: 10),
            for (final t in triggers.keys)
              ListTile(contentPadding: EdgeInsets.zero, title: Text(t, style: body(18, weight: FontWeight.w600)), trailing: const Icon(LucideIcons.chevronRight, size: 18), onTap: () => Navigator.pop(c, t)),
          ]),
        ),
      ),
    ),
  );
  if (trigger == null) return null;
  final now = clock();
  await ref.read(journalProvider).addSession(Session(
        startedAt: now.millisecondsSinceEpoch, kind: 'urge', date: date ?? isoOf(now), seconds: seconds, metres: 0, kcal: 0,
        data: jsonEncode({'what': what, 'won': false, 'trigger': trigger}),
      ));
  return trigger;
}

/// Ten minutes between wanting to and doing it.
class UrgeScreen extends ConsumerStatefulWidget {
  const UrgeScreen({super.key});

  @override
  ConsumerState<UrgeScreen> createState() => _UrgeScreenState();
}

class _UrgeScreenState extends ConsumerState<UrgeScreen> with SingleTickerProviderStateMixin {
  static const _length = 600;
  late final _breath = AnimationController(vsync: this, duration: const Duration(seconds: 10));
  String? _what;
  DateTime? _start;
  Timer? _tick;
  String? _result;
  bool _won = false;

  static const _instead = [
    'Put the phone face down and leave the room.',
    'Do ten push-ups or squats. Slowly.',
    'Splash cold water on your face.',
    'Fill a glass of water and finish it.',
    'Open a window and look outside for a minute.',
    'Message a friend about something else.',
  ];

  @override
  void dispose() {
    _breath.dispose();
    _tick?.cancel();
    super.dispose();
  }

  void _begin(String what) {
    setState(() {
      _what = what;
      _start = clock();
    });
    if (!reduceMotion(context)) _breath.repeat();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => mounted ? setState(() {}) : null);
  }

  void _end(String result, bool won) {
    _breath.stop();
    _tick?.cancel();
    setState(() {
      _result = result;
      _won = won;
    });
  }

  Future<void> _passed() async {
    final now = clock();
    await ref.read(journalProvider).addSession(Session(
          startedAt: _start!.millisecondsSinceEpoch, kind: 'urge', date: isoOf(now), seconds: now.difference(_start!).inSeconds, metres: 0, kcal: 0,
          data: jsonEncode({'what': _what, 'won': true}),
        ));
    Haptics.tap();
    _end('It passed without you giving in. The next one is easier to recognise.', true);
  }

  Future<void> _slipped() async {
    final t = await recordSlip(context, ref, _what!, seconds: clock().difference(_start!).inSeconds);
    if (t != null) _end('Written down. One slip does not undo the days before it.\n\n${triggers[t]}', false);
  }

  @override
  Widget build(BuildContext context) {
    final days = ref.watch(daysProvider).value ?? const <DayLog>[];
    final plan = ref.watch(profileProvider).value?.plan;
    final past = [for (final s in ref.watch(sessionsProvider).value ?? const <Session>[]) if (s.kind == 'urge') s];
    final top = topTrigger(past);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    final Widget content;
    if (_result != null) {
      content = Column(children: [
        const SizedBox(height: 24),
        Penguin(_won ? Mood.cheering : Mood.ready, size: 170),
        const SizedBox(height: 24),
        Text(_won ? 'Well done' : 'Carry on from here', style: display(32)),
        const SizedBox(height: 12),
        Text(_result!, textAlign: TextAlign.center, style: body(18)),
        const SizedBox(height: 28),
        SolidButton('Done', color: AppColors.green, onTap: () => context.pop()),
      ]);
    } else if (_what != null) {
      final gone = clock().difference(_start!).inSeconds;
      final left = (_length - gone).clamp(0, _length);
      content = Column(children: [
        AnimatedBuilder(
          animation: _breath,
          builder: (context, _) {
            // Four seconds in, six seconds out.
            final t = _breath.value;
            final size = t < 0.4 ? Curves.easeInOut.transform(t / 0.4) : 1 - Curves.easeInOut.transform((t - 0.4) / 0.6);
            return SizedBox(
              height: 250,
              child: Center(
                child: Container(
                  width: 170 + 70 * size,
                  height: 170 + 70 * size,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: Color.lerp(AppColors.blue, AppColors.green, size)),
                  child: Center(child: Text(reduceMotion(context) ? 'Breathe slowly' : t < 0.4 ? 'Breathe in' : 'Breathe out', textAlign: TextAlign.center, style: display(22, color: AppColors.ink))),
                ),
              ),
            );
          },
        ),
        Text(clockText(left), style: display(48)),
        const SizedBox(height: 6),
        Text(left == 0 ? 'Ten minutes. Still want to?' : 'Wait this long before you decide.', textAlign: TextAlign.center, style: body(17, color: muted)),
        const SizedBox(height: 20),
        Panel(color: AppColors.yellow, child: Text(_instead[(gone ~/ 45) % _instead.length], textAlign: TextAlign.center, style: display(21, color: AppColors.ink))),
        const SizedBox(height: 20),
        SolidButton('It passed', icon: LucideIcons.check, color: AppColors.green, onTap: _passed),
        const SizedBox(height: 12),
        SolidButton('Walk it off', icon: LucideIcons.footprints, color: AppColors.blue, onTap: () => context.push('/track/walk')),
        const SizedBox(height: 6),
        TextButton(onPressed: _slipped, child: Text('I gave in', style: body(16, color: muted, weight: FontWeight.w600))),
      ]);
    } else {
      final own = [for (final k in urges.keys) if (plan?.has(k) ?? false) k];
      final shown = {...own, 'adult', 'doom', 'snack-urge'};
      content = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('What do you feel like doing?', style: display(26)),
        const SizedBox(height: 6),
        Text('Do not fight it. Give it ten minutes and see if it is still there.', style: body(16, color: muted)),
        const SizedBox(height: 16),
        for (final k in shown)
          Padding(padding: const EdgeInsets.only(bottom: 12), child: SolidButton(urges[k]!, color: AppColors.blue, onTap: () => _begin(k))),
        if (own.isNotEmpty || past.isNotEmpty) ...[
          const SizedBox(height: 10),
          Tile(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('How it is going', style: display(20)),
              for (final k in own)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(children: [
                    Expanded(child: Text(plan!.habits.firstWhere((h) => h.id == k).label, style: body(16))),
                    Text(switch (cleanDays(days, k)) { 1 => '1 day', final n => '$n days' }, style: display(18)),
                  ]),
                ),
              const SizedBox(height: 10),
              Text('Urges that passed: ${past.where((s) => s.won).length}', style: body(16)),
              if (top != null) ...[
                const SizedBox(height: 10),
                Text('"${top.trigger}" set off ${top.times} of ${top.of} slips. ${triggers[top.trigger] ?? ''}', style: body(16, weight: FontWeight.w600)),
              ],
            ]),
          ),
        ],
        const SizedBox(height: 16),
        Tile(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Block porn on the whole phone', style: display(20)),
            const SizedBox(height: 6),
            Text(
              'Android can do this without an app. Open Settings, search for "Private DNS", choose the option with a host name and paste this one. It is a free filter from Cloudflare.',
              style: body(16, color: muted),
            ),
            const SizedBox(height: 12),
            SolidButton('Copy $_filter', icon: LucideIcons.copy, color: AppColors.cream, onTap: () async {
              await Clipboard.setData(const ClipboardData(text: _filter));
              if (context.mounted) showNote(context, 'Copied.');
            }),
          ]),
        ),
        const SizedBox(height: 16),
        Text('If it feels out of control or gets in the way of your life, a doctor or therapist can help. This is common.', style: body(15, color: muted)),
      ]);
    }
    return Scaffold(
      appBar: AppBar(title: Text(_what == null ? 'Urge help' : urges[_what]!)),
      body: Celebration(burst: _won, child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 28), child: content)),
    );
  }

  static const _filter = 'family.cloudflare-dns.com';
}
