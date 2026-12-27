import 'dart:convert';

import '../data/database.dart';
import 'dates.dart';
import 'plan.dart';
import 'profile.dart';

// A week of planned activity, and the changes a real day makes to it.

/// Something planned at a time on some weekdays: a morning walk, an evening at the gym.
class Slot {
  final String id;

  /// walk, run, ride, gym or sport.
  final String kind;
  final String label;
  final List<int> days;

  /// Minutes after midnight.
  final int minute;

  const Slot(this.id, this.kind, this.label, this.days, this.minute);

  factory Slot.make(String kind, String label, List<int> days, int minute) => Slot('s${DateTime.now().microsecondsSinceEpoch}', kind, label, days, minute);

  factory Slot.fromJson(Map<String, dynamic> j) => Slot(j['id'] as String, j['kind'] as String, j['label'] as String, (j['days'] as List).cast<int>(), j['at'] as int);

  Map<String, dynamic> toJson() => {'id': id, 'kind': kind, 'label': label, 'days': days, 'at': minute};

  Slot copyWith({String? kind, String? label, List<int>? days, int? minute}) => Slot(id, kind ?? this.kind, label ?? this.label, days ?? this.days, minute ?? this.minute);
}

/// One slot on one date, after changes.
typedef Turn = ({Slot slot, int minute, bool changed, bool skipped, String? movedTo, Session? done});

String timeText(int minute) => '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';

const partsOfDay = [('morning', 7 * 60), ('midday', 12 * 60 + 30), ('evening', 18 * 60 + 30)];

String partOf(int minute) => minute < 11 * 60 ? 'morning' : minute < 17 * 60 ? 'afternoon' : 'evening';

/// Changes for one date, stored as JSON under `day_<date>`:
/// `at` new times, `skip` left out, `to` moved to another date, `add` only on this date.
class DayChange {
  final Map<String, int> at;
  final Set<String> skip;
  final Map<String, String> to;
  final List<Slot> add;

  const DayChange({this.at = const {}, this.skip = const {}, this.to = const {}, this.add = const []});

  static String key(String iso) => 'day_$iso';

  factory DayChange.of(Profile profile, String iso) {
    final raw = profile.values[key(iso)] ?? '';
    if (raw.isEmpty) return const DayChange();
    final j = jsonDecode(raw) as Map<String, dynamic>;
    return DayChange(
      at: (j['at'] as Map<String, dynamic>? ?? const {}).cast<String, int>(),
      skip: {...(j['skip'] as List? ?? const []).cast<String>()},
      to: (j['to'] as Map<String, dynamic>? ?? const {}).cast<String, String>(),
      add: [for (final s in j['add'] as List? ?? const []) Slot.fromJson(s as Map<String, dynamic>)],
    );
  }

  String encode() => jsonEncode({'at': at, 'skip': skip.toList(), 'to': to, 'add': [for (final s in add) s.toJson()]});

  DayChange _without(String id) => DayChange(at: {...at}..remove(id), skip: {...skip}..remove(id), to: {...to}..remove(id), add: add);

  DayChange timed(String id, int minute) => DayChange(at: {..._without(id).at, id: minute}, skip: _without(id).skip, to: _without(id).to, add: add);
  DayChange skipped(String id) => DayChange(at: at, skip: {...skip, id}, to: _without(id).to, add: add);
  DayChange movedTo(String id, String iso) => DayChange(at: at, skip: _without(id).skip, to: {...to, id: iso}, add: add);
  DayChange reset(String id) => _without(id);
  DayChange plus(Slot s) => DayChange(at: at, skip: skip, to: to, add: [...add, s]);
  DayChange minus(String id) => DayChange(at: at, skip: skip, to: to, add: [for (final s in add) if (s.id != id) s]);
}

/// What is planned on a date, in order of time. A session of the same kind fills the
/// earliest open turn, so walking in the evening instead of the morning still counts.
List<Turn> turnsOn(Profile profile, String iso, [List<Session> sessions = const []]) {
  final change = DayChange.of(profile, iso);
  final weekday = dateOf(iso).weekday;
  final slots = [...profile.plan.slots.where((s) => s.days.contains(weekday)), ...change.add];
  final open = [for (final s in sessions) if (s.date == iso && s.isMoving) s];
  final list = [
    for (final s in slots) (slot: s, minute: change.at[s.id] ?? s.minute),
  ]..sort((a, b) => a.minute.compareTo(b.minute));
  return [
    for (final (:slot, :minute) in list)
      () {
        final off = change.skip.contains(slot.id) || change.to.containsKey(slot.id);
        final i = off ? -1 : open.indexWhere((s) => s.kind == slot.kind || slot.kind == 'walk' && s.kind == 'run' || slot.kind == 'run' && s.kind == 'walk');
        return (slot: slot, minute: minute, changed: change.at.containsKey(slot.id), skipped: change.skip.contains(slot.id), movedTo: change.to[slot.id], done: i < 0 ? null : open.removeAt(i));
      }(),
  ];
}

/// Dates on which everything was moved to another day, so they are not missed days.
Set<String> movedAway(Profile profile) => {
      for (final k in profile.values.keys)
        if (k.startsWith('day_') && profile.values[k]!.isNotEmpty)
          if (k.substring(4) case final iso)
            if (turnsOn(profile, iso) case final turns when turns.isNotEmpty && turns.every((t) => t.movedTo != null)) iso,
    };

/// Ready-made weeks.
const slotIdeas = <(String, String, String, List<int>, int)>[
  ('walk', 'Morning walk', 'Every day at 07:00', Habit.everyDay, 420),
  ('gym', 'Evening gym', 'Mon, Wed, Fri at 18:30', [1, 3, 5], 1110),
  ('gym', 'Morning gym', 'Tue, Thu at 07:00', [2, 4], 420),
  ('run', 'Weekend run', 'Saturday at 07:00', [6], 420),
  ('ride', 'Weekend ride', 'Sunday at 08:00', [7], 480),
];
