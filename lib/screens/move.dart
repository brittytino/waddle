import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/dates.dart';
import '../core/gym.dart';
import '../core/movement.dart';
import '../core/theme.dart';
import '../core/units.dart';
import '../data/database.dart';
import '../data/providers.dart';
import '../services/tracker.dart';
import '../services/watch_sync.dart';
import '../widgets/common.dart';
import '../widgets/depth.dart';
import '../widgets/route_map.dart';
import 'week.dart' show logByHand;

const kinds = {
  'walk': ('Walk', LucideIcons.footprints, AppColors.green),
  'run': ('Run', LucideIcons.zap, AppColors.red),
  'ride': ('Ride', LucideIcons.bike, AppColors.blue),
  'gym': ('Gym', LucideIcons.dumbbell, AppColors.yellow),
  'sport': ('Sport', LucideIcons.volleyball, AppColors.violet),
};

class MoveScreen extends ConsumerWidget {
  const MoveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(sessionsProvider);
    if (all.value == null) return Loading(error: all.error);
    final moving = [for (final s in all.value!) if (s.isMoving) s];
    final live = ref.watch(liveTrackProvider);
    final monday = addDays(clock(), 1 - clock().weekday);
    int minutes(int weeksAgo) {
      final (from, to) = (isoOf(addDays(monday, -7 * weeksAgo)), isoOf(addDays(monday, 7 - 7 * weeksAgo)));
      return moving.where((s) => s.date.compareTo(from) >= 0 && s.date.compareTo(to) < 0).fold(0, (a, s) => a + s.seconds) ~/ 60;
    }

    final weeks = [for (var i = 7; i >= 0; i--) minutes(i)];
    final week = moving.where((s) => s.date.compareTo(isoOf(monday)) >= 0);
    final top = weeks.fold(1, (a, b) => b > a ? b : a);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(title: const Text('Move')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          ListenableBuilder(
            listenable: live,
            builder: (_, __) => live.running
                ? Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: SolidButton('${kinds[live.kind]!.$1} in progress. Open it', icon: LucideIcons.map, color: AppColors.red, onTap: () => context.push('/track/${live.kind}')),
                  )
                : const SizedBox(),
          ),
          for (final row in [['walk', 'run'], ['ride', 'gym']])
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(children: [
                for (final (i, k) in row.indexed) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(
                    child: Semantics(
                      button: true,
                      child: Panel(
                        color: kinds[k]!.$3,
                        onTap: () => context.push(k == 'gym' ? '/gym' : '/track/$k'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(kinds[k]!.$2, size: 38, color: AppColors.ink),
                            const SizedBox(height: 14),
                            Text(kinds[k]!.$1, style: display(26, color: AppColors.ink)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ]),
            ),
          Tile(
            padding: EdgeInsets.zero,
            child: Column(children: [
              ListTile(
                leading: const Icon(LucideIcons.volleyball, size: 21),
                title: Text('Sport, or something you did without tracking', style: body(16, weight: FontWeight.w600)),
                onTap: () => _byHand(context, ref),
              ),
              ListTile(
                leading: const Icon(LucideIcons.watch, size: 21),
                title: Text('Bring in a workout from a watch', style: body(16, weight: FontWeight.w600)),
                onTap: () => context.push('/watch'),
              ),
              ListTile(
                leading: const Icon(LucideIcons.calendarClock, size: 21),
                title: Text('My usual times', style: body(16, weight: FontWeight.w600)),
                onTap: () => context.push('/week'),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          Tile(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${weeks.last} ${weeks.last == 1 ? 'minute' : 'minutes'} this week', style: display(22)),
                const SizedBox(height: 4),
                Text(
                  '${kmText(week.fold(0, (a, s) => a + s.metres))}, about ${week.fold(0, (a, s) => a + s.kcal)} kcal. The WHO suggests 150 minutes or more a week.',
                  style: body(15, color: muted),
                ),
                const SizedBox(height: 16),
                Semantics(
                  label: 'Minutes in each of the last eight weeks: ${weeks.join(', ')}',
                  excludeSemantics: true,
                  child: SizedBox(
                    height: 110,
                    child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      for (final (i, w) in weeks.indexed)
                        Expanded(
                          child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                            MediaQuery.withNoTextScaling(child: Text(w == 0 ? '' : '$w', maxLines: 1, style: body(13, color: muted))),
                            const SizedBox(height: 4),
                            Container(
                              height: 6 + 74 * w / top,
                              margin: const EdgeInsets.symmetric(horizontal: 5),
                              decoration: BoxDecoration(
                                color: w == 0 ? Theme.of(context).colorScheme.outlineVariant : i == 7 ? AppColors.green : AppColors.blue,
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                              ),
                            ),
                          ]),
                        ),
                    ]),
                  ),
                ),
                const SizedBox(height: 6),
                Text('Last eight weeks', style: body(14, color: muted)),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _Records(moving),
          Text('Your sessions', style: display(22)),
          const SizedBox(height: 10),
          if (moving.isEmpty) Text('Nothing yet. A ten-minute walk is a good first one.', style: body(16, color: muted)),
          for (final s in moving.reversed.take(60)) _SessionRow(s),
        ],
      ),
    );
  }
}

const _byHandKinds = [('walk', 'Walk'), ('run', 'Run'), ('ride', 'Ride'), ('gym', 'Gym'), ('sport', 'Football'), ('sport', 'Cricket'), ('sport', 'Badminton'), ('sport', 'Swimming'), ('sport', 'Yoga'), ('sport', 'Other sport')];

Future<void> _byHand(BuildContext context, WidgetRef ref) async {
  final pick = await showDialog<(String, String)>(
    context: context,
    builder: (c) => SimpleDialog(title: const Text('What did you do?'), children: [
      for (final k in _byHandKinds) SimpleDialogOption(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13), onPressed: () => Navigator.pop(c, k), child: Text(k.$2, style: body(17))),
    ]),
  );
  if (pick != null && context.mounted) await logByHand(context, ref, pick.$1, pick.$2);
}

/// Best times and longest distances, from every session on the phone.
class _Records extends StatelessWidget {
  final List<Session> sessions;

  const _Records(this.sessions);

  @override
  Widget build(BuildContext context) {
    final rows = <(IconData, String, String)>[];
    for (final kind in ['run', 'ride', 'walk']) {
      final mine = [for (final s in sessions) if (s.kind == kind && s.metres > 0) s];
      if (mine.isEmpty) continue;
      final (label, icon, _) = kinds[kind]!;
      final longest = mine.reduce((a, b) => b.metres > a.metres ? b : a);
      rows.add((icon, 'Longest ${label.toLowerCase()}', kmText(longest.metres)));
      if (kind == 'walk') continue;
      for (final m in recordDistances) {
        final times = [for (final s in mine) bestTime(s, m)].nonNulls;
        if (times.isNotEmpty) rows.add((icon, 'Fastest ${distanceName(m)}', clockText(times.reduce((a, b) => b < a ? b : a))));
      }
    }
    if (rows.isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Tile(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Your records', style: display(22)),
          for (final (icon, label, value) in rows)
            Padding(
              padding: const EdgeInsets.only(top: 11),
              child: Row(children: [Icon(icon, size: 20), const SizedBox(width: 12), Expanded(child: Text(label, style: body(16))), Text(value, style: display(18))]),
            ),
        ]),
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  final Session s;

  const _SessionRow(this.s);

  @override
  Widget build(BuildContext context) {
    final (label, icon, color) = kinds[s.kind]!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Tile(
        padding: EdgeInsets.zero,
        child: ListTile(
          leading: CircleAvatar(backgroundColor: color, child: Icon(icon, size: 20, color: AppColors.ink)),
          title: Text(s.metres == 0 ? s.info['name'] as String? ?? label : '$label, ${kmText(s.metres)}', style: display(17)),
          subtitle: Text('${friendlyDate(s.date)}, ${clockText(s.seconds)}', style: body(14, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          trailing: const Icon(LucideIcons.chevronRight, size: 18),
          onTap: () => context.push('/session/${s.startedAt}'),
        ),
      ),
    );
  }
}

/// One finished session.
class SessionScreen extends ConsumerWidget {
  final int id;
  final bool fresh;

  const SessionScreen({super.key, required this.id, this.fresh = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(sessionsProvider).value?.where((s) => s.startedAt == id).firstOrNull;
    final unit = ref.watch(profileProvider).value?.unit ?? WeightUnit.kg;
    if (s == null) return const Loading();
    final (label, _, color) = kinds[s.kind]!;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    Future<void> share(List<Point> points) async {
      final file = File(p.join((await getTemporaryDirectory()).path, 'waddle-${s.kind}-${s.date}.gpx'));
      await file.writeAsString(gpxOf(s.kind, s.start, points));
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path, mimeType: 'application/gpx+xml')]));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(s.metres == 0 ? s.info['name'] as String? ?? label : label),
        actions: [
          IconButton(
            tooltip: 'Delete session',
            icon: const Icon(LucideIcons.trash2, size: 20),
            onPressed: () async {
              final sure = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('Delete this session?'),
                  content: const Text('Habits it ticked and amounts it added to that day stay. You can change those in the log.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Keep it')),
                    TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Delete')),
                  ],
                ),
              );
              if (sure != true) return;
              final db = ref.read(databaseProvider);
              if (context.mounted) context.pop();
              if (s.info['health'] case final String h) {
                // Otherwise the next sync would bring it straight back.
                await db.setSettings({'health_removed': '${(await db.allSettings())['health_removed'] ?? ''} $h'});
              }
              await db.deleteSession(id);
            },
          ),
        ],
      ),
      body: Celebration(
        burst: fresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          children: [
            Panel(
              color: color,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.metres > 0 ? kmText(s.metres) : clockText(s.seconds), style: display(44, color: AppColors.ink)),
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (s.metres > 0) clockText(s.seconds),
                      if (s.metres > 0) paceText(s.kind, s.metres, s.info['moving'] as int? ?? s.seconds),
                      'about ${s.kcal} kcal',
                    ].join(', '),
                    style: body(17, color: AppColors.ink, weight: FontWeight.w600),
                  ),
                  Text(DateFormat('EEEE d MMMM, HH:mm').format(s.start), style: body(15, color: AppColors.ink)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _Facts(s),
            for (final r in recordsIn(ref.watch(sessionsProvider).value ?? const [], s))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Tile(child: Row(children: [const Icon(LucideIcons.trophy, color: AppColors.yellow), const SizedBox(width: 12), Expanded(child: Text(r, style: display(18)))])),
              ),
            if (s.isRoute && s.metres > 0)
              FutureBuilder(
                future: ref.read(databaseProvider).route(id),
                builder: (_, snap) {
                  if (snap.connectionState != ConnectionState.done) return const SizedBox(height: 280);
                  if (snap.data == null) return s.info['route'] == true ? _FetchRoute(s) : const SizedBox();
                  final points = decodeRoute(snap.data!);
                  final splits = splitsOf(points);
                  final slowest = splits.fold(1, (a, b) => b > a ? b : a);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(borderRadius: BorderRadius.circular(24), child: SizedBox(height: 300, child: RouteMap(points))),
                      const SizedBox(height: 16),
                      if (splits.isNotEmpty)
                        Tile(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Each kilometre', style: display(20)),
                            for (final (i, x) in splits.indexed)
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Row(children: [
                                  SizedBox(width: 30, child: Text('${i + 1}', style: body(15, color: muted))),
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: FractionallySizedBox(
                                        widthFactor: x / slowest,
                                        child: Container(height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(6))),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(clockText(x), style: display(16)),
                                ]),
                              ),
                          ]),
                        ),
                      const SizedBox(height: 16),
                      SolidButton('Share the route as GPX', icon: LucideIcons.share2, color: AppColors.cream, onTap: () => share(points)),
                    ],
                  );
                },
              )
            else if (s.kind == 'gym')
              for (final MapEntry(:key, :value) in setsOf(s).entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Tile(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(key, style: display(18)),
                      const SizedBox(height: 4),
                      Text(value.map((x) => x.kg == 0 ? '${x.reps}' : '${x.reps} x ${unit.format(x.kg)}').join('   '), style: body(16, color: muted)),
                    ]),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _Facts extends StatelessWidget {
  final Session s;

  const _Facts(this.s);

  @override
  Widget build(BuildContext context) {
    final i = s.info;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final facts = [
      if (i['moving'] is int && s.seconds - (i['moving'] as int) > 30) ('Moving', clockText(i['moving'] as int)),
      if (i['climb'] != null) ('Climbed', '${i['climb']} m'),
      if (i['heart'] != null) ('Heart rate', '${i['heart']}'),
      if (i['top'] != null) ('Highest', '${i['top']}'),
    ];
    final songs = i['songs'] as List? ?? const [];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (facts.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Wrap(spacing: 24, runSpacing: 10, children: [
            for (final (label, value) in facts) Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(value, style: display(22)), Text(label, style: body(14, color: muted))]),
          ]),
        ),
      if (songs.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Tile(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('What was playing', style: display(20)),
              for (final x in songs.cast<List>())
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(children: [
                    SizedBox(width: 62, child: Text(clockText(x[0] as int), style: body(15, color: muted))),
                    Expanded(child: Text((x[2] as String).isEmpty ? x[1] as String : '${x[1]}, ${x[2]}', maxLines: 2, overflow: TextOverflow.ellipsis, style: body(15))),
                  ]),
                ),
            ]),
          ),
        ),
    ]);
  }
}

/// A route that stayed in Health Connect. Android asks before giving it away.
class _FetchRoute extends ConsumerStatefulWidget {
  final Session s;

  const _FetchRoute(this.s);

  @override
  ConsumerState<_FetchRoute> createState() => _FetchRouteState();
}

class _FetchRouteState extends ConsumerState<_FetchRoute> {
  bool _busy = false;

  Future<void> _fetch() async {
    setState(() => _busy = true);
    var got = false;
    try {
      got = await ref.read(watchSyncProvider).fetchRoute(widget.s);
    } catch (e) {
      debugPrint('Route: $e');
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (!got) showNote(context, 'Health Connect gave no route for this workout.');
  }

  @override
  Widget build(BuildContext context) =>
      SolidButton(_busy ? 'Asking' : 'Show the route', icon: LucideIcons.map, color: AppColors.cream, onTap: _busy ? null : _fetch);
}

/// Which records a session set, compared with everything before it.
List<String> recordsIn(List<Session> all, Session s) {
  if (!s.isRoute || s.metres == 0) return const [];
  final before = [for (final x in all) if (x.kind == s.kind && x.startedAt < s.startedAt && x.metres > 0) x];
  if (before.isEmpty) return const [];
  return [
    if (before.every((x) => x.metres < s.metres)) 'Your longest ${kinds[s.kind]!.$1.toLowerCase()} so far',
    if (s.kind != 'walk')
      for (final m in recordDistances)
        if (bestTime(s, m) case final now?)
          if (before.map((x) => bestTime(x, m)).nonNulls case final old when old.isNotEmpty && old.every((t) => t > now)) 'Fastest ${distanceName(m)}: ${clockText(now)}',
  ];
}

int? bestTime(Session s, double metres) => (s.info['best'] as Map<String, dynamic>?)?['${metres.round()}'] as int?;

String distanceName(double m) => m % 1000 == 0 ? '${m ~/ 1000} km' : 'half marathon';

/// A gym workout: tick sets off, rest, and see what you lifted last time.
class GymScreen extends ConsumerStatefulWidget {
  const GymScreen({super.key});

  @override
  ConsumerState<GymScreen> createState() => _GymScreenState();
}

class _Set {
  double kg;
  int reps;
  bool done;
  _Set(this.kg, this.reps, [this.done = false]);
}

class _GymScreenState extends ConsumerState<GymScreen> {
  static const _key = 'live_gym';
  static const _rest = 90;

  String? _name;
  DateTime _start = clock();
  final Map<String, List<_Set>> _sets = {};
  DateTime? _restUntil;
  late final Timer _tick = Timer.periodic(const Duration(seconds: 1), (_) => mounted && _name != null ? setState(() {}) : null);

  @override
  void initState() {
    super.initState();
    _tick;
    _recover();
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  Future<void> _recover() async {
    final raw = (await ref.read(databaseProvider).allSettings())[_key] ?? '';
    if (raw.isEmpty || !mounted) return;
    final j = jsonDecode(raw) as Map<String, dynamic>;
    setState(() {
      _name = j['name'] as String;
      _start = DateTime.fromMillisecondsSinceEpoch(j['start'] as int);
      (j['sets'] as Map<String, dynamic>).forEach((k, v) => _sets[k] = [for (final x in v as List) _Set(((x as List)[0] as num).toDouble(), x[1] as int, x[2] as bool)]);
    });
  }

  void _change(VoidCallback f) {
    setState(f);
    ref.read(databaseProvider).setSettings({
      _key: jsonEncode({
        'name': _name,
        'start': _start.millisecondsSinceEpoch,
        'sets': _sets.map((k, v) => MapEntry(k, [for (final s in v) [s.kg, s.reps, s.done]])),
      }),
    });
  }

  void _add(String exercise, int sets, int reps) {
    final last = lastTime(ref.read(sessionsProvider).value ?? const [], exercise);
    _sets[exercise] = [for (var i = 0; i < sets; i++) last == null ? _Set(0, reps) : _Set(last[i.clamp(0, last.length - 1)].kg, last[i.clamp(0, last.length - 1)].reps)];
  }

  Future<void> _finish() async {
    final done = {
      for (final MapEntry(:key, :value) in _sets.entries)
        if (value.any((s) => s.done)) key: [for (final s in value) if (s.done) (kg: s.kg, reps: s.reps)],
    };
    final sessions = ref.read(sessionsProvider).value ?? const <Session>[];
    final records = [
      for (final MapEntry(:key, :value) in done.entries)
        if ([for (final s in sessions) if (s.kind == 'gym') ...?setsOf(s)[key]] case final before when before.isNotEmpty && bestOf(value) > bestOf(before)) key,
    ];
    final seconds = clock().difference(_start).inSeconds.clamp(60, 4 * 3600);
    var kg = ref.read(profileProvider).value?.startKg ?? 70;
    for (final d in ref.read(daysProvider).value ?? const <DayLog>[]) {
      kg = d.weightKg ?? kg;
    }
    final db = ref.read(databaseProvider);
    await ref.read(remindersProvider).timer(null, '', '');
    await db.setSettings({_key: ''});
    if (done.isEmpty) {
      if (mounted) context.pop();
      return;
    }
    await ref.read(journalProvider).addSession(Session(
          startedAt: _start.millisecondsSinceEpoch, kind: 'gym', date: isoOf(_start), seconds: seconds, metres: 0, kcal: kcalFor('gym', kg: kg, seconds: seconds),
          data: jsonEncode({'name': _name, 'sets': done.map((k, v) => MapEntry(k, [for (final s in v) [s.kg, s.reps]]))}),
        ));
    if (!mounted) return;
    if (records.isNotEmpty) showNote(context, 'New best: ${records.join(', ')}');
    context.pushReplacement('/session/${_start.millisecondsSinceEpoch}?new=1');
  }

  @override
  Widget build(BuildContext context) {
    final unit = ref.watch(profileProvider).value?.unit ?? WeightUnit.kg;
    final sessions = ref.watch(sessionsProvider).value ?? const <Session>[];
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    if (_name == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Gym')),
        body: ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 24), children: [
          for (final (i, r) in routines.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Panel(
                color: [AppColors.green, AppColors.yellow, AppColors.cream][i % 3],
                onTap: () => _change(() {
                  _name = r.name;
                  _start = clock();
                  for (final e in r.exercises) {
                    _add(e, r.sets, e.startsWith('Plank') ? 30 : r.reps);
                  }
                }),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(r.name, style: display(22, color: AppColors.ink)),
                  const SizedBox(height: 2),
                  Text(r.about, style: body(16, color: AppColors.ink, weight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Text(r.exercises.join(', '), style: body(14, color: AppColors.ink)),
                ]),
              ),
            ),
          SolidButton('Empty workout', icon: LucideIcons.plus, color: AppColors.blue, onTap: () => _change(() {
                _name = 'My workout';
                _start = clock();
              })),
        ]),
      );
    }

    final step = unit == WeightUnit.kg ? 2.5 : 5 / 2.2046226218;
    final rest = _restUntil == null ? 0 : _restUntil!.difference(clock()).inSeconds;
    return Scaffold(
      appBar: AppBar(title: Text(_name!), actions: [
        Center(child: Padding(padding: const EdgeInsets.only(right: 18), child: Text(clockText(clock().difference(_start).inSeconds), style: display(20)))),
      ]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          for (final MapEntry(key: name, value: sets) in _sets.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Tile(
                padding: const EdgeInsets.fromLTRB(16, 14, 10, 10),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(name, style: display(19))),
                    IconButton(tooltip: 'Remove $name', icon: const Icon(LucideIcons.x, size: 18), onPressed: () => _change(() => _sets.remove(name))),
                  ]),
                  if (lastTime(sessions, name) case final last?)
                    Text('Last time ${last.map((s) => s.kg == 0 ? '${s.reps}' : '${s.reps} x ${unit.format(s.kg)}').join(', ')}', style: body(14, color: muted)),
                  for (final (i, s) in sets.indexed)
                    Row(children: [
                      Expanded(
                        child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
                          _Small('${name.contains('seconds') ? 'seconds' : 'repetitions'} of $name, set ${i + 1}', '${s.reps}', (d) => _change(() => s.reps = (s.reps + d * (name.contains('seconds') ? 5 : 1)).clamp(1, 600))),
                          if (!name.contains('seconds') && !name.contains('body weight'))
                            _Small('weight of $name, set ${i + 1}', s.kg == 0 ? 'Body' : unit.format(s.kg), (d) => _change(() => s.kg = (s.kg + d * step).clamp(0, 500))),
                        ]),
                      ),
                      Semantics(
                        label: 'Set ${i + 1} of $name done',
                        child: Transform.scale(
                          scale: 1.35,
                          child: Checkbox(
                            value: s.done,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                            onChanged: (v) {
                              _change(() {
                                s.done = v!;
                                _restUntil = v ? clock().add(const Duration(seconds: _rest)) : null;
                              });
                              ref.read(remindersProvider).timer(_restUntil, 'Rest is over', 'Next set.');
                            },
                          ),
                        ),
                      ),
                    ]),
                  TextButton(onPressed: () => _change(() => sets.add(_Set(sets.last.kg, sets.last.reps))), child: const Text('Add a set')),
                ]),
              ),
            ),
          SolidButton('Add an exercise', icon: LucideIcons.plus, color: AppColors.blue, onTap: () async {
            final e = await showModalBottomSheet<String>(
              context: context,
              showDragHandle: true,
              builder: (c) => ListView(children: [
                for (final e in exercises) if (!_sets.containsKey(e)) ListTile(title: Text(e, style: body(17)), onTap: () => Navigator.pop(c, e)),
              ]),
            );
            if (e != null) _change(() => _add(e, 3, e.startsWith('Plank') ? 30 : 10));
          }),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
          child: Row(children: [
            if (rest > 0) ...[
              Text('Rest ${clockText(rest)}', style: display(20)),
              const SizedBox(width: 16),
            ],
            Expanded(child: SolidButton(_sets.values.any((x) => x.any((s) => s.done)) ? 'Finish' : 'Leave without saving', color: AppColors.green, onTap: _finish)),
          ]),
        ),
      ),
    );
  }
}

class _Small extends StatelessWidget {
  final String label;
  final String value;
  final ValueChanged<int> onStep;

  const _Small(this.label, this.value, this.onStep);

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        IconButton(tooltip: 'Less $label', icon: const Icon(LucideIcons.minus, size: 17), onPressed: () => onStep(-1)),
        Text(value, style: display(18)),
        IconButton(tooltip: 'More $label', icon: const Icon(LucideIcons.plus, size: 17), onPressed: () => onStep(1)),
      ]);
}
