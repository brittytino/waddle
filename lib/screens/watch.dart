import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/theme.dart';
import '../data/providers.dart';
import '../services/heart.dart';
import '../services/native.dart';
import '../services/watch_sync.dart';
import '../widgets/common.dart';

/// The three ways a watch can talk to Waddle.
class WatchScreen extends ConsumerStatefulWidget {
  const WatchScreen({super.key});

  @override
  ConsumerState<WatchScreen> createState() => _WatchScreenState();
}

class _WatchScreenState extends ConsumerState<WatchScreen> with WidgetsBindingObserver {
  late final HeartMonitor _heart = ref.read(heartProvider);
  String _state = 'none';
  int _granted = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _look();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _heart.stopScan();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _look();
  }

  Future<void> _look() async {
    final native = ref.read(nativeProvider);
    final state = await native.healthState;
    final granted = state == 'ready' ? await native.healthGranted : 0;
    if (mounted) {
      setState(() {
        _state = state;
        _granted = granted;
      });
    }
  }

  Future<void> _connect() async {
    final native = ref.read(nativeProvider);
    if (_state == 'install') return native.installHealth();
    final n = await native.askHealth();
    if (!mounted) return;
    setState(() => _granted = n);
    if (n == 0) return showNote(context, 'Nothing was allowed. You can also change this in Health Connect, App permissions.');
    await ref.read(journalProvider).set({'health_on': 'true'});
    await _sync();
  }

  Future<void> _sync() async {
    setState(() => _busy = true);
    try {
      final n = await ref.read(watchSyncProvider).sync(force: true);
      if (mounted) showNote(context, n == null || n == 0 ? 'Nothing new.' : '$n new ${n == 1 ? 'workout' : 'workouts'}.');
    } catch (_) {
      if (mounted) showNote(context, 'Health Connect did not answer. Try again in a moment.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _files() async {
    final picked = await FilePicker.platform.pickFiles(allowMultiple: true, withData: true);
    if (picked == null) return;
    setState(() => _busy = true);
    var (added, known) = (0, 0);
    int? only;
    String? wrong;
    for (final f in picked.files) {
      try {
        final s = await ref.read(watchSyncProvider).addFile(f.name, f.bytes!);
        s == null ? known++ : added++;
        only = s?.startedAt ?? only;
      } on FormatException catch (e) {
        wrong = e.message;
      } catch (_) {
        wrong = '${f.name} could not be read.';
      }
    }
    if (!mounted) return;
    setState(() => _busy = false);
    showNote(context, [if (added > 0) '$added added.', if (known > 0) '$known already here.', ?wrong].join(' '));
    if (added == 1 && picked.files.length == 1) context.push('/session/$only');
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).value;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final on = profile?.values['health_on'] == 'true' && _granted > 0;
    Widget part(IconData icon, Color color, String title, String text, List<Widget> children) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Tile(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [CircleAvatar(backgroundColor: color, child: Icon(icon, size: 20, color: AppColors.ink)), const SizedBox(width: 12), Expanded(child: Text(title, style: display(21)))]),
              const SizedBox(height: 10),
              Text(text, style: body(16, color: muted)),
              const SizedBox(height: 14),
              ...children,
            ]),
          ),
        );
    return Scaffold(
      appBar: AppBar(title: const Text('Watch and sensors')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          part(
            LucideIcons.refreshCw, AppColors.green, 'Workouts from your watch',
            _state == 'none'
                ? 'This phone has no Health Connect. Use files from your watch instead, further down.'
                : 'Your watch app writes to Health Connect on this phone, and Waddle reads it from there: workouts, heart rate, steps, sleep and weight. Switch it on in the watch app too. Garmin Connect, Samsung Health, Fitbit, Mi Fitness, Zepp and Polar Flow can do this. Some of them leave out the route.',
            [
              if (_state != 'none' && !on) SolidButton(_state == 'install' ? 'Install Health Connect' : 'Connect', icon: LucideIcons.link, color: AppColors.green, onTap: _busy ? null : _connect),
              if (on) ...[
                SolidButton(_busy ? 'Looking' : 'Check for new workouts', icon: LucideIcons.refreshCw, color: AppColors.green, onTap: _busy ? null : _sync),
                const SizedBox(height: 6),
                Wrap(spacing: 8, children: [
                  TextButton(onPressed: _connect, child: Text('$_granted of 7 kinds allowed')),
                  TextButton(onPressed: () => ref.read(journalProvider).set({'health_on': 'false'}), child: const Text('Disconnect')),
                ]),
              ],
            ],
          ),
          ListenableBuilder(
            listenable: _heart,
            builder: (context, _) {
              final saved = profile?.values['heart_name'] ?? '';
              return part(
                LucideIcons.heartPulse, AppColors.red, 'Live heart rate',
                'Works with chest straps, arm bands and watches that can broadcast heart rate over Bluetooth. Look for "Broadcast heart rate" on the watch and switch it on first.',
                [
                  if (_heart.problem != null) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(_heart.problem!, style: body(15, color: Theme.of(context).colorScheme.error))),
                  if (saved.isNotEmpty)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(saved, style: body(17, weight: FontWeight.w700)),
                      subtitle: Text(_heart.bpm != null ? '${_heart.bpm} beats a minute' : _heart.connected ? 'Connected, waiting for a beat' : 'Connects by itself when you track', style: body(15, color: muted)),
                      trailing: Wrap(children: [
                        if (!_heart.connected) TextButton(onPressed: _heart.connect, child: const Text('Test')),
                        TextButton(onPressed: _heart.forget, child: const Text('Forget')),
                      ]),
                    )
                  else ...[
                    SolidButton(_heart.scanning ? 'Searching' : 'Search', icon: LucideIcons.bluetoothSearching, color: AppColors.red, onTap: _heart.scanning ? null : _heart.scan),
                    for (final d in _heart.found)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(LucideIcons.watch, size: 21),
                        title: Text((d.name ?? '').isEmpty ? 'Unnamed sensor' : d.name!, style: body(17, weight: FontWeight.w600)),
                        trailing: const Icon(LucideIcons.chevronRight, size: 18),
                        onTap: () => _heart.use(d.deviceId, (d.name ?? '').isEmpty ? 'Heart rate sensor' : d.name!),
                      ),
                    if (_heart.scanning && _heart.found.isEmpty) Padding(padding: const EdgeInsets.only(top: 10), child: Text('Wear the strap or watch while it searches.', style: body(15, color: muted))),
                  ],
                ],
              );
            },
          ),
          part(
            LucideIcons.fileInput, AppColors.yellow, 'Files from any watch',
            'Export the activity from the watch app as FIT, GPX or TCX and open it here, with route, height and heart rate. Good for Coros, Suunto, Amazfit and older Garmins. A workout you already have is not added twice.',
            [SolidButton('Choose files', icon: LucideIcons.folderOpen, color: AppColors.yellow, onTap: _busy ? null : _files)],
          ),
        ],
      ),
    );
  }
}
