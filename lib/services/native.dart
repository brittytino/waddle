import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Small things only Android itself can do. See MainActivity.kt.
/// On other systems every call quietly returns nothing.
class Native {
  static const _channel = MethodChannel('waddle/native');

  Future<T?> _call<T>(String method, [Object? arguments]) async {
    if (defaultTargetPlatform != TargetPlatform.android || kIsWeb) return null;
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on MissingPluginException {
      return null;
    }
  }

  Future<void> speak(String text) => _call('speak', text);

  /// False when Android may stop the app to save battery while the screen is off.
  Future<bool> get mayRunLong async => await _call<bool>('mayRunLong') ?? true;
  Future<void> askToRunLong() => _call('askToRunLong');

  /// Opens the Claude app with [text] ready to send. False when it is not installed.
  Future<bool> sendToClaude(String text) async => await _call<bool>('sendToClaude', text) ?? false;

  // Music

  Future<bool> get seesMusic async => await _call<bool>('seesMusic') ?? false;
  Future<void> askToSeeMusic() => _call('askToSeeMusic');

  /// What a music app on this phone is playing now, or null.
  Future<Song?> get playing async {
    final m = await _call<Map<Object?, Object?>>('playing');
    final title = m?['title'] as String? ?? '';
    return title.isEmpty ? null : (title: title, artist: m!['artist'] as String? ?? '', app: m['app'] as String? ?? '', on: m['on'] as bool? ?? false);
  }

  /// play, next or previous.
  Future<void> music(String action) => _call('music', action);

  // Health Connect

  /// 'ready', 'install' (not on this phone yet) or 'none'.
  Future<String> get healthState async => await _call<String>('healthState') ?? 'none';
  Future<void> installHealth() => _call('installHealth');

  /// Shows Android's own permission page. Returns how many of the permissions are given.
  Future<int> askHealth() async => await _call<int>('askHealth') ?? 0;
  Future<int> get healthGranted async => await _call<int>('healthGranted') ?? 0;

  /// Workouts, and steps, sleep and weight per day, since a time in milliseconds.
  Future<Map<String, dynamic>?> readHealth(int since) async {
    final raw = await _call<Map<Object?, Object?>>('readHealth', since);
    return raw == null ? null : _plain(raw) as Map<String, dynamic>;
  }

  /// The route of one workout. Android may ask the user first. Null when there is none.
  Future<List<Map<String, dynamic>>?> healthRoute(String id) async {
    final raw = await _call<List<Object?>>('healthRoute', id);
    return raw == null ? null : (_plain(raw) as List).cast<Map<String, dynamic>>();
  }

  static Object? _plain(Object? v) => switch (v) {
        final Map<Object?, Object?> m => <String, dynamic>{for (final e in m.entries) e.key as String: _plain(e.value)},
        final List<Object?> l => [for (final x in l) _plain(x)],
        _ => v,
      };
}

typedef Song = ({String title, String artist, String app, bool on});

final nativeProvider = Provider((_) => Native());
