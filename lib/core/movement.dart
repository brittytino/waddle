import 'dart:convert';
import 'dart:math' as math;

// Routes, distances and estimates. Everything is worked out on the phone.

/// One place on a route. [at] is seconds since the start, [alt] metres above the sea,
/// [heart] beats per minute.
class Point {
  final double lat;
  final double lon;
  final int at;
  final double? alt;
  final int? heart;

  const Point(this.lat, this.lon, this.at, {this.alt, this.heart});
}

/// A raw GPS reading. [speed] in metres per second and [heading] in degrees come from
/// the satellites' Doppler shift, which is far steadier than comparing positions.
class Fix {
  final double lat;
  final double lon;
  final double accuracy;
  final double? altitude;
  final double? speed;
  final double? speedAccuracy;
  final double? heading;

  const Fix(this.lat, this.lon, this.accuracy, {this.altitude, this.speed, this.speedAccuracy, this.heading});
}

double metresBetween(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371008.8;
  double rad(double d) => d * math.pi / 180;
  final a = math.pow(math.sin(rad(lat2 - lat1) / 2), 2) +
      math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(rad(lon2 - lon1) / 2), 2);
  return 2 * r * math.asin(math.sqrt(a));
}

/// Smooths GPS readings with a Kalman filter: it predicts the next place from the last
/// position and speed, then trusts each reading as far as its stated accuracy deserves.
class GpsFilter {
  /// How quickly speed can change, in metres per second squared.
  final double agility;
  final _east = _Axis(), _north = _Axis();
  double _lat0 = 0, _lon0 = 0, _time = 0;
  int _odd = 0;
  bool _started = false;

  GpsFilter(String kind) : agility = switch (kind) { 'walk' => 0.5, 'run' => 0.9, _ => 1.2 };

  void reset() => _started = false;

  /// The corrected place, or null when the reading is a jump. [at] is in seconds.
  ({double lat, double lon, double accuracy})? add(Fix f, double at) {
    if (f.accuracy > 50 || f.accuracy <= 0) return null;
    final sigma = math.max(f.accuracy, 2.5);
    if (!_started || at - _time > 30) {
      _started = true;
      _odd = 0;
      _lat0 = f.lat;
      _lon0 = f.lon;
      _time = at;
      _east.start(sigma);
      _north.start(sigma);
      return (lat: f.lat, lon: f.lon, accuracy: sigma);
    }
    final dt = at - _time;
    if (dt < 0) return null;
    _time = at;
    _east.predict(dt, agility);
    _north.predict(dt, agility);
    const perDegree = 111195.0;
    final shrink = math.cos(_lat0 * math.pi / 180);
    final (x, y) = ((f.lon - _lon0) * perDegree * shrink, (f.lat - _lat0) * perDegree);

    // Reflections off buildings put single readings far away. Several in a row are real.
    final off = math.sqrt(math.pow(x - _east.p, 2) + math.pow(y - _north.p, 2));
    if (off > 4 * math.sqrt(_east.pp + sigma * sigma) + 5) {
      if (++_odd < 4) return null;
      reset();
      return add(f, at);
    }
    _odd = 0;
    _east.place(x, sigma);
    _north.place(y, sigma);
    if ((f.speed, f.speedAccuracy) case (final speed?, final sa?) when sa > 0 && sa < 3) {
      final error = math.max(sa, 0.3);
      if (speed < 0.3) {
        _east.move(0, error);
        _north.move(0, error);
      } else if (f.heading != null) {
        final h = f.heading! * math.pi / 180;
        _east.move(speed * math.sin(h), error);
        _north.move(speed * math.cos(h), error);
      }
    }
    return (lat: _lat0 + _north.p / perDegree, lon: _lon0 + _east.p / perDegree / shrink, accuracy: math.sqrt(math.max(_east.pp, _north.pp)));
  }
}

/// Position [p] and speed [v] along one axis, with how unsure both are.
class _Axis {
  double p = 0, v = 0, pp = 0, pv = 0, vv = 0;

  void start(double sigma) {
    p = v = pv = 0;
    pp = sigma * sigma;
    vv = 4;
  }

  void predict(double dt, double agility) {
    final q = agility * agility;
    p += v * dt;
    pp += 2 * dt * pv + dt * dt * vv + q * dt * dt * dt / 3;
    pv += dt * vv + q * dt * dt / 2;
    vv += q * dt;
  }

  void place(double z, double sigma) {
    final s = pp + sigma * sigma;
    final (k, l, e) = (pp / s, pv / s, z - p);
    p += k * e;
    v += l * e;
    vv -= l * pv;
    pv *= 1 - k;
    pp *= 1 - k;
  }

  void move(double z, double sigma) {
    final s = vv + sigma * sigma;
    final (k, l, e) = (pv / s, vv / s, z - v);
    p += k * e;
    v += l * e;
    pp -= k * pv;
    pv *= 1 - l;
    vv *= 1 - l;
  }
}

/// Turns places into a route, dropping the wander of standing still and impossible jumps.
class RouteBuilder {
  final String kind;
  final List<Point> points = [];
  double metres = 0;

  /// Seconds spent moving. Standing at a traffic light does not count.
  int movingSeconds = 0;

  /// True until the next reading, so that a pause is not drawn as distance.
  bool _broken = false;

  RouteBuilder(this.kind);

  /// Faster than this is a GPS jump, or a car. In metres per second.
  double get _topSpeed => switch (kind) { 'walk' => 3.5, 'run' => 9, _ => 25 };

  void pause() => _broken = true;

  /// Returns whether the reading was used.
  bool add(double lat, double lon, {required double accuracy, required int at, double? alt, int? heart, double? speed}) {
    if (accuracy > 30) return false;
    final point = Point(lat, lon, at, alt: alt, heart: heart);
    if (points.isEmpty || _broken) {
      _broken = false;
      points.add(point);
      return true;
    }
    final last = points.last;
    final step = metresBetween(last.lat, last.lon, lat, lon);
    final seconds = at - last.at;
    if (seconds <= 0) return false;
    // Standing still wanders by a few metres.
    if (step < math.max(4, accuracy * 0.6)) return false;
    if (speed != null && speed < 0.3 && step < 12) return false;
    if (step / seconds > _topSpeed) return false;
    points.add(point);
    metres += step;
    movingSeconds += math.min(seconds, math.max(8, (step / 0.6).round()));
    return true;
  }
}

/// Compact storage: differences between points in 0.000001 degrees and seconds, with
/// height in decimetres and heart rate when there are any.
String encodeRoute(List<Point> points) {
  final out = <int>[];
  var (a, b, c) = (0, 0, 0);
  for (final p in points) {
    final (lat, lon) = ((p.lat * 1e6).round(), (p.lon * 1e6).round());
    out.addAll([lat - a, lon - b, p.at - c]);
    (a, b, c) = (lat, lon, p.at);
  }
  return jsonEncode({
    'p': out,
    if (points.any((p) => p.alt != null)) 'a': [for (final p in points) p.alt == null ? null : (p.alt! * 10).round()],
    if (points.any((p) => p.heart != null)) 'h': [for (final p in points) p.heart],
  });
}

/// Also reads routes from before version 2.2, a plain list with five decimals.
List<Point> decodeRoute(String source) {
  final j = jsonDecode(source);
  final n = (j is List ? j : (j as Map<String, dynamic>)['p'] as List).cast<int>();
  final scale = j is List ? 1e5 : 1e6;
  final alt = j is Map ? j['a'] as List? : null;
  final heart = j is Map ? j['h'] as List? : null;
  var (a, b, c) = (0, 0, 0);
  return [
    for (var i = 0; i + 2 < n.length; i += 3)
      () {
        a += n[i];
        b += n[i + 1];
        c += n[i + 2];
        return Point(a / scale, b / scale, c, alt: (alt?[i ~/ 3] as int?)?.let((x) => x / 10), heart: heart?[i ~/ 3] as int?);
      }(),
  ];
}

extension<T> on T {
  R let<R>(R Function(T) f) => f(this);
}

/// Metres climbed. Phone heights wander by several metres, so they are averaged first
/// and only a rise of five metres or more counts.
double climbOf(List<Point> points) {
  final raw = [for (final p in points) if (p.alt != null) p.alt!];
  if (raw.length < 20) return 0;
  final smooth = [
    for (var i = 0; i < raw.length; i++)
      () {
        final part = raw.sublist(math.max(0, i - 7), math.min(raw.length, i + 8));
        return part.reduce((a, b) => a + b) / part.length;
      }(),
  ];
  var (climb, low, high) = (0.0, smooth.first, smooth.first);
  for (final h in smooth) {
    if (h > high) high = h;
    if (h < high - 5) {
      if (high - low >= 5) climb += high - low;
      (low, high) = (h, h);
    } else if (h < low) {
      (low, high) = (h, h);
    }
  }
  return high - low >= 5 ? climb + high - low : climb;
}

/// Average and highest heart rate, or null without any.
({int average, int top})? heartOf(List<Point> points) {
  final h = [for (final p in points) if (p.heart != null) p.heart!];
  return h.isEmpty ? null : (average: (h.reduce((a, b) => a + b) / h.length).round(), top: h.reduce(math.max));
}

/// 1, 5 and 10 km, half marathon.
const recordDistances = [1000.0, 5000.0, 10000.0, 21097.5];

/// The fastest time over a distance anywhere in the route, in seconds, or null if it is shorter.
int? bestOver(List<Point> points, double metres) {
  final at = <double>[0];
  for (var i = 1; i < points.length; i++) {
    at.add(at.last + metresBetween(points[i - 1].lat, points[i - 1].lon, points[i].lat, points[i].lon));
  }
  int? best;
  var from = 0;
  for (var to = 1; to < points.length; to++) {
    while (at[to] - at[from + 1 < to ? from + 1 : from] >= metres && from + 1 < to) {
      from++;
    }
    final length = at[to] - at[from];
    if (length < metres) continue;
    final t = ((points[to].at - points[from].at) * metres / length).round();
    if (t > 0 && (best == null || t < best)) best = t;
  }
  return best;
}

/// Seconds for each full kilometre.
List<int> splitsOf(List<Point> points) {
  final splits = <int>[];
  var metres = 0.0;
  var lastAt = points.isEmpty ? 0 : points.first.at.toDouble();
  for (var i = 1; i < points.length; i++) {
    final (p, q) = (points[i - 1], points[i]);
    final step = metresBetween(p.lat, p.lon, q.lat, q.lon);
    while (step > 0 && metres + step >= (splits.length + 1) * 1000) {
      final at = p.at + (q.at - p.at) * (((splits.length + 1) * 1000 - metres) / step);
      splits.add((at - lastAt).round());
      lastAt = at;
    }
    metres += step;
  }
  return splits;
}

/// An estimate from the Compendium of Physical Activities: MET x kilograms x hours.
int kcalFor(String kind, {required double kg, required int seconds, double metres = 0}) {
  if (seconds <= 0) return 0;
  final kmh = metres / seconds * 3.6;
  final met = switch (kind) {
    'walk' => kmh < 4 ? 3.0 : kmh < 5.2 ? 3.5 : kmh < 6 ? 4.3 : 5.0,
    'run' => kmh.clamp(6.0, 18.0),
    'ride' => kmh < 16 ? 4.0 : kmh < 19 ? 6.8 : kmh < 22.5 ? 8.0 : 10.0,
    'sport' => 6.0,
    _ => 5.0,
  };
  return (met * kg * seconds / 3600).round();
}

String clockText(int seconds) {
  final (h, m, s) = (seconds ~/ 3600, seconds ~/ 60 % 60, seconds % 60);
  String two(int v) => v.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
}

String kmText(double metres) => '${(metres / 1000).toStringAsFixed(metres >= 100000 ? 0 : 2)} km';

/// Pace or speed from metres per second.
String rateText(String kind, double? speed) => speed == null || speed < 0.3 ? '-' : kind == 'ride' ? (speed * 3.6).toStringAsFixed(1) : clockText((1000 / speed).round());

/// Minutes per kilometre on foot, kilometres per hour on a bike.
String paceText(String kind, double metres, int seconds) {
  if (metres < 50 || seconds <= 0) return '-';
  if (kind == 'ride') return '${(metres / seconds * 3.6).toStringAsFixed(1)} km/h';
  return '${clockText((seconds / (metres / 1000)).round())} /km';
}

/// A standard GPX file, for OsmAnd, QGIS or any other map tool.
String gpxOf(String kind, DateTime start, List<Point> points) => '''
<?xml version="1.0" encoding="UTF-8"?>
<gpx version="1.1" creator="Waddle" xmlns="http://www.topografix.com/GPX/1/1" xmlns:gpxtpx="http://www.garmin.com/xmlschemas/TrackPointExtension/v1">
<trk><type>$kind</type><trkseg>
${points.map((p) => '<trkpt lat="${p.lat.toStringAsFixed(6)}" lon="${p.lon.toStringAsFixed(6)}">${p.alt == null ? '' : '<ele>${p.alt!.toStringAsFixed(1)}</ele>'}<time>${start.add(Duration(seconds: p.at)).toUtc().toIso8601String()}</time>${p.heart == null ? '' : '<extensions><gpxtpx:TrackPointExtension><gpxtpx:hr>${p.heart}</gpxtpx:hr></gpxtpx:TrackPointExtension></extensions>'}</trkpt>').join('\n')}
</trkseg></trk>
</gpx>
''';
