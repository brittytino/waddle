import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/movement.dart';
import '../core/theme.dart';
import '../services/heart.dart';
import '../services/map_store.dart';
import '../services/native.dart';
import '../services/tracker.dart';
import '../widgets/common.dart';
import '../widgets/route_map.dart';
import 'move.dart';

/// Recording a walk, run or ride.
class TrackScreen extends ConsumerStatefulWidget {
  final String kind;

  const TrackScreen({super.key, required this.kind});

  @override
  ConsumerState<TrackScreen> createState() => _TrackScreenState();
}

class _TrackScreenState extends ConsumerState<TrackScreen> with WidgetsBindingObserver {
  late String _kind = const {'walk', 'run', 'ride'}.contains(widget.kind) ? widget.kind : 'walk';
  late final LiveTrack _live = ref.read(liveTrackProvider);
  late final Timer _tick = Timer.periodic(const Duration(seconds: 1), (_) => _second());
  bool _busy = false;
  bool _mayRunLong = true;
  Song? _song;
  int _ticks = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tick;
    WidgetsBinding.instance.addPostFrameCallback((_) => _live.warmUp());
    _look();
  }

  Future<void> _look() async {
    final native = ref.read(nativeProvider);
    final may = await native.mayRunLong;
    final song = await native.playing;
    if (mounted) {
      setState(() {
        _mayRunLong = may;
        _song = song;
      });
    }
  }

  void _second() {
    if (!mounted) return;
    setState(() {});
    if (++_ticks % 5 == 0) _look();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from the settings, where location may have been switched on.
    if (state == AppLifecycleState.resumed) {
      _live.warmUp();
      _look();
    } else if (state == AppLifecycleState.paused && !_live.running) {
      _live.coolDown();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tick.cancel();
    _live.coolDown();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_live.metres < 50) {
      final drop = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('Less than 50 metres'),
          content: const Text('There is not enough of a route to save yet.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Throw it away')),
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Keep going')),
          ],
        ),
      );
      if (drop != true) return;
      await _live.finish(save: false);
      if (mounted) context.pop();
      return;
    }
    setState(() => _busy = true);
    final s = await _live.finish(save: true);
    if (mounted && s != null) context.pushReplacement('/session/${s.startedAt}?new=1');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final heart = ref.watch(heartProvider);
    return ListenableBuilder(
      listenable: Listenable.merge([_live, heart]),
      builder: (context, _) {
        final kind = _live.running ? _live.kind : _kind;
        return Scaffold(
          appBar: AppBar(
            title: Text(_live.paused ? 'Paused' : _live.still ? 'Standing still' : kinds[kind]!.$1),
            actions: [Padding(padding: const EdgeInsets.only(right: 14), child: _Signal(_live.signal))],
          ),
          body: LayoutBuilder(
            builder: (context, box) => Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
                    child: Stack(children: [
                      Positioned.fill(
                        child: RouteMap(List.of(_live.points), follow: true, here: _live.here, waiting: _live.problem ?? 'Looking for GPS. It is quickest outdoors.'),
                      ),
                      if (heart.connected || _song != null)
                        Positioned(
                          left: 12,
                          right: 12,
                          top: 12,
                          child: Wrap(spacing: 8, runSpacing: 8, children: [
                            if (heart.connected) _Chip(LucideIcons.heartPulse, heart.bpm == null ? 'Connected' : '${heart.bpm}', AppColors.red),
                            if (_song case final song?) _Chip(song.on ? LucideIcons.music : LucideIcons.pause, song.title, AppColors.violet, onTap: () => _music(song)),
                          ]),
                        ),
                    ]),
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: box.maxHeight * 0.62),
                  child: SafeArea(
                    top: false,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                      child: _live.running ? _running(kind, scheme.onSurfaceVariant) : _before(scheme),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _running(String kind, Color muted) {
    final ride = kind == 'ride';
    final seconds = _live.seconds;
    final average = _live.movingSeconds < 20 ? null : _live.metres / _live.movingSeconds;
    Widget number(String value, String label, [double size = 27]) => Expanded(
          child: Semantics(
            label: '$label $value',
            excludeSemantics: true,
            child: Column(children: [
              FittedBox(child: Text(value, style: display(size))),
              Text(label, textAlign: TextAlign.center, style: body(14, color: muted)),
            ]),
          ),
        );
    return Column(
      children: [
        if (_live.problem != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(_live.problem!, style: body(15, color: Theme.of(context).colorScheme.error))),
        Row(children: [
          number((_live.metres / 1000).toStringAsFixed(2), 'km', 50),
          number(clockText(seconds), 'time', 50),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          number(rateText(kind, _live.speedNow), ride ? 'km/h now' : 'min/km now'),
          number(rateText(kind, average), ride ? 'km/h average' : 'min/km average'),
          if (ref.read(heartProvider).bpm case final bpm?) number('$bpm', 'heart rate') else number('${climbOf(_live.points).round()} m', 'climbed'),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
            child: SolidButton(_live.paused ? 'Go on' : 'Pause', icon: _live.paused ? LucideIcons.play : LucideIcons.pause, color: AppColors.cream, onTap: _busy ? null : _live.togglePause),
          ),
          const SizedBox(width: 12),
          Expanded(child: SolidButton('Finish', icon: LucideIcons.flag, color: AppColors.green, onTap: _busy ? null : _finish)),
        ]),
      ],
    );
  }

  Widget _before(ColorScheme scheme) {
    final here = _live.here;
    final store = ref.watch(mapStoreProvider).value;
    final saved = here != null && store != null && store.covers(here.lat, here.lon);
    Widget row(IconData icon, String title, String hint, VoidCallback onTap) => ListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          leading: Icon(icon, size: 21),
          title: Text(title, style: body(16, weight: FontWeight.w600)),
          subtitle: Text(hint, style: body(14, color: scheme.onSurfaceVariant)),
          onTap: onTap,
        );
    return Column(
      children: [
        Wrap(spacing: 8, alignment: WrapAlignment.center, children: [
          for (final k in ['walk', 'run', 'ride'])
            ChoiceChip(avatar: Icon(kinds[k]!.$2, size: 17), showCheckmark: false, label: Text(kinds[k]!.$1), selected: _kind == k, onSelected: (_) => setState(() => _kind = k)),
        ]),
        const SizedBox(height: 10),
        SolidButton('Start', icon: LucideIcons.play, color: AppColors.green, onTap: _busy
            ? null
            : () async {
                setState(() => _busy = true);
                await _live.begin(_kind);
                if (mounted) setState(() => _busy = false);
              }),
        const SizedBox(height: 6),
        if (!_mayRunLong)
          row(LucideIcons.batteryWarning, 'Keep recording with the screen off', 'This phone may stop Waddle to save battery. Tap to allow it.', () async {
            await ref.read(nativeProvider).askToRunLong();
          }),
        if (here != null && store != null && !saved)
          row(LucideIcons.mapPinned, 'Save the map of this area', 'So the streets are here without a connection too.', () => context.push('/maps')),
        if (!ref.watch(heartProvider).connected)
          row(LucideIcons.watch, 'Connect a watch or heart rate strap', 'Shows your heart rate while you move.', () => context.push('/watch')),
      ],
    );
  }

  void _music(Song song) => showModalBottomSheet<void>(
        context: context,
        builder: (c) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(song.title, textAlign: TextAlign.center, style: display(22)),
              Text('${song.artist}${song.app.isEmpty ? '' : ', ${song.app}'}', textAlign: TextAlign.center, style: body(16)),
              const SizedBox(height: 12),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (final (action, icon, label) in const [('previous', LucideIcons.skipBack, 'Previous'), ('play', LucideIcons.play, 'Play or pause'), ('next', LucideIcons.skipForward, 'Next')])
                  IconButton(
                    tooltip: label,
                    iconSize: 32,
                    padding: const EdgeInsets.all(16),
                    onPressed: () => ref.read(nativeProvider).music(action),
                    icon: Icon(icon),
                  ),
              ]),
            ]),
          ),
        ),
      );
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final VoidCallback? onTap;

  const _Chip(this.icon, this.text, this.color, {this.onTap});

  @override
  Widget build(BuildContext context) => Material(
        color: Theme.of(context).colorScheme.surface,
        elevation: 3,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              ConstrainedBox(constraints: const BoxConstraints(maxWidth: 200), child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(16, weight: FontWeight.w700))),
            ]),
          ),
        ),
      );
}

/// Four bars, like the phone's own signal.
class _Signal extends StatelessWidget {
  final int bars;

  const _Signal(this.bars);

  @override
  Widget build(BuildContext context) {
    final color = bars >= 3 ? AppColors.gauge(1) : bars == 2 ? AppColors.gauge(0.5) : AppColors.gauge(0);
    return Semantics(
      label: const ['No GPS signal', 'Weak GPS signal', 'Fair GPS signal', 'Good GPS signal', 'Very good GPS signal'][bars],
      excludeSemantics: true,
      child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
        MediaQuery.withNoTextScaling(child: Text('GPS ', style: body(14, weight: FontWeight.w700))),
        for (var i = 1; i <= 4; i++)
          Container(
            width: 5,
            height: 4.0 + i * 4,
            margin: const EdgeInsets.only(left: 2, bottom: 2),
            decoration: BoxDecoration(color: i <= bars ? color : Theme.of(context).colorScheme.outlineVariant, borderRadius: BorderRadius.circular(2)),
          ),
      ]),
    );
  }
}
