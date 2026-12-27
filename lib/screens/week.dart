import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/dates.dart';
import '../core/movement.dart';
import '../core/schedule.dart';
import '../core/theme.dart';
import '../data/database.dart';
import '../data/providers.dart';
import '../widgets/common.dart';
import 'move.dart';

const _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
const _short = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String daysText(List<int> days) => days.length == 7 ? 'Every day' : [for (final d in [...days]..sort()) _short[d - 1]].join(', ');

Future<int?> pickMinute(BuildContext context, int from) async {
  final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: from ~/ 60, minute: from % 60));
  return t == null ? null : t.hour * 60 + t.minute;
}

/// Today's turns on the first screen, each one easy to start, move or skip.
class DayPlanCard extends ConsumerWidget {
  const DayPlanCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    final sessions = ref.watch(sessionsProvider).value;
    if (profile == null || sessions == null) return const SizedBox();
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final iso = todayIso;
    final turns = turnsOn(profile, iso, sessions);
    final none = profile.plan.slots.isEmpty && turns.isEmpty;
    return Tile(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text(none ? 'When do you move?' : 'Today', style: display(23))),
            if (!none) TextButton(onPressed: () => context.push('/week'), child: const Text('My week')),
          ]),
          if (none) ...[
            const SizedBox(height: 4),
            Text('Set your usual times, such as a walk in the morning and the gym in the evening. Any day can be changed with a tap.', style: body(16, color: muted)),
            const SizedBox(height: 14),
            SolidButton('Set up my week', icon: LucideIcons.calendarClock, color: AppColors.green, onTap: () => context.push('/week')),
          ] else ...[
            if (turns.isEmpty) Text('Nothing planned today.', style: body(16, color: muted)),
            for (final t in turns) _TurnRow(t, iso),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4)),
                onPressed: () async {
                  final s = await editSlot(context, null, oneDay: true);
                  if (s != null) await ref.read(journalProvider).changeDay(iso, (d) => d.plus(s));
                },
                icon: const Icon(LucideIcons.plus, size: 18),
                label: const Text('Something extra today'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TurnRow extends ConsumerWidget {
  final Turn t;
  final String iso;

  const _TurnRow(this.t, this.iso);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final (_, icon, color) = kinds[t.slot.kind]!;
    final off = t.skipped || t.movedTo != null;
    final now = clock().hour * 60 + clock().minute;
    final state = t.done != null
        ? 'Done, ${clockText(t.done!.seconds)}'
        : t.skipped
            ? 'Skipped'
            : t.movedTo != null
                ? 'Moved to ${DateFormat('EEEE').format(dateOf(t.movedTo!))}'
                : '${timeText(t.minute)}${t.changed ? ', changed for today' : t.minute < now ? ', still open' : ''}';
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: off ? Theme.of(context).colorScheme.outlineVariant : color,
          child: Icon(t.done != null ? LucideIcons.check : icon, size: 21, color: AppColors.ink),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: InkWell(
            onTap: t.done != null ? () => context.push('/session/${t.done!.startedAt}') : () => _change(context, ref),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.slot.label, style: body(17, weight: FontWeight.w700).copyWith(decoration: off ? TextDecoration.lineThrough : null)),
              Text(state, style: body(15, color: muted)),
            ]),
          ),
        ),
        if (t.done == null) ...[
          IconButton(tooltip: 'Change ${t.slot.label}', onPressed: () => _change(context, ref), icon: const Icon(LucideIcons.calendarClock, size: 21)),
          if (!off)
            IconButton.filled(
              tooltip: 'Start ${t.slot.label}',
              style: IconButton.styleFrom(backgroundColor: color, foregroundColor: AppColors.ink, minimumSize: const Size(48, 48)),
              onPressed: () => startKind(context, ref, t.slot.kind, t.slot.label),
              icon: const Icon(LucideIcons.play, size: 21),
            ),
        ],
      ]),
    );
  }

  void _change(BuildContext context, WidgetRef ref) {
    final journal = ref.read(journalProvider);
    final now = clock().hour * 60 + clock().minute;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (c) {
        Widget option(IconData icon, String text, Future<void> Function() act) => ListTile(
              leading: Icon(icon, size: 21),
              title: Text(text, style: body(17, weight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(c);
                act();
              },
            );
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(padding: const EdgeInsets.fromLTRB(18, 4, 18, 6), child: Text('${t.slot.label}, today only', style: display(22))),
              option(LucideIcons.circleCheck, 'I did it without tracking', () => logByHand(context, ref, t.slot.kind, t.slot.label)),
              for (final (name, at) in partsOfDay)
                if (at > now && partOf(at) != partOf(t.minute)) option(name == 'evening' ? LucideIcons.moon : LucideIcons.sun, 'This $name, ${timeText(at)}'.replaceFirst('This midday', 'At midday'), () => journal.changeDay(iso, (d) => d.timed(t.slot.id, at))),
              option(LucideIcons.clock, 'Another time today', () async {
                final m = await pickMinute(context, t.minute);
                if (m != null) await journal.changeDay(iso, (d) => d.timed(t.slot.id, m));
              }),
              if (t.movedTo == null && !t.skipped) option(LucideIcons.arrowRight, 'Tomorrow instead', () => journal.moveTurn(t, iso, isoOf(addDays(dateOf(iso), 1)))),
              if (!t.skipped) option(LucideIcons.x, 'Skip it today', () => journal.changeDay(iso, (d) => d.add.any((s) => s.id == t.slot.id) ? d.minus(t.slot.id) : d.skipped(t.slot.id))),
              if (t.changed || t.skipped) option(LucideIcons.undo2, 'Back to the usual plan', () => journal.changeDay(iso, (d) => d.reset(t.slot.id))),
            ]),
          ),
        );
      },
    );
  }
}

void startKind(BuildContext context, WidgetRef ref, String kind, String label) {
  if (kind == 'gym') {
    context.push('/gym');
  } else if (kind == 'sport') {
    logByHand(context, ref, kind, label);
  } else {
    context.push('/track/$kind');
  }
}

/// Saves something that was not recorded: only how long it took.
Future<void> logByHand(BuildContext context, WidgetRef ref, String kind, String label) async {
  final minutes = await showDialog<int>(
    context: context,
    builder: (c) => SimpleDialog(
      title: Text('$label: how long?'),
      children: [
        for (final n in [10, 20, 30, 45, 60, 90, 120])
          SimpleDialogOption(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13), onPressed: () => Navigator.pop(c, n), child: Text('$n minutes', style: body(17))),
      ],
    ),
  );
  if (minutes == null) return;
  final days = ref.read(daysProvider).value ?? const [];
  final kg = days.map((d) => d.weightKg).nonNulls.lastOrNull ?? ref.read(profileProvider).value?.startKg ?? 70;
  final now = clock();
  await ref.read(journalProvider).addSession(Session(
        startedAt: now.subtract(Duration(minutes: minutes)).millisecondsSinceEpoch,
        kind: kind, date: isoOf(now), seconds: minutes * 60, metres: 0, kcal: kcalFor(kind, kg: kg, seconds: minutes * 60),
        data: jsonEncode({'name': label, 'manual': true}),
      ));
}

/// The usual week.
class WeekScreen extends ConsumerWidget {
  const WeekScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    if (profile == null) return const Loading();
    final plan = profile.plan;
    final journal = ref.read(journalProvider);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final slots = [...plan.slots]..sort((a, b) => a.minute.compareTo(b.minute));
    Future<void> save(List<Slot> s) => journal.savePlan(plan.copyWith(slots: s));

    return Scaffold(
      appBar: AppBar(title: const Text('My week')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Text('Your usual times. Add as many a day as you like. On the day itself you can still switch morning and evening, or move it to tomorrow.', style: body(16, color: muted)),
          const SizedBox(height: 16),
          for (final s in slots)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Tile(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: kinds[s.kind]!.$3, child: Icon(kinds[s.kind]!.$2, size: 20, color: AppColors.ink)),
                  title: Text(s.label, style: display(18)),
                  subtitle: Text('${daysText(s.days)} at ${timeText(s.minute)}', style: body(15, color: muted)),
                  onTap: () async {
                    final n = await editSlot(context, s);
                    if (n != null) await save([for (final x in plan.slots) x.id == s.id ? n : x]);
                  },
                  trailing: IconButton(tooltip: 'Remove ${s.label}', icon: const Icon(LucideIcons.trash2, size: 19), onPressed: () => save([for (final x in plan.slots) if (x.id != s.id) x])),
                ),
              ),
            ),
          const SizedBox(height: 6),
          SolidButton('Add a time', icon: LucideIcons.plus, color: AppColors.green, onTap: () async {
            final n = await editSlot(context, null);
            if (n != null) await save([...plan.slots, n]);
          }),
          const SizedBox(height: 24),
          Text('Quick picks', style: display(21)),
          const SizedBox(height: 4),
          for (final (kind, label, usual, days, minute) in slotIdeas)
            if (!plan.slots.any((s) => s.label == label))
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                leading: Icon(kinds[kind]!.$2, size: 21),
                title: Text(label, style: body(17, weight: FontWeight.w600)),
                subtitle: Text(usual, style: body(15, color: muted)),
                trailing: const Icon(LucideIcons.plus, size: 19),
                onTap: () => save([...plan.slots, Slot.make(kind, label, days, minute)]),
              ),
          const SizedBox(height: 18),
          Tile(
            padding: EdgeInsets.zero,
            child: Column(children: [
              SwitchListTile(
                title: Text('Remind me before each one', style: body(17, weight: FontWeight.w600)),
                value: profile.slotReminders,
                onChanged: (v) async {
                  if (v) await ref.read(remindersProvider).askPermission();
                  await journal.set({'slot_reminders': '$v'});
                },
              ),
              if (profile.slotReminders)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(spacing: 8, children: [
                      for (final m in [0, 15, 30, 60])
                        ChoiceChip(label: Text(m == 0 ? 'On time' : '$m min before'), selected: profile.slotLead == m, onSelected: (_) => journal.set({'slot_lead': '$m'})),
                    ]),
                  ),
                ),
            ]),
          ),
        ],
      ),
    );
  }
}

/// Makes or changes one entry. Returns null when nothing was chosen.
Future<Slot?> editSlot(BuildContext context, Slot? old, {bool oneDay = false}) {
  var kind = old?.kind ?? 'walk';
  var days = {...?old?.days ?? (oneDay ? null : const [1, 3, 5])};
  var minute = old?.minute ?? 18 * 60;
  final label = TextEditingController(text: old?.label ?? '');
  return showModalBottomSheet<Slot>(
    context: context,
    isScrollControlled: true,
    builder: (c) => StatefulBuilder(
      builder: (c, set) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(22, 22, 22, 22 + MediaQuery.viewInsetsOf(c).bottom),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(oneDay ? 'Only today' : 'Every week', style: display(24)),
            const SizedBox(height: 14),
            Wrap(spacing: 8, children: [
              for (final MapEntry(:key, :value) in kinds.entries)
                ChoiceChip(avatar: Icon(value.$2, size: 17), showCheckmark: false, label: Text(value.$1), selected: kind == key, onSelected: (_) => set(() => kind = key)),
            ]),
            const SizedBox(height: 10),
            Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
              for (final (name, at) in partsOfDay) ChoiceChip(label: Text('${name[0].toUpperCase()}${name.substring(1)}'), selected: minute == at, onSelected: (_) => set(() => minute = at)),
              ActionChip(
                avatar: const Icon(LucideIcons.clock, size: 17),
                label: Text(timeText(minute)),
                onPressed: () async {
                  final m = await pickMinute(c, minute);
                  if (m != null) set(() => minute = m);
                },
              ),
            ]),
            if (!oneDay) ...[
              const SizedBox(height: 14),
              MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.2,
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  for (var d = 1; d <= 7; d++)
                    Semantics(
                      button: true,
                      selected: days.contains(d),
                      label: weekdayNames[d - 1],
                      excludeSemantics: true,
                      child: InkResponse(
                        onTap: () => set(() => days.contains(d) ? days.remove(d) : days.add(d)),
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: days.contains(d) ? AppColors.green : Theme.of(c).colorScheme.outlineVariant,
                          child: Text(_letters[d - 1], style: display(16, color: days.contains(d) ? AppColors.ink : Theme.of(c).colorScheme.onSurface)),
                        ),
                      ),
                    ),
                ]),
              ),
            ],
            const SizedBox(height: 14),
            TextField(controller: label, textCapitalization: TextCapitalization.sentences, maxLength: 30, decoration: InputDecoration(hintText: _name(kind, minute), counterText: '')),
            const SizedBox(height: 16),
            SolidButton('Save', icon: LucideIcons.check, color: AppColors.green, onTap: !oneDay && days.isEmpty
                ? null
                : () {
                    final text = label.text.trim().isEmpty ? _name(kind, minute) : label.text.trim();
                    Navigator.pop(c, old?.copyWith(kind: kind, label: text, days: days.toList()..sort(), minute: minute) ?? Slot.make(kind, text, days.toList()..sort(), minute));
                  }),
          ]),
        ),
      ),
    ),
  );
}

const weekdayNames = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

String _name(String kind, int minute) {
  final part = partOf(minute);
  return '${part[0].toUpperCase()}${part.substring(1)} ${kinds[kind]!.$1.toLowerCase()}';
}
