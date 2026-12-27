import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../core/dates.dart';
import '../core/movement.dart';
import '../data/database.dart';
import '../data/providers.dart';
import 'heart.dart';
import 'native.dart';

/// Where positions come from. Tests replace it.
class Gps {
  /// Null when ready, otherwise what the user has to do.
  Future<String?> prepare() async {
    if (!await Geolocator.isLocationServiceEnabled()) return 'Location is off. Switch it on in the quick settings and try again.';
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    if (p == LocationPermission.deniedForever) return 'Location is blocked for Waddle. Allow it in Android settings, Apps, Waddle, Permissions.';
    if (p == LocationPermission.denied) return 'Waddle needs your location to measure the distance. It stays on this phone.';
    return null;
  }

  /// With a [title] it keeps running while the screen is off, and shows a notification.
  Stream<Fix> positions(String? title) => Geolocator.getPositionStream(
        locationSettings: defaultTargetPlatform == TargetPlatform.android
            ? AndroidSettings(
                accuracy: LocationAccuracy.best,
                intervalDuration: const Duration(seconds: 1),
                foregroundNotificationConfig: title == null ? null : ForegroundNotificationConfig(
                  notificationTitle: title,
                  notificationText: 'Measuring your route. Open Waddle to stop.',
                  notificationChannelName: 'Route tracking',
                  notificationIcon: const AndroidResource(name: 'ic_notification', defType: 'drawable'),
                  enableWakeLock: true,
                  setOngoing: true,
                ),
              )
            : AppleSettings(accuracy: LocationAccuracy.best, activityType: ActivityType.fitness, allowBackgroundLocationUpdates: title != null, showBackgroundLocationIndicator: title != null),
      ).map((p) => Fix(
            p.latitude, p.longitude, p.accuracy,
            // Android sends 0 for what the phone does not know.
            altitude: p.altitude == 0 ? null : p.altitude,
            speed: p.speedAccuracy > 0 ? p.speed : null,
            speedAccuracy: p.speedAccuracy > 0 ? p.speedAccuracy : null,
            heading: p.speedAccuracy > 0 && p.speed > 0.5 ? p.heading : null,
          ));
}

final gpsProvider = Provider((_) => Gps());

/// A route being recorded. Survives leaving the screen, and is saved every
/// few points so that a crash or an empty battery loses almost nothing.
class LiveTrack extends ChangeNotifier {
  final Ref _ref;
  StreamSubscription<Fix>? _sub;
  RouteBuilder? _route;
  late DateTime _start;
  int _paused = 0;
  DateTime? _pausedAt;
  int _saved = 0;
  GpsFilter _filter = GpsFilter('walk');
  StreamSubscription<Fix>? _warm;
  Timer? _listening;
  int _spoken = 0;

  /// The first point since the start or the last break.
  int _from = 0;
  String? problem;

  /// The newest reading, also before the start.
  Fix? here;
  DateTime _hereAt = DateTime(0);

  /// What played along the way: seconds since the start, title, artist.
  final List<List<Object>> songs = [];

  LiveTrack(this._ref);

  static const _key = 'live_route';

  bool get running => _route != null;
  bool get paused => _pausedAt != null;
  String get kind => _route?.kind ?? 'walk';
  double get metres => _route?.metres ?? 0;
  List<Point> get points => _route?.points ?? const [];
  int get movingSeconds => _route?.movingSeconds ?? 0;

  /// 0 for no signal, up to 4 for the best.
  int get signal {
    final h = here;
    if (h == null || clock().difference(_hereAt).inSeconds > 12) return 0;
    return h.accuracy <= 6 ? 4 : h.accuracy <= 12 ? 3 : h.accuracy <= 25 ? 2 : 1;
  }

  /// Not paused, but not going anywhere either.
  bool get still => running && !paused && points.isNotEmpty && seconds - points.last.at > 12;

  /// Speed over about the last half minute, in metres per second, or null.
  double? get speedNow {
    if (still || points.length < _from + 2) return null;
    final to = points.last;
    var from = points.length - 1;
    var metres = 0.0;
    while (from > _from && to.at - points[from].at < 30) {
      metres += metresBetween(points[from - 1].lat, points[from - 1].lon, points[from].lat, points[from].lon);
      from--;
    }
    final t = to.at - points[from].at;
    return t < 8 ? null : metres / t;
  }

  /// Finds the position before the start, so that the first metres are right.
  Future<void> warmUp() async {
    if (running || _warm != null) return;
    problem = await _ref.read(gpsProvider).prepare();
    if (problem == null && !running) {
      _warm = _ref.read(gpsProvider).positions(null).listen((f) {
        here = f;
        _hereAt = clock();
        notifyListeners();
      }, onError: (Object _) {});
    }
    unawaited(_ref.read(heartProvider).connect());
    notifyListeners();
  }

  /// Left without starting.
  void coolDown() {
    unawaited(_warm?.cancel());
    _warm = null;
    if (!running) unawaited(_ref.read(heartProvider).disconnect());
  }

  /// Seconds since the start without the pauses.
  int get seconds => running ? (_pausedAt ?? clock()).difference(_start).inSeconds - _paused : 0;

  Future<void> begin(String kind) async {
    if (running) return;
    problem = await _ref.read(gpsProvider).prepare();
    if (problem == null) {
      _route = RouteBuilder(kind);
      _start = clock();
      _paused = 0;
      _pausedAt = null;
      _saved = 0;
      _spoken = 0;
      songs.clear();
      _filter = GpsFilter(kind);
      unawaited(_warm?.cancel());
      _warm = null;
      _listen();
    }
    notifyListeners();
  }

  void _listen() {
    _filter.reset();
    _from = points.length;
    _sub = _ref.read(gpsProvider).positions(_titles[kind]!).listen((f) {
      if (paused || !running) return;
      here = f;
      _hereAt = clock();
      problem = null;
      final place = _filter.add(f, clock().difference(_start).inMilliseconds / 1000 - _paused);
      if (place != null && _route!.add(place.lat, place.lon, accuracy: place.accuracy, at: seconds, alt: f.altitude, heart: _ref.read(heartProvider).bpm, speed: f.speed)) {
        if (points.length - _saved >= 15) _store();
        _speak();
      }
      notifyListeners();
    }, onError: (Object e) {
      problem = 'The GPS signal stopped. Check that location is on.';
      notifyListeners();
    });
    _listening?.cancel();
    _listening = Timer.periodic(const Duration(seconds: 15), (_) => _hear());
  }

  /// Notes the song that is playing, when the user allowed it.
  Future<void> _hear() async {
    if (_ref.read(profileProvider).value?.musicNotes != true) return;
    final song = await _ref.read(nativeProvider).playing;
    if (song == null || !song.on || !running) return;
    if (songs.isEmpty || songs.last[1] != song.title) songs.add([seconds, song.title, song.artist]);
  }

  /// Reads out each kilometre, for a phone in the pocket.
  void _speak() {
    final km = metres ~/ 1000;
    if (km <= _spoken) return;
    _spoken = km;
    if (_ref.read(profileProvider).value?.voice != true) return;
    final split = splitsOf(points).lastOrNull;
    final last = split == null ? '' : kind == 'ride' ? ' Last one at ${(3600 / split).round()} kilometres per hour.' : ' Last one in ${_words(split)}.';
    unawaited(_ref.read(nativeProvider).speak('$km ${km == 1 ? 'kilometre' : 'kilometres'} in ${_words(seconds)}.$last'));
  }

  static String _words(int s) => [
        if (s >= 3600) '${s ~/ 3600} ${s ~/ 3600 == 1 ? 'hour' : 'hours'}',
        if (s % 3600 >= 60) '${s % 3600 ~/ 60} ${s % 3600 ~/ 60 == 1 ? 'minute' : 'minutes'}',
        if (s < 3600 && s % 60 > 0) '${s % 60} seconds',
      ].join(' ');

  static const _titles = {'walk': 'Walking', 'run': 'Running', 'ride': 'Cycling'};

  void togglePause() {
    if (paused) {
      _paused += clock().difference(_pausedAt!).inSeconds;
      _pausedAt = null;
      _listen();
    } else {
      _pausedAt = clock();
      _route!.pause();
      // No need to keep the GPS awake during a break.
      unawaited(_sub?.cancel());
      _sub = null;
      _listening?.cancel();
    }
    _store();
    notifyListeners();
  }

  Future<void> _store() async {
    _saved = points.length;
    await _ref.read(databaseProvider).setSettings({
      _key: jsonEncode({'kind': kind, 'start': _start.millisecondsSinceEpoch, 'seconds': seconds, 'points': encodeRoute(points), 'moving': movingSeconds, 'songs': songs}),
    });
  }

  /// Picks up a route that was being recorded when the app was closed. It comes back paused.
  Future<void> recover() async {
    if (running) return;
    final raw = (await _ref.read(databaseProvider).allSettings())[_key] ?? '';
    if (raw.isEmpty) return;
    final j = jsonDecode(raw) as Map<String, dynamic>;
    final route = RouteBuilder(j['kind'] as String);
    final points = decodeRoute(j['points'] as String);
    route.points.addAll(points);
    for (var i = 1; i < points.length; i++) {
      route.metres += metresBetween(points[i - 1].lat, points[i - 1].lon, points[i].lat, points[i].lon);
    }
    route.pause();
    route.movingSeconds = j['moving'] as int? ?? j['seconds'] as int;
    songs
      ..clear()
      ..addAll([for (final x in j['songs'] as List? ?? const []) (x as List).cast<Object>()]);
    _spoken = route.metres ~/ 1000;
    _filter = GpsFilter(route.kind);
    _route = route;
    _start = DateTime.fromMillisecondsSinceEpoch(j['start'] as int);
    _pausedAt = clock();
    _paused = _pausedAt!.difference(_start).inSeconds - (j['seconds'] as int);
    _saved = points.length;
    notifyListeners();
  }

  /// Ends the recording. Returns the saved session, or null if it was thrown away.
  Future<Session?> finish({required bool save}) async {
    if (!running) return null;
    final seconds = this.seconds;
    final route = _route!;
    unawaited(_sub?.cancel()); // nothing depends on the GPS having stopped
    _sub = null;
    _listening?.cancel();
    unawaited(_ref.read(heartProvider).disconnect());
    _route = null;
    _pausedAt = null;
    await _ref.read(databaseProvider).setSettings({_key: ''});
    Session? session;
    if (save) {
      final days = await _ref.read(databaseProvider).allDays();
      final profile = _ref.read(profileProvider).value;
      var kg = profile?.startKg ?? 70;
      for (final d in days) {
        kg = d.weightKg ?? kg;
      }
      session = Session(
        startedAt: _start.millisecondsSinceEpoch, kind: route.kind, date: isoOf(_start), seconds: seconds, metres: route.metres,
        kcal: kcalFor(route.kind, kg: kg, seconds: seconds, metres: route.metres),
        data: jsonEncode(routeInfo(route.points, moving: route.movingSeconds, songs: songs)),
      );
      await _ref.read(journalProvider).addSession(session, route: encodeRoute(route.points));
    }
    notifyListeners();
    return session;
  }

  @override
  void dispose() {
    _sub?.cancel();
    _warm?.cancel();
    _listening?.cancel();
    super.dispose();
  }
}

/// What is kept with a session, so that lists and records need not open the route.
Map<String, Object?> routeInfo(List<Point> points, {required int moving, List<List<Object>> songs = const []}) {
  final heart = heartOf(points);
  final climb = climbOf(points).round();
  return {
    'moving': moving,
    if (climb > 0) 'climb': climb,
    if (heart != null) ...{'heart': heart.average, 'top': heart.top},
    'best': {for (final m in recordDistances) if (bestOver(points, m) case final t?) '${m.round()}': t},
    if (songs.isNotEmpty) 'songs': songs,
  };
}

/// The recording lives as long as the app does.
final liveTrackProvider = Provider<LiveTrack>((ref) {
  final live = LiveTrack(ref);
  ref.onDispose(live.dispose);
  return live;
});
