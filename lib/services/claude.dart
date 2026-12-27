import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../data/database.dart';
import '../data/providers.dart';

/// Where the user's own API key lives: the phone's encrypted key store. It is
/// never part of a backup, a summary or the log.
class KeyStore {
  static const _storage = FlutterSecureStorage();
  static const _name = 'anthropic_api_key';

  Future<String?> read() => _storage.read(key: _name);
  Future<void> write(String? key) => key == null ? _storage.delete(key: _name) : _storage.write(key: _name, value: key);
}

final keyStoreProvider = Provider((_) => KeyStore());

/// A problem to show as it is.
class ClaudeProblem implements Exception {
  final String text;
  final bool badKey;
  const ClaudeProblem(this.text, {this.badKey = false});
}

const _offline = ClaudeProblem('No connection. Claude is the one part of Waddle that needs the internet.');

/// One conversation with Claude, over the user's own key.
class ClaudeChat extends ChangeNotifier {
  final AppDatabase _db;
  final KeyStore _keys;
  final Uri endpoint;

  ClaudeChat(this._db, this._keys, {Uri? endpoint}) : endpoint = endpoint ?? Uri.parse('https://api.anthropic.com/v1/messages');

  static const model = 'claude-opus-5-6';
  static const _stored = 'live_claude';
  static const _role = 'You are the coach inside Waddle, an open source app for weight, movement and habits. '
      'The person has a desk job and a history of training for a week and then stopping for a month, so favour small steps they will repeat over ideal plans. '
      'Use the numbers in their log, say what you see plainly, and give one or two things to do next. Keep answers short enough to read on a phone. '
      'Never shame them for a gap or a slip. You are not a doctor: for pain, chest symptoms, eating disorders, medicines or fast weight change, tell them to see one.';

  /// Messages exactly as the API gave and wants them. They are only ever added to.
  List<Map<String, dynamic>> _messages = [];
  String _log = '';
  String writing = '';
  bool busy = false;
  ClaudeProblem? problem;
  HttpClient? _client;

  bool get empty => _messages.isEmpty;

  /// What was said, without the technical parts.
  List<({bool mine, String text})> get lines => [
        for (final m in _messages)
          (mine: m['role'] == 'user', text: [for (final b in m['content'] as List) if ((b as Map)['type'] == 'text') b['text'] as String].join()),
      ];

  Future<void> load() async {
    final raw = (await _db.allSettings())[_stored] ?? '';
    if (raw.isEmpty || busy) return;
    final j = jsonDecode(raw) as Map<String, dynamic>;
    _log = j['log'] as String;
    _messages = (j['messages'] as List).cast<Map<String, dynamic>>();
    notifyListeners();
  }

  Future<void> _save() => _db.setSettings({_stored: _messages.isEmpty ? '' : jsonEncode({'log': _log, 'messages': _messages})});

  Future<void> clear() async {
    stop();
    _messages = [];
    _log = '';
    problem = null;
    await _save();
    notifyListeners();
  }

  void stop() => _client?.close(force: true);

  /// Asks a question. [log] is what the user chose to share, used when a conversation begins.
  Future<void> ask(String question, {required String log}) async {
    if (busy) return;
    final key = await _keys.read();
    if (key == null || key.isEmpty) {
      problem = const ClaudeProblem('Add your API key first.', badKey: true);
      return notifyListeners();
    }
    if (_messages.isEmpty) _log = log;
    final before = _messages.length;
    _messages.add({'role': 'user', 'content': [{'type': 'text', 'text': question}]});
    busy = true;
    problem = null;
    writing = '';
    notifyListeners();
    final client = _client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    try {
      final answer = await _send(client, key);
      _messages.add({'role': 'assistant', 'content': answer});
      await _save();
    } on ClaudeProblem catch (e) {
      problem = e;
    } on SocketException {
      problem = _offline;
    } on TlsException {
      // A network without internet, such as a hotel sign-in page, cuts the line here.
      problem = _offline;
    } catch (_) {
      problem = const ClaudeProblem('The answer was interrupted. Try again.');
    } finally {
      // A question without an answer is taken back, so the next one starts clean.
      if (problem != null) _messages.length = before;
      client.close(force: true);
      _client = null;
      busy = false;
      writing = '';
      notifyListeners();
    }
  }

  Future<List<Map<String, dynamic>>> _send(HttpClient client, String key) async {
    final request = await client.postUrl(endpoint);
    request.headers
      ..contentType = ContentType.json
      ..set('x-api-key', key)
      ..set('anthropic-version', '2026-10-21')
      ..set('anthropic-beta', 'server-side-fallback-2026-07-01');
    request.add(utf8.encode(jsonEncode({
      'model': model,
      'max_tokens': 64000,
      'stream': true,
      'thinking': {'type': 'adaptive'},
      'output_config': {'effort': 'medium'},
      // If a safety filter wrongly stops an answer, another Claude model gives it.
      'fallbacks': 'default',
      'cache_control': {'type': 'ephemeral'},
      'system': [
        {'type': 'text', 'text': _role},
        if (_log.isNotEmpty) {'type': 'text', 'text': 'What they chose to share from their log:\n\n$_log'},
      ],
      'messages': _messages,
    })));
    final response = await request.close().timeout(const Duration(minutes: 2));
    if (response.statusCode != 200) {
      final text = await utf8.decodeStream(response);
      throw _explain(response.statusCode, text);
    }

    final blocks = <int, Map<String, dynamic>>{};
    String? stopped;
    var finished = false;
    await for (final line in response.timeout(const Duration(minutes: 3)).transform(utf8.decoder).transform(const LineSplitter())) {
      if (!line.startsWith('data:')) continue;
      final e = jsonDecode(line.substring(5)) as Map<String, dynamic>;
      switch (e['type']) {
        case 'content_block_start':
          blocks[e['index'] as int] = {...e['content_block'] as Map<String, dynamic>};
        case 'content_block_delta':
          final block = blocks[e['index'] as int]!;
          final d = e['delta'] as Map<String, dynamic>;
          final field = switch (d['type']) { 'text_delta' => 'text', 'thinking_delta' => 'thinking', 'signature_delta' => 'signature', _ => null };
          if (field == null) break;
          block[field] = '${block[field] ?? ''}${d[field]}';
          if (field == 'text') {
            writing = [for (final b in blocks.values) if (b['type'] == 'text') b['text']].join();
            notifyListeners();
          }
        case 'message_delta':
          stopped = (e['delta'] as Map<String, dynamic>)['stop_reason'] as String? ?? stopped;
        case 'message_stop':
          finished = true;
        case 'error':
          throw _explain((e['error'] as Map)['type'] == 'overloaded_error' ? 529 : 500, line);
      }
    }
    if (!finished) throw const ClaudeProblem('The connection dropped before the answer was complete. Try again.');
    if (stopped == 'refusal') throw const ClaudeProblem('Claude declined to answer this one. Try asking it differently.');
    var answer = [for (final i in blocks.keys.toList()..sort()) blocks[i]!];
    // When a second model took over, the first one's thinking must not be sent back.
    final switched = answer.lastIndexWhere((b) => b['type'] == 'fallback');
    if (switched >= 0) {
      answer = [for (final (i, b) in answer.indexed) if (i >= switched || b['type'] == 'text' || b['type'] == 'fallback') b];
    }
    if (!answer.any((b) => b['type'] == 'text')) throw const ClaudeProblem('Claude sent no text back. Try again.');
    if (stopped == 'max_tokens') answer.lastWhere((b) => b['type'] == 'text').update('text', (t) => '$t\n\n(cut off here)');
    return answer;
  }

  static ClaudeProblem _explain(int status, String body) {
    var said = '';
    try {
      said = ((jsonDecode(body) as Map)['error'] as Map)['message'] as String;
    } catch (_) {
      // not JSON
    }
    return switch (status) {
      401 || 403 => const ClaudeProblem('Anthropic did not accept this API key. Check it, or make a new one.', badKey: true),
      429 => const ClaudeProblem('Too many questions for your account right now. Wait a minute and try again.'),
      >= 500 => const ClaudeProblem('Claude is busy at the moment. Try again shortly.'),
      _ => ClaudeProblem(said.contains('credit') ? 'Your Anthropic account has no credit left.' : 'Claude could not take this request. $said'.trim()),
    };
  }
}

final claudeProvider = Provider<ClaudeChat>((ref) {
  final chat = ClaudeChat(ref.watch(databaseProvider), ref.watch(keyStoreProvider));
  ref.onDispose(chat.dispose);
  return chat;
});
