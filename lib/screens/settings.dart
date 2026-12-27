import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:printing/printing.dart';

import '../core/dates.dart';
import '../core/profile.dart';
import '../core/theme.dart';
import '../data/providers.dart';
import '../services/backup.dart';
import '../services/reports.dart';
import '../widgets/common.dart';

const _source = 'https://github.com/brittytino/waddle';

String _backupAge(Profile p) {
  final at = DateTime.tryParse(p.values['backup_at'] ?? '');
  if (at == null) return 'Not done yet.';
  final days = daysBetween(at, clock());
  return days == 0 ? 'Last one today.' : 'Last one $days ${days == 1 ? 'day' : 'days'} ago.';
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _save(BuildContext context, String name, String content) async {
    try {
      final path = await FilePicker.platform.saveFile(fileName: name, bytes: utf8.encode(content));
      if (path != null && context.mounted) showNote(context, 'Saved.');
    } catch (e) {
      if (context.mounted) showNote(context, 'Could not save the file: $e');
    }
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    try {
      final picked = await FilePicker.platform.pickFiles(withData: true);
      final bytes = picked?.files.single.bytes;
      if (bytes == null) return;
      final count = await restoreBackup(ref.read(databaseProvider), utf8.decode(bytes));
      await ref.read(journalProvider).syncReminders();
      if (context.mounted) showNote(context, 'Restored $count ${count == 1 ? 'day' : 'days'}.');
    } on FormatException catch (e) {
      if (context.mounted) showNote(context, e.message);
    } catch (e) {
      if (context.mounted) showNote(context, 'Could not restore the backup: $e');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    final days = ref.watch(daysProvider).value;
    if (profile == null || days == null) return const Loading();
    final journal = ref.read(journalProvider);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    Widget group(String title, List<Widget> children) => Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(padding: const EdgeInsets.fromLTRB(6, 0, 6, 10), child: Text(title, style: display(21))),
              Tile(padding: const EdgeInsets.symmetric(vertical: 6), child: Column(children: children)),
            ],
          ),
        );
    Widget link(IconData icon, String title, String subtitle, VoidCallback onTap) => ListTile(
          leading: Icon(icon),
          title: Text(title, style: body(17, weight: FontWeight.w600)),
          subtitle: Text(subtitle, style: body(14, color: muted)),
          onTap: onTap,
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          group('Your plan', [
            link(LucideIcons.target, 'You and your goal', '${profile.unit.format(profile.startKg)} to ${profile.unit.format(profile.goalKg)}', () => context.push('/body')),
            link(LucideIcons.calendarClock, 'My week', profile.plan.slots.isEmpty ? 'Set your usual times for walks and the gym' : '${profile.plan.slots.length} regular ${profile.plan.slots.length == 1 ? 'time' : 'times'}', () => context.push('/week')),
            link(LucideIcons.listChecks, 'Habits, goals and plugins', '${profile.plan.habits.length} habits, ${profile.plan.allTrackers.length} trackers', () => context.push('/plan')),
          ]),
          group('Reminders', [
            for (final r in Reminder.values)
              SwitchListTile(
                title: Text(r.title, style: body(17, weight: FontWeight.w600)),
                subtitle: Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(64, 40), alignment: Alignment.centerLeft),
                    onPressed: () async {
                      final t = await showTimePicker(context: context, initialTime: profile.reminderTime(r));
                      if (t != null) {
                        await journal.set({'${r.key}_reminder_time': '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}'});
                      }
                    },
                    child: Text(profile.reminderTime(r).format(context), style: body(16, weight: FontWeight.w600)),
                  ),
                ),
                value: profile.reminderOn(r),
                onChanged: (v) async {
                  if (v) await ref.read(remindersProvider).askPermission();
                  await journal.set({'${r.key}_reminder_enabled': '$v'});
                },
              ),
          ]),
          group('When you go quiet', [
            SwitchListTile(
              title: Text('Get me back', style: body(17, weight: FontWeight.w600)),
              subtitle: Text('A message on the first missed day, then after 2, 4, 7, 14 and 30. It stops as soon as you move.', style: body(14, color: muted)),
              value: profile.comebackNudges,
              onChanged: (v) => journal.set({'comeback_nudges': '$v'}),
            ),
            link(LucideIcons.sun, 'Easy week', profile.easyUntil == null ? 'Half goals for seven days. Good after illness, travel or a break.' : 'On until ${friendlyDate(profile.easyUntil!)}. Tap to end it.', () {
              profile.easyUntil == null ? journal.startEasyWeek() : journal.set({'easy_until': ''});
            }),
          ]),
          group('At the desk', [
            SwitchListTile(
              title: Text('Remind me to stand up', style: body(17, weight: FontWeight.w600)),
              subtitle: Text('Monday to Friday. In one small lab study, five minutes of walking every half hour worked best.', style: body(14, color: muted)),
              value: profile.deskBreaks,
              onChanged: (v) async {
                if (v) await ref.read(remindersProvider).askPermission();
                await journal.set({'desk_breaks': '$v'});
              },
            ),
            if (profile.deskBreaks) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Wrap(spacing: 8, children: [
                  for (final m in [30, 45, 60, 90])
                    ChoiceChip(label: Text('$m min'), selected: profile.deskEvery == m, onSelected: (_) => journal.set({'desk_every': '$m'})),
                ]),
              ),
              link(LucideIcons.clock, 'Working hours', '${profile.deskFrom}:00 to ${profile.deskTo}:00', () async {
                final from = await showTimePicker(context: context, helpText: 'Work starts', initialTime: TimeOfDay(hour: profile.deskFrom, minute: 0));
                if (from == null || !context.mounted) return;
                final to = await showTimePicker(context: context, helpText: 'Work ends', initialTime: TimeOfDay(hour: profile.deskTo, minute: 0));
                if (to == null) return;
                if (to.hour <= from.hour) {
                  if (context.mounted) showNote(context, 'The end has to be later than the start.');
                  return;
                }
                await journal.set({'desk_from': '${from.hour}', 'desk_to': '${to.hour}'});
              }),
            ],
          ]),
          group('Connections', [
            link(LucideIcons.map, 'Maps', 'Download your city for use without a connection', () => context.push('/maps')),
            link(LucideIcons.watch, 'Watch and sensors', 'Workouts, heart rate, steps and sleep', () => context.push('/watch')),
            link(LucideIcons.music, 'Music', 'Your SimpMusic history and songs on your routes', () => context.push('/music')),
            link(LucideIcons.messageCircle, 'Ask Claude', 'Advice based on your log. You choose what it sees.', () => context.push('/claude')),
          ]),
          group('While you move', [
            SwitchListTile(
              title: Text('Read out each kilometre', style: body(17, weight: FontWeight.w600)),
              value: profile.voice,
              onChanged: (v) => journal.set({'voice_splits': '$v'}),
            ),
          ]),
          group('Look and feel', [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final (id, label) in const [('system', 'Automatic'), ('light', 'Light'), ('dark', 'Dark'), ('amoled', 'Black')])
                    ChoiceChip(label: Text(label), selected: profile.theme == id, onSelected: (_) => journal.set({'theme_mode': id})),
                ],
              ),
            ),
            SwitchListTile(
              title: Text('Vibrate on tap', style: body(17, weight: FontWeight.w600)),
              value: profile.haptics,
              onChanged: (v) => journal.set({'haptics_enabled': '$v'}),
            ),
          ]),
          group('Your data', [
            link(LucideIcons.fileText, 'Share a report', 'A PDF for yourself or your doctor', () async {
              final window = await showDialog<int>(
                context: context,
                builder: (c) => SimpleDialog(
                  title: const Text('Report period'),
                  children: [
                    for (final n in [7, 30, 90])
                      SimpleDialogOption(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14), onPressed: () => Navigator.pop(c, n), child: Text('Last $n days', style: body(17))),
                  ],
                ),
              );
              if (window == null) return;
              try {
                await Printing.sharePdf(bytes: await pdfOf(days, profile, window: window), filename: 'waddle-report-$todayIso.pdf');
              } catch (e) {
                if (context.mounted) showNote(context, 'Could not make the report: $e');
              }
            }),
            link(LucideIcons.table, 'Export a spreadsheet', 'Every day as CSV', () => _save(context, 'waddle-$todayIso.csv', csvOf(days, profile))),
            link(LucideIcons.share2, 'Send a backup', 'To WhatsApp, Google Drive or anywhere else. ${_backupAge(profile)}', () async {
              try {
                if (await shareBackup(ref.read(databaseProvider))) await journal.set({'backup_at': todayIso});
              } catch (e) {
                if (context.mounted) showNote(context, 'Could not make the backup: $e');
              }
            }),
            link(LucideIcons.download, 'Save a backup to this phone', 'One file with everything. It is not encrypted.', () async {
              final json = await exportBackup(ref.read(databaseProvider));
              if (context.mounted) await _save(context, 'waddle-backup-$todayIso.json', json);
            }),
            link(LucideIcons.upload, 'Restore a backup', 'In WhatsApp, save the file to the phone first. Drive files can be picked directly.', () => _restore(context, ref)),
          ]),
          group('About', [
            link(LucideIcons.gitFork, 'Free and open source', 'Tap to copy the link to the code', () async {
              await Clipboard.setData(const ClipboardData(text: _source));
              if (context.mounted) showNote(context, 'Link copied.');
            }),
            link(LucideIcons.scrollText, 'Licences', 'Software and fonts used in this app', () => showLicensePage(context: context, applicationName: 'Waddle')),
          ]),
          Text(
            'Waddle has no account, no ads and no server. Your log and routes never leave this phone unless you send them. It goes online only to load maps, and for the Claude chat if you add a key. It is not medical advice. If you are worried about your weight or eating, talk to a doctor.',
            textAlign: TextAlign.center,
            style: body(14, color: muted),
          ),
        ],
      ),
    );
  }
}
