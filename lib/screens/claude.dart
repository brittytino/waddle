import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:share_plus/share_plus.dart' hide Share;

import '../core/summary.dart';
import '../core/theme.dart';
import '../data/providers.dart';
import '../services/claude.dart';
import '../services/native.dart';
import '../widgets/common.dart';

int _windowOf(Map<String, String> v) => int.tryParse(v['claude_window'] ?? '') ?? 30;
Set<Share> _shareOf(Map<String, String> v) => {
      for (final s in Share.values)
        if ((v['claude_share_${s.name}'] ?? '${s.standard}') == 'true') s,
    };

String _summary(WidgetRef ref) {
  final profile = ref.read(profileProvider).value!;
  return summaryFor(
    profile, ref.read(daysProvider).value ?? const [], ref.read(sessionsProvider).value ?? const [],
    window: _windowOf(profile.values), share: _shareOf(profile.values), plays: ref.read(playsProvider).value ?? const [],
  );
}

/// Choosing what Claude may know, and sending it there.
class AskClaudeScreen extends ConsumerWidget {
  const AskClaudeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value;
    final ready = ref.watch(daysProvider).hasValue && ref.watch(sessionsProvider).hasValue && ref.watch(playsProvider).hasValue;
    if (profile == null || !ready) return const Loading();
    final journal = ref.read(journalProvider);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final (window, share) = (_windowOf(profile.values), _shareOf(profile.values));

    Future<void> send(String question) async {
      final text = '$question\n\n${_summary(ref)}';
      if (await ref.read(nativeProvider).sendToClaude(text)) return;
      if (!context.mounted) return;
      showNote(context, 'The Claude app is not on this phone, so pick where to send it.');
      await SharePlus.instance.share(ShareParams(text: text));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Ask Claude')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
        children: [
          Text('Send your log to the Claude app with a question. It works with a free Claude account.', style: body(16, color: muted)),
          const SizedBox(height: 16),
          for (final (title, question) in askFor)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Tile(
                padding: EdgeInsets.zero,
                child: ListTile(
                  title: Text(title, style: display(18)),
                  subtitle: Padding(padding: const EdgeInsets.only(top: 4), child: Text(question, style: body(15, color: muted))),
                  trailing: const Icon(LucideIcons.send, size: 19),
                  onTap: () => send(question),
                ),
              ),
            ),
          const SizedBox(height: 12),
          Text('What Claude gets', style: display(21)),
          const SizedBox(height: 8),
          Tile(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(spacing: 8, children: [
                    for (final n in [7, 30, 90]) ChoiceChip(label: Text('$n days'), selected: window == n, onSelected: (_) => journal.set({'claude_window': '$n'})),
                  ]),
                ),
              ),
              for (final s in Share.values)
                CheckboxListTile(
                  title: Text(s.label, style: body(16, weight: FontWeight.w600)),
                  value: share.contains(s),
                  onChanged: (v) => journal.set({'claude_share_${s.name}': '$v'}),
                ),
              ListTile(
                leading: const Icon(LucideIcons.eye, size: 20),
                title: Text('See exactly what is sent', style: body(16, weight: FontWeight.w600)),
                onTap: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (c) => DraggableScrollableSheet(
                    expand: false,
                    initialChildSize: 0.8,
                    maxChildSize: 0.95,
                    builder: (c, scroll) => ListView(controller: scroll, padding: const EdgeInsets.all(22), children: [
                      SelectableText(_summary(ref), style: body(15)),
                      const SizedBox(height: 14),
                      SolidButton('Copy', icon: LucideIcons.copy, color: AppColors.cream, onTap: () {
                        Clipboard.setData(ClipboardData(text: _summary(ref)));
                        Navigator.pop(c);
                      }),
                    ]),
                  ),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 8),
          Text('Your name and your routes are never included.', style: body(14, color: muted)),
          const SizedBox(height: 22),
          Panel(
            color: AppColors.cream,
            onTap: () => context.push('/chat'),
            child: Row(children: [
              const Icon(LucideIcons.messageCircle, size: 30, color: AppColors.ink),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Chat inside Waddle', style: display(21, color: AppColors.ink)),
                  Text('Needs your own API key from Anthropic, which is paid by use.', style: body(15, color: AppColors.ink)),
                ]),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}

/// The conversation itself, over the user's own key.
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  late final ClaudeChat _chat = ref.read(claudeProvider);
  final _text = TextEditingController();
  bool? _hasKey;

  @override
  void initState() {
    super.initState();
    _chat.load();
    _look();
  }

  Future<void> _look() async {
    String? key;
    try {
      key = await ref.read(keyStoreProvider).read();
    } catch (_) {
      // An unreadable key store is the same as no key.
    }
    if (mounted) setState(() => _hasKey = (key ?? '').isNotEmpty);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _ask(String question) async {
    final q = question.trim();
    if (q.isEmpty || _chat.busy) return;
    _text.clear();
    await _chat.ask(q, log: _summary(ref));
    if (mounted && _chat.problem != null) _text.text = q;
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..watch(profileProvider)
      ..watch(daysProvider)
      ..watch(sessionsProvider)
      ..watch(playsProvider);
    if (_hasKey == null || !ref.read(profileProvider).hasValue) return const Loading();
    if (!_hasKey!) return _KeyForm(onSaved: _look);
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: _chat,
      builder: (context, _) {
        final lines = [..._chat.lines, if (_chat.busy) (mine: false, text: _chat.writing)];
        return Scaffold(
          appBar: AppBar(
            title: const Text('Claude'),
            actions: [
              if (!_chat.empty) IconButton(tooltip: 'New conversation', icon: const Icon(LucideIcons.squarePen, size: 20), onPressed: _chat.clear),
              IconButton(
                tooltip: 'Remove the API key',
                icon: const Icon(LucideIcons.keyRound, size: 20),
                onPressed: () async {
                  final sure = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: const Text('Remove the API key?'),
                      content: const Text('It is deleted from this phone. The conversation stays.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Keep it')),
                        TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Remove')),
                      ],
                    ),
                  );
                  if (sure != true) return;
                  await ref.read(keyStoreProvider).write(null);
                  await _look();
                },
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: Column(children: [
              Expanded(
                child: ListView(
                  reverse: true,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  children: [
                    if (_chat.problem case final p?)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(p.text, style: body(16, color: scheme.error)),
                          if (p.badKey) TextButton(onPressed: () => setState(() => _hasKey = false), child: const Text('Enter another key')),
                        ]),
                      ),
                    for (final l in lines.reversed)
                      Align(
                        alignment: l.mine ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: EdgeInsets.only(top: 10, left: l.mine ? 44 : 0, right: l.mine ? 0 : 20),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(color: l.mine ? AppColors.yellow : scheme.surfaceContainer, borderRadius: BorderRadius.circular(20)),
                          child: l.text.isEmpty
                              ? Text('Thinking', style: body(16, color: scheme.onSurfaceVariant))
                              : SelectableText.rich(simpleMarkdown(l.text, body(16, color: l.mine ? AppColors.ink : scheme.onSurface))),
                        ),
                      ),
                    if (lines.isEmpty) ...[
                      for (final (title, question) in askFor.reversed)
                        Align(alignment: Alignment.centerLeft, child: Padding(padding: const EdgeInsets.only(top: 8), child: ActionChip(label: Text(title), onPressed: () => _ask(question)))),
                      Text('Claude gets the parts of your log you ticked on the last screen, once, when the conversation begins.', style: body(15, color: scheme.onSurfaceVariant)),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Expanded(
                    child: TextField(controller: _text, minLines: 1, maxLines: 5, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(hintText: 'Ask something')),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filled(
                    tooltip: _chat.busy ? 'Stop' : 'Send',
                    style: IconButton.styleFrom(backgroundColor: AppColors.yellow, foregroundColor: AppColors.ink, minimumSize: const Size(52, 52)),
                    onPressed: _chat.busy ? _chat.stop : () => _ask(_text.text),
                    icon: Icon(_chat.busy ? LucideIcons.square : LucideIcons.arrowUp),
                  ),
                ]),
              ),
            ]),
          ),
        );
      },
    );
  }
}

/// Bold text, headings and bullets, which is all a short answer needs.
TextSpan simpleMarkdown(String text, TextStyle style) {
  final bold = style.copyWith(fontWeight: FontWeight.w700);
  final spans = <TextSpan>[];
  for (final (i, raw) in text.trim().split('\n').indexed) {
    if (i > 0) spans.add(const TextSpan(text: '\n'));
    final heading = RegExp(r'^#{1,6}\s+').hasMatch(raw);
    final line = raw.replaceFirst(RegExp(r'^#{1,6}\s+'), '').replaceFirstMapped(RegExp(r'^(\s*)[-*]\s+'), (m) => '${m[1]}•  ');
    for (final (j, part) in line.split('**').indexed) {
      if (part.isNotEmpty) spans.add(TextSpan(text: part, style: heading || j.isOdd ? bold : null));
    }
  }
  return TextSpan(style: style, children: spans);
}

class _KeyForm extends ConsumerStatefulWidget {
  final VoidCallback onSaved;

  const _KeyForm({required this.onSaved});

  @override
  ConsumerState<_KeyForm> createState() => _KeyFormState();
}

class _KeyFormState extends ConsumerState<_KeyForm> {
  final _key = TextEditingController();

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Your API key')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          children: [
            Text('This is optional. The other screen sends your log to the Claude app for free.', style: body(17, weight: FontWeight.w600)),
            const SizedBox(height: 12),
            Text(
              'Chatting here uses Claude Opus 5.6 through your own Anthropic account. You make a key at platform.claude.com and Anthropic bills you for what you use, at the time of writing 4 dollars per million tokens read and 20 per million written (a token is a bit less than a word). A short conversation costs a few cents.\n\n'
              'Your questions and the parts of the log you ticked go to Anthropic, which keeps them for up to 30 days. If a safety filter stops an answer, another Claude model answers instead.\n\n'
              'The key is stored encrypted on this phone only. It is not in your backups.',
              style: body(16, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 18),
            TextField(controller: _key, obscureText: true, autocorrect: false, enableSuggestions: false, decoration: const InputDecoration(hintText: 'sk-ant-...'), onChanged: (_) => setState(() {})),
            const SizedBox(height: 16),
            SolidButton('Save the key', icon: LucideIcons.keyRound, color: AppColors.green, onTap: _key.text.trim().length < 20
                ? null
                : () async {
                    try {
                      await ref.read(keyStoreProvider).write(_key.text.trim());
                      widget.onSaved();
                    } catch (e) {
                      if (context.mounted) showNote(context, 'The phone could not store the key: $e');
                    }
                  }),
          ],
        ),
      );
}
