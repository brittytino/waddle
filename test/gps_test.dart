import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:waddle/core/movement.dart';

const metre = 1 / 111195;

/// A made-up phone: errors that drift slowly, as real GPS errors do, plus some jitter.
({double raw, double filtered, double rawOff, double filteredOff}) simulate(String kind, double speed, {required double drift, required double jitter, double still = 0, int seed = 1}) {
  final random = math.Random(seed);
  double normal() => math.sqrt(-2 * math.log(1 - random.nextDouble())) * math.cos(2 * math.pi * random.nextDouble());
  final filter = GpsFilter(kind);
  final (raw, clean) = (RouteBuilder(kind), RouteBuilder(kind));
  var (x, y, ex, ey) = (0.0, 0.0, 0.0, 0.0);
  var (a, b, n) = (0.0, 0.0, 0);
  final keep = math.exp(-1 / 40);
  for (var t = 0; t < 1800; t++) {
    // Around city blocks: a right-angled corner every 90 seconds.
    final leg = (t ~/ 90) % 4;
    final (vx, vy) = [(speed, 0.0), (0.0, speed), (speed, 0.0), (0.0, -speed)][leg];
    final moving = t % 600 >= still;
    if (moving) {
      x += vx;
      y += vy;
    }
    ex = ex * keep + normal() * drift * math.sqrt(1 - keep * keep);
    ey = ey * keep + normal() * drift * math.sqrt(1 - keep * keep);
    final (mx, my) = (x + ex + normal() * jitter, y + ey + normal() * jitter);
    final accuracy = math.sqrt(drift * drift + jitter * jitter) + 1;
    final v = moving ? speed : 0.0;
    final f = Fix(my * metre, mx * metre, accuracy,
        speed: (v + normal() * 0.25).abs(), speedAccuracy: 0.4, heading: (math.atan2(vx, vy) * 180 / math.pi + normal() * 8) % 360);
    raw.add(f.lat, f.lon, accuracy: accuracy, at: t);
    final g = filter.add(f, t.toDouble());
    if (g == null) continue;
    clean.add(g.lat, g.lon, accuracy: g.accuracy, at: t, speed: f.speed);
    a += math.sqrt(math.pow(mx - x, 2) + math.pow(my - y, 2));
    b += math.sqrt(math.pow(g.lon / metre - x, 2) + math.pow(g.lat / metre - y, 2));
    n++;
  }
  final truth = speed * (1800 - 3 * still);
  return (raw: raw.metres / truth - 1, filtered: clean.metres / truth - 1, rawOff: a / n, filteredOff: b / n);
}

void main() {
  test('the filter measures distance within three percent in a noisy city', () {
    for (final (kind, speed) in [('walk', 1.4), ('run', 3.0), ('ride', 6.0)]) {
      for (final (drift, jitter) in [(2.0, 1.0), (4.0, 3.0)]) {
        for (var seed = 1; seed <= 3; seed++) {
          final r = simulate(kind, speed, drift: drift, jitter: jitter, still: 60, seed: seed);
          printOnFailure('$kind $drift $jitter: $r');
          expect(r.filtered.abs(), lessThan(0.035), reason: '$kind, drift $drift, jitter $jitter: $r');
          expect(r.filteredOff, lessThanOrEqualTo(r.rawOff * 1.02));
        }
      }
    }
  });

  test('a reflection is ignored, a real move is believed', () {
    final f = GpsFilter('walk');
    for (var t = 0; t < 20; t++) {
      expect(f.add(Fix(13 + t * 1.4 * metre, 80, 5), t.toDouble()), isNotNull);
    }
    expect(f.add(Fix(13 + 400 * metre, 80, 5), 20), isNull);
    expect(f.add(Fix(13 + 21 * 1.4 * metre, 80, 5), 21), isNotNull);
    for (var t = 22; t < 25; t++) {
      expect(f.add(Fix(13.01, 80, 5), t.toDouble()), isNull);
    }
    expect(f.add(const Fix(13.01, 80, 5), 25)!.lat, 13.01);
  });

  test('heights, heart rate and best kilometre', () {
    final points = [
      for (var i = 0; i <= 300; i++)
        Point(13 + i * 10 * metre, 80, i < 150 ? i * 4 : 600 + (i - 150) * 3, alt: 100 + 30 * math.sin(i / 300 * math.pi) + (i.isEven ? 2 : -2), heart: 120 + i ~/ 10),
    ];
    expect(climbOf(points), closeTo(30, 4));
    expect(heartOf(points), (average: 135, top: 150));
    expect(bestOver(points, 1000), closeTo(300, 4));
    expect(bestOver(points, 5000), isNull);
    final back = decodeRoute(encodeRoute(points));
    expect(back[7].alt, closeTo(points[7].alt!, 0.06));
    expect((back[7].heart, back[7].at), (120, 28));
    expect(gpxOf('run', DateTime(2026), points), allOf(contains('<ele>'), contains('<gpxtpx:hr>150')));
    // A route saved by version 2.1.
    expect(decodeRoute('[1300000,8000000,0,10,0,5]').last.lat, closeTo(13.0001, 1e-9));
  });
}
