import '../data/database.dart';
import 'dates.dart';

/// What the listening history says, worked out on the phone.
class Listening {
  final int hours;
  final int songs;
  final List<({String title, String artist, int times})> top;
  final List<({String artist, int minutes})> artists;

  /// Songs heard most during walks, runs, rides and gym sessions.
  final List<({String title, String artist, int times})> moving;

  /// Minutes on days with and without a session, or null without enough of both.
  final ({int active, int rest})? minutes;

  const Listening(this.hours, this.songs, this.top, this.artists, this.moving, this.minutes);

  factory Listening.of(List<Play> plays, List<Session> sessions) {
    final count = <(String, String), int>{};
    final during = <(String, String), int>{};
    final artists = <String, int>{};
    final perDay = <String, int>{};
    final active = [for (final s in sessions) if (s.isMoving) s];
    var i = 0;
    for (final p in plays) {
      final key = (p.title, p.artist);
      count[key] = (count[key] ?? 0) + 1;
      if (p.artist.isNotEmpty) artists[p.artist] = (artists[p.artist] ?? 0) + p.seconds;
      final day = isoOf(DateTime.fromMillisecondsSinceEpoch(p.at));
      perDay[day] = (perDay[day] ?? 0) + p.seconds;
      while (i < active.length && active[i].startedAt + active[i].seconds * 1000 < p.at) {
        i++;
      }
      if (i < active.length && active[i].startedAt <= p.at) during[key] = (during[key] ?? 0) + 1;
    }
    List<({String title, String artist, int times})> best(Map<(String, String), int> m) => [
          for (final e in (m.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).take(10)) (title: e.key.$1, artist: e.key.$2, times: e.value),
        ];
    final moved = {for (final s in active) s.date};
    // Only days since tracking began can be compared.
    final from = active.isEmpty ? '' : active.first.date;
    final on = [for (final e in perDay.entries) if (e.key.compareTo(from) >= 0 && moved.contains(e.key)) e.value];
    final off = [for (final e in perDay.entries) if (e.key.compareTo(from) >= 0 && !moved.contains(e.key)) e.value];
    int average(List<int> x) => x.fold(0, (a, b) => a + b) ~/ x.length ~/ 60;
    return Listening(
      plays.fold(0, (a, p) => a + p.seconds) ~/ 3600,
      count.length,
      best(count),
      [for (final e in (artists.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).take(5)) (artist: e.key, minutes: e.value ~/ 60)],
      best(during),
      on.length < 5 || off.length < 5 ? null : (active: average(on), rest: average(off)),
    );
  }
}
