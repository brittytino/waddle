import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:xml/xml.dart';

import '../core/movement.dart';

/// A workout read from a file a watch made.
typedef Workout = ({String kind, DateTime start, int seconds, double metres, int kcal, List<Point> points, int? heart, int? top});

/// Reads GPX, TCX and FIT, which between them cover almost every sports watch.
Workout readWorkout(String name, Uint8List bytes) {
  final ending = name.toLowerCase().split('.').last;
  try {
    if (ending == 'fit' || bytes.length > 12 && ascii.decode(bytes.sublist(8, 12), allowInvalid: true) == '.FIT') return _fit(bytes);
    final doc = XmlDocument.parse(utf8.decode(bytes, allowMalformed: true));
    return doc.rootElement.localName == 'gpx' ? _gpx(doc) : _tcx(doc);
  } on FormatException {
    rethrow;
  } catch (_) {
    throw FormatException('$name is damaged or not a GPX, TCX or FIT file.');
  }
}

typedef _Raw = ({DateTime at, double? lat, double? lon, double? alt, int? heart, double? metres});

Workout _build(String kind, List<_Raw> raw, {double? metres, int? kcal, int? seconds}) {
  if (raw.isEmpty) throw const FormatException('There is no recorded activity in this file.');
  final start = raw.first.at;
  final placed = [for (final r in raw) if (r.lat != null && r.lon != null) r];
  // A watch may write a point every second; five metres apart is plenty to draw and measure.
  final points = <Point>[];
  var measured = 0.0;
  for (final (i, r) in placed.indexed) {
    final step = points.isEmpty ? 0.0 : metresBetween(points.last.lat, points.last.lon, r.lat!, r.lon!);
    if (points.isNotEmpty && step < 5 && i < placed.length - 1) continue;
    measured += step;
    points.add(Point(r.lat!, r.lon!, r.at.difference(start).inSeconds, alt: r.alt, heart: r.heart));
  }
  final hearts = [for (final r in raw) if (r.heart != null && r.heart! > 0) r.heart!];
  return (
    kind: kind, start: start.toLocal(), seconds: seconds ?? raw.last.at.difference(start).inSeconds,
    metres: metres ?? raw.lastWhere((r) => r.metres != null, orElse: () => raw.last).metres ?? measured, kcal: kcal ?? 0, points: points,
    heart: hearts.isEmpty ? null : hearts.reduce((a, b) => a + b) ~/ hearts.length, top: hearts.isEmpty ? null : hearts.reduce(math.max),
  );
}

String _kindOf(String text, {double? speed}) {
  final t = text.toLowerCase();
  if (t.contains('run') || t.contains('jog')) return 'run';
  if (t.contains('cycl') || t.contains('bik') || t.contains('ride')) return 'ride';
  if (t.contains('walk') || t.contains('hik')) return 'walk';
  if (t.contains('strength') || t.contains('gym') || t.contains('weight')) return 'gym';
  if (speed == null || t.isNotEmpty && t != 'other') return speed == null ? 'sport' : _bySpeed(speed);
  return _bySpeed(speed);
}

String _bySpeed(double s) => s > 4.2 ? 'ride' : s > 2.1 ? 'run' : 'walk';

Iterable<XmlElement> _all(XmlNode n, String name) => n.descendantElements.where((e) => e.localName == name);
String? _text(XmlNode n, String name) => _all(n, name).firstOrNull?.innerText.trim();

Workout _gpx(XmlDocument doc) {
  final raw = <_Raw>[
    for (final p in _all(doc, 'trkpt'))
      if (DateTime.tryParse(_text(p, 'time') ?? '') case final at?)
        (at: at, lat: double.parse(p.getAttribute('lat')!), lon: double.parse(p.getAttribute('lon')!), alt: double.tryParse(_text(p, 'ele') ?? ''), heart: int.tryParse(_text(p, 'hr') ?? ''), metres: null),
  ];
  final w = _build('walk', raw);
  final track = _all(doc, 'trk').firstOrNull;
  final type = track?.childElements.where((e) => e.localName == 'type').firstOrNull?.innerText ?? '';
  return (kind: _kindOf(type, speed: w.seconds == 0 ? 0 : w.metres / w.seconds), start: w.start, seconds: w.seconds, metres: w.metres, kcal: 0, points: w.points, heart: w.heart, top: w.top);
}

Workout _tcx(XmlDocument doc) {
  final raw = <_Raw>[
    for (final p in _all(doc, 'Trackpoint'))
      if (DateTime.tryParse(_text(p, 'Time') ?? '') case final at?)
        (
          at: at, lat: double.tryParse(_text(p, 'LatitudeDegrees') ?? ''), lon: double.tryParse(_text(p, 'LongitudeDegrees') ?? ''),
          alt: double.tryParse(_text(p, 'AltitudeMeters') ?? ''), heart: int.tryParse(_all(p, 'HeartRateBpm').firstOrNull?.innerText.trim() ?? ''),
          metres: double.tryParse(_text(p, 'DistanceMeters') ?? ''),
        ),
  ];
  double sum(String name) => _all(doc, 'Lap').expand((l) => l.childElements.where((e) => e.localName == name)).fold(0.0, (a, e) => a + (double.tryParse(e.innerText) ?? 0));
  final (metres, seconds) = (sum('DistanceMeters'), sum('TotalTimeSeconds').round());
  return _build(
    _kindOf(_all(doc, 'Activity').firstOrNull?.getAttribute('Sport') ?? '', speed: seconds == 0 ? null : metres / seconds), raw,
    metres: metres > 0 ? metres : null, kcal: sum('Calories').round(), seconds: seconds > 0 ? seconds : null,
  );
}

/// FIT is Garmin's compact binary format, also used by Coros, Suunto, Wahoo, Amazfit and others.
/// Definitions say how the data messages after them are laid out.
Workout _fit(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  final header = bytes[0];
  final end = math.min(bytes.length, header + data.getUint32(4, Endian.little));
  final layouts = <int, ({int message, Endian endian, List<({int id, int size, int type})> fields, int extra})>{};
  final raw = <_Raw>[];
  final epoch = DateTime.utc(1989, 12, 31);
  int? stamp;
  int? sport;
  double? metres;
  int? kcal;
  int? seconds;
  var at = header;

  num? read(int offset, int size, int type, Endian e) {
    final code = type & 0x1f;
    // The largest value of each type means "not measured".
    return switch ((code, size)) {
      (0 || 2 || 13, 1) => data.getUint8(offset) == 0xff ? null : data.getUint8(offset),
      (1, 1) => data.getInt8(offset) == 0x7f ? null : data.getInt8(offset),
      (3, 2) => data.getInt16(offset, e) == 0x7fff ? null : data.getInt16(offset, e),
      (4 || 11, 2) => data.getUint16(offset, e) == 0xffff ? null : data.getUint16(offset, e),
      (5, 4) => data.getInt32(offset, e) == 0x7fffffff ? null : data.getInt32(offset, e),
      (6 || 12, 4) => data.getUint32(offset, e) == 0xffffffff ? null : data.getUint32(offset, e),
      (8, 4) => data.getFloat32(offset, e),
      (9, 8) => data.getFloat64(offset, e),
      _ => null,
    };
  }

  while (at < end) {
    final head = bytes[at++];
    final squeezed = head & 0x80 != 0;
    final local = squeezed ? head >> 5 & 3 : head & 15;
    if (!squeezed && head & 0x40 != 0) {
      final e = bytes[at + 1] == 1 ? Endian.big : Endian.little;
      final message = data.getUint16(at + 2, e);
      final n = bytes[at + 4];
      at += 5;
      final fields = [for (var i = 0; i < n; i++) (id: bytes[at + i * 3], size: bytes[at + i * 3 + 1], type: bytes[at + i * 3 + 2])];
      at += n * 3;
      var extra = 0;
      if (head & 0x20 != 0) {
        final m = bytes[at++];
        for (var i = 0; i < m; i++) {
          extra += bytes[at + i * 3 + 1];
        }
        at += m * 3;
      }
      layouts[local] = (message: message, endian: e, fields: fields, extra: extra);
      continue;
    }
    final layout = layouts[local];
    if (layout == null) throw const FormatException('This FIT file is damaged.');
    final v = <int, num>{};
    for (final f in layout.fields) {
      if (at + f.size > bytes.length) throw const FormatException('This FIT file is cut off.');
      final x = read(at, f.size, f.type, layout.endian);
      if (x != null) v[f.id] = x;
      at += f.size;
    }
    at += layout.extra;
    if (squeezed && stamp != null) {
      // Only the last five bits of the time are stored.
      final low = head & 31;
      stamp += (low - (stamp & 31)) & 31;
    } else if (v[253] != null) {
      stamp = v[253]!.toInt();
    }
    if (layout.message == 20 && stamp != null) {
      double? degrees(num? s) => s == null ? null : s * 180 / 2147483648;
      final alt = v[78] ?? v[2];
      raw.add((
        at: epoch.add(Duration(seconds: stamp)), lat: degrees(v[0]), lon: degrees(v[1]), alt: alt == null ? null : alt / 5 - 500,
        heart: v[3]?.toInt(), metres: v[5] == null ? null : v[5]! / 100,
      ));
    } else if (layout.message == 18) {
      sport ??= v[5]?.toInt();
      if (v[9] != null) metres = (metres ?? 0) + v[9]! / 100;
      if (v[11] != null) kcal = (kcal ?? 0) + v[11]!.toInt();
      if (v[8] != null) seconds = (seconds ?? 0) + v[8]! ~/ 1000;
    }
  }
  final kind = switch (sport) { 1 => 'run', 2 || 21 => 'ride', 11 || 17 => 'walk', 4 || 10 => 'gym', _ => 'sport' };
  return _build(kind, raw, metres: metres, kcal: kcal, seconds: seconds);
}
