import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/dates.dart';
import '../core/listening.dart';
import '../core/theme.dart';
import '../data/providers.dart';
import '../services/music.dart';
import '../services/native.dart';
import '../widgets/common.dart';

/// Listening history from SimpMusic, and the song that is playing now.
class MusicScreen extends ConsumerStatefulWidget {
  const MusicScreen({super.key});

  @override
  ConsumerState<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends ConsumerState<MusicScreen> with WidgetsBindingObserver {
  bool _sees = false;
  bool _busy = false;
  Song? _song;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _look();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _look();
  }

  Future<void> _look() async {
    final native = ref.read(nativeProvider);
    final sees = await native.seesMusic;
    final song = await native.playing;
    if (sees && !_sees && ref.read(profileProvider).value?.values['music_notes'] == null) await ref.read(journalProvider).set({'music_notes': 'true'});
    if (mounted) {
      setState(() {
        _sees = sees;
        _song = song;
      });
    }
  }

  Future<void> _import() async {
    final picked = await FilePicker.platform.pickFiles();
    final path = picked?.files.single.path;
    if (path == null) return;
    setState(() => _busy = true);
    try {
      final plays = await readSimpMusic(path);
      await ref.read(databaseProvider).savePlays(plays);
      if (mounted) showNote(context, plays.isEmpty ? 'The backup has no listening history yet.' : '${plays.length} plays from SimpMusic.');
    } on FormatException catch (e) {
      if (mounted) showNote(context, e.message);
    } catch (e) {
      if (mounted) showNote(context, 'Could not read the backup: $e');
    } finally {
      await FilePicker.platform.clearTemporaryFiles(); // the picker's own copy can be large
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plays = ref.watch(playsProvider).value;
    final sessions = ref.watch(sessionsProvider).value;
    final notes = ref.watch(profileProvider).value?.musicNotes ?? false;
    if (plays == null || sessions == null) return const Loading();
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final l = Listening.of(plays, sessions);
    Widget songs(String title, List<({String title, String artist, int times})> list) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Tile(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: display(21)),
              for (final (i, s) in list.indexed)
                Padding(
                  padding: const EdgeInsets.only(top: 11),
                  child: Row(children: [
                    SizedBox(width: 30, child: Text('${i + 1}', style: display(17, color: muted))),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(16, weight: FontWeight.w700)),
                        Text(s.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: body(14, color: muted)),
                      ]),
                    ),
                    Text('${s.times}', style: display(17)),
                  ]),
                ),
            ]),
          ),
        );
    return Scaffold(
      appBar: AppBar(title: const Text('Music')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Panel(
            color: AppColors.violet,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(plays.isEmpty ? 'Bring your SimpMusic history' : '${l.hours} hours of music', style: display(26, color: Colors.white)),
              const SizedBox(height: 6),
              Text(
                plays.isEmpty
                    ? 'In SimpMusic open Settings, make a backup, then choose that file here. Waddle reads songs, artists and times, nothing else.'
                    : '${l.songs} songs since ${friendlyDate(isoOf(DateTime.fromMillisecondsSinceEpoch(plays.first.at)))}. Choose a newer backup at any time; nothing is counted twice.',
                style: body(16, color: Colors.white),
              ),
              const SizedBox(height: 16),
              SolidButton(_busy ? 'Reading' : plays.isEmpty ? 'Choose the backup' : 'Update from a backup', icon: LucideIcons.fileMusic, color: AppColors.cream, onTap: _busy ? null : _import),
            ]),
          ),
          const SizedBox(height: 18),
          if (l.minutes case final m?)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Tile(
                child: Text(
                  m.active == m.rest
                      ? 'You listen for ${m.active} minutes a day, active or not.'
                      : 'On days you move, you listen for ${m.active} minutes. On the others, ${m.rest}.',
                  style: display(19),
                ),
              ),
            ),
          if (l.moving.isNotEmpty) songs('Heard most while you train', l.moving),
          if (l.top.isNotEmpty) songs('Heard most', l.top),
          if (l.artists.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Tile(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Artists', style: display(21)),
                  for (final a in l.artists)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Row(children: [
                        Expanded(child: Text(a.artist, style: body(16, weight: FontWeight.w600))),
                        Text(a.minutes >= 120 ? '${a.minutes ~/ 60} h' : '${a.minutes} min', style: body(16, color: muted)),
                      ]),
                    ),
                ]),
              ),
            ),
          Tile(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(children: [
              if (_sees)
                SwitchListTile(
                  title: Text('Note the songs on my routes', style: body(17, weight: FontWeight.w600)),
                  subtitle: Text(_song == null ? 'Works with SimpMusic and any other player.' : 'Now: ${_song!.title}, ${_song!.artist}', style: body(14, color: muted)),
                  value: notes,
                  onChanged: (v) => ref.read(journalProvider).set({'music_notes': '$v'}),
                )
              else
                ListTile(
                  title: Text('See and control music while tracking', style: body(17, weight: FontWeight.w600)),
                  subtitle: Text(
                    'Android calls this notification access. Waddle only asks which song is playing and does not read notifications. If the switch is grey: Android settings, Apps, Waddle, the three dots, Allow restricted settings.',
                    style: body(14, color: muted),
                  ),
                  trailing: const Icon(LucideIcons.chevronRight, size: 18),
                  onTap: () => ref.read(nativeProvider).askToSeeMusic(),
                ),
              if (plays.isNotEmpty)
                ListTile(
                  title: Text('Delete the listening history', style: body(17, weight: FontWeight.w600)),
                  onTap: () => ref.read(databaseProvider).deletePlays(),
                ),
            ]),
          ),
        ],
      ),
    );
  }
}
