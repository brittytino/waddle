import 'dart:convert';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../data/database.dart';

/// Reads the listening history out of a SimpMusic backup: a zip file with that
/// app's database inside. Only songs, artists and times are taken.
Future<List<Play>> readSimpMusic(String backup) async {
  final temp = await getTemporaryDirectory();
  final work = await temp.createTemp('music');
  try {
    return await Isolate.run(() => _read(backup, work.path));
  } finally {
    await work.delete(recursive: true);
  }
}

List<Play> _read(String backup, String work) {
  final out = p.join(work, 'music.db');
  // Read from the file piece by piece, because a backup may hold gigabytes of songs.
  final input = InputFileStream(backup);
  try {
    final Archive zip;
    try {
      zip = ZipDecoder().decodeStream(input);
    } catch (_) {
      throw const FormatException('This is not a SimpMusic backup. In SimpMusic open Settings, Backup, and pick the file it makes.');
    }
    final entry = zip.files.where((f) => f.isFile && p.basename(f.name) == 'Music Database').firstOrNull;
    if (entry == null) throw const FormatException('There is no SimpMusic database in this file.');
    final to = OutputFileStream(out);
    entry.writeContent(to);
    to.closeSync();
  } finally {
    input.closeSync();
  }
  final Database db;
  try {
    db = sqlite3.open(out);
    db.select('SELECT 1 FROM song LIMIT 1');
  } on SqliteException {
    throw const FormatException('The database in this backup could not be read.');
  }
  try {
    if (db.select("SELECT 1 FROM sqlite_master WHERE name = 'playback_event'").isEmpty) {
      throw const FormatException('This backup is from an older SimpMusic without a dated history. Update SimpMusic, listen for a while and make a new backup.');
    }
    return [
      for (final r in db.select('SELECT e.timestamp at, e.listenedSecond s, g.title title, g.artistName artist FROM playback_event e JOIN song g ON g.videoId = e.videoId ORDER BY e.timestamp'))
        if (_time(r['at']) case final at?)
          Play(at: at, title: r['title'] as String, artist: _artists(r['artist']), seconds: (r['s'] as num? ?? 0).toInt()),
    ];
  } on SqliteException {
    throw const FormatException('This version of SimpMusic keeps its history in a way Waddle does not know yet.');
  } finally {
    db.close();
  }
}

/// SimpMusic writes the local clock time as if it were UTC, so it is read back as local.
int? _time(Object? v) {
  if (v is String) return DateTime.tryParse(v)?.millisecondsSinceEpoch;
  if (v is! int) return null;
  final u = DateTime.fromMillisecondsSinceEpoch(v, isUtc: true);
  return DateTime(u.year, u.month, u.day, u.hour, u.minute, u.second, u.millisecond).millisecondsSinceEpoch;
}

String _artists(Object? v) {
  if (v is! String || v.isEmpty) return '';
  try {
    return (jsonDecode(v) as List).join(', ');
  } catch (_) {
    return v;
  }
}
