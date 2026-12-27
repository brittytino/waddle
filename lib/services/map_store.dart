import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../core/dates.dart';

typedef TileId = ({int z, int x, int y});
typedef MapArea = ({int id, String name, double lat, double lon, double km, int tiles, int done, int bytes, int at});

/// Gets one tile from the internet. An empty list means there is nothing there.
typedef Fetch = Future<Uint8List> Function(TileId tile);

/// OpenStreetMap streets kept on the phone. Every tile that was ever seen stays
/// here, and whole cities can be downloaded for use without a connection.
///
/// The tiles come from OpenFreeMap. Its terms allow apps to offer offline areas when
/// each download is started by the user, has at most 3,000 tiles and 50 MB, uses at most
/// four requests at a time and names the app. Larger areas therefore come in parts.
/// https://openfreemap.org/tos (tile.openstreetmap.org does not allow this at all.)
class MapStore extends ChangeNotifier {
  final Database _db;
  final Fetch _fetch;

  MapStore(this._db, [Fetch? fetch]) : _fetch = fetch ?? _openFreeMap {
    _db.execute('''
      PRAGMA journal_mode = WAL;
      CREATE TABLE IF NOT EXISTS tiles (z INTEGER, x INTEGER, y INTEGER, data BLOB NOT NULL, at INTEGER NOT NULL, PRIMARY KEY (z, x, y)) WITHOUT ROWID;
      CREATE TABLE IF NOT EXISTS areas (id INTEGER PRIMARY KEY, name TEXT, lat REAL, lon REAL, km REAL, tiles INTEGER, done INTEGER, bytes INTEGER, at INTEGER);
    ''');
  }

  static Future<MapStore> open() async => MapStore(sqlite3.open(p.join((await getApplicationSupportDirectory()).path, 'maps.sqlite')));

  /// The most detail there is. Closer in, the same tile is drawn larger and stays sharp.
  static const maxZoom = 14;

  static const _atOnce = 4, _maxTiles = 3000, _maxBytes = 48000000;
  static const _host = 'https://tiles.openfreemap.org/planet/latest';
  static final _client = HttpClient()
    ..userAgent = 'Waddle (open source fitness app)'
    ..autoUncompress = false
    ..connectionTimeout = const Duration(seconds: 12)
    ..maxConnectionsPerHost = _atOnce;

  static Future<Uint8List> _openFreeMap(TileId t) async {
    final request = await _client.getUrl(Uri.parse('$_host/${t.z}/${t.x}/${t.y}.pbf'));
    request.headers.set(HttpHeaders.acceptEncodingHeader, 'gzip');
    final response = await request.close().timeout(const Duration(seconds: 20));
    final bytes = await consolidateHttpClientResponseBytes(response).timeout(const Duration(seconds: 30));
    // The sea and other empty places have no tile.
    if (response.statusCode == 204 || response.statusCode == 404) return Uint8List(0);
    if (response.statusCode != 200) throw HttpException('Map server answered ${response.statusCode}');
    return bytes;
  }

  Uint8List? _stored(TileId t) {
    final rows = _db.select('SELECT data FROM tiles WHERE z = ? AND x = ? AND y = ?', [t.z, t.x, t.y]);
    return rows.isEmpty ? null : rows.first['data'] as Uint8List;
  }

  bool has(TileId t) => _db.select('SELECT 1 FROM tiles WHERE z = ? AND x = ? AND y = ?', [t.z, t.x, t.y]).isNotEmpty;

  int _age(TileId t) => _db.select('SELECT at FROM tiles WHERE z = ? AND x = ? AND y = ?', [t.z, t.x, t.y]).firstOrNull?['at'] as int? ?? 0;

  void _keep(TileId t, Uint8List data) => _db.execute('INSERT OR REPLACE INTO tiles VALUES (?, ?, ?, ?, ?)', [t.z, t.x, t.y, data, clock().millisecondsSinceEpoch]);

  /// The tile from the phone, else from the internet when [online]. Null when it cannot be had.
  Future<Uint8List?> tile(TileId t, {required bool online}) async {
    var data = _stored(t);
    if (data == null && online) {
      try {
        data = await _fetch(t);
      } catch (_) {
        return null; // no connection
      }
      _keep(t, data);
    }
    if (data == null) return null;
    return data.length > 1 && data[0] == 0x1f && data[1] == 0x8b ? Uint8List.fromList(gzip.decode(data)) : data;
  }

  // Areas

  List<MapArea> get areas => [
        for (final r in _db.select('SELECT * FROM areas ORDER BY at DESC'))
          (id: r['id'], name: r['name'], lat: r['lat'], lon: r['lon'], km: r['km'], tiles: r['tiles'], done: r['done'], bytes: r['bytes'], at: r['at']),
      ];

  /// Whether a finished area includes this place.
  bool covers(double lat, double lon) => areas.any((a) => a.done >= a.tiles && _km(a.lat, a.lon, lat, lon) < a.km);

  static double _km(double lat1, double lon1, double lat2, double lon2) =>
      math.sqrt(math.pow((lat2 - lat1) * 111.2, 2) + math.pow((lon2 - lon1) * 111.2 * math.cos(lat1 * math.pi / 180), 2));

  static ({double x, double y}) _at(double lat, double lon, int z) {
    final r = lat.clamp(-85.0, 85.0) * math.pi / 180;
    final n = (1 << z).toDouble();
    return (x: (lon + 180) / 360 * n, y: (1 - math.log(math.tan(r) + 1 / math.cos(r)) / math.pi) / 2 * n);
  }

  /// Every tile that touches a circle: whole world first, then closer in, and from the
  /// centre outwards, so that a part of a download is already useful.
  static List<TileId> tilesFor(double lat, double lon, double km) => [
        for (var z = 0; z <= maxZoom; z++) ..._ring(lat, lon, km, z),
      ];

  static List<TileId> _ring(double lat, double lon, double km, int z) {
    final found = <(double, TileId)>[];
    final c = _at(lat, lon, z);
    final n = 1 << z;
    final r = km / (40075 * math.cos(lat.clamp(-85.0, 85.0) * math.pi / 180) / n);
    for (var y = (c.y - r).floor(); y <= (c.y + r).floor(); y++) {
      if (y < 0 || y >= n) continue;
      for (var x = (c.x - r).floor(); x <= (c.x + r).floor(); x++) {
        final dx = c.x - c.x.clamp(x.toDouble(), x + 1.0);
        final dy = c.y - c.y.clamp(y.toDouble(), y + 1.0);
        final off = dx * dx + dy * dy;
        if (off <= r * r) found.add((off, (z: z, x: x % n, y: y)));
      }
    }
    found.sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final (_, t) in found) t];
  }

  /// A rough size before downloading, from measured cities at 30 to 66 kB a tile.
  static int estimate(int tiles) => tiles * 60000;

  MapArea? _active;
  bool _stop = false;
  String? problem;

  /// The area being downloaded now.
  MapArea? get active => _active;

  /// Downloads an area, or the next part of one that is not complete. One at a time.
  Future<void> download({required String name, required double lat, required double lon, required double km}) async {
    if (_active != null) return;
    final old = areas.where((a) => a.name == name && a.km == km).firstOrNull;
    final id = old?.id ?? clock().millisecondsSinceEpoch;
    final wanted = tilesFor(lat, lon, km);
    // Finished before: fetch it all again, for new streets.
    final refresh = old != null && old.done >= old.tiles;
    final missing = [for (final t in wanted) if (refresh ? _age(t) <= old.at : !has(t)) t];
    var done = wanted.length - missing.length;
    var (count, bytes) = (0, 0);
    _stop = false;
    problem = null;
    void save() {
      final range = _bytes(wanted);
      final a = (id: id, name: name, lat: lat, lon: lon, km: km, tiles: wanted.length, done: refresh ? wanted.length : done, bytes: range,
        // An update that is not complete goes on from here next time.
        at: refresh && done < wanted.length ? old.at : clock().millisecondsSinceEpoch);
      _db.execute('INSERT OR REPLACE INTO areas VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)', [a.id, a.name, a.lat, a.lon, a.km, a.tiles, a.done, a.bytes, a.at]);
    }

    void progress() {
      _active = (id: id, name: name, lat: lat, lon: lon, km: km, tiles: wanted.length, done: done, bytes: 0, at: 0);
      notifyListeners();
    }

    save();
    progress();
    var next = 0;
    Future<void> worker() async {
      while (!_stop && problem == null && next < missing.length && count < _maxTiles && bytes < _maxBytes) {
        final t = missing[next++];
        count++;
        for (var attempt = 0; ; attempt++) {
          try {
            final data = await _fetch(t);
            bytes += data.length;
            _keep(t, data);
            done++;
            if (done % 8 == 0) progress();
            break;
          } catch (_) {
            if (_stop) return;
            if (attempt == 2) {
              problem = 'The connection stopped. What you have is kept; tap to carry on.';
              return;
            }
            await Future<void>.delayed(Duration(seconds: 1 + attempt * 2));
          }
        }
      }
    }

    await Future.wait([for (var i = 0; i < _atOnce; i++) worker()]);
    save();
    _active = null;
    notifyListeners();
  }

  void stop() => _stop = true;

  int _bytes(List<TileId> tiles) {
    final size = _db.prepare('SELECT length(data) n FROM tiles WHERE z = ? AND x = ? AND y = ?');
    var sum = 0;
    for (final t in tiles) {
      final r = size.select([t.z, t.x, t.y]);
      if (r.isNotEmpty) sum += r.first['n'] as int;
    }
    size.close();
    return sum;
  }

  /// Removes an area and its tiles, except those another area needs.
  void remove(MapArea area) {
    _db.execute('DELETE FROM areas WHERE id = ?', [area.id]);
    final others = {for (final a in areas) ...tilesFor(a.lat, a.lon, a.km)};
    _db.execute('BEGIN');
    for (final t in tilesFor(area.lat, area.lon, area.km)) {
      if (t.z > 5 && !others.contains(t)) _db.execute('DELETE FROM tiles WHERE z = ? AND x = ? AND y = ?', [t.z, t.x, t.y]);
    }
    _db.execute('COMMIT');
    _db.execute('VACUUM');
    notifyListeners();
  }

  /// Keeps places that were only looked at below [limit] bytes, oldest out first.
  void trim({int limit = 150000000}) {
    final total = _db.select('SELECT coalesce(sum(length(data)), 0) n FROM tiles').first['n'] as int;
    final own = areas.fold(0, (a, b) => a + b.bytes);
    var over = total - own - limit;
    if (over <= 0) return;
    final needed = {for (final a in areas) ...tilesFor(a.lat, a.lon, a.km)};
    for (final r in _db.select('SELECT z, x, y, length(data) n FROM tiles ORDER BY at')) {
      if (over <= 0) break;
      final t = (z: r['z'] as int, x: r['x'] as int, y: r['y'] as int);
      if (needed.contains(t)) continue;
      _db.execute('DELETE FROM tiles WHERE z = ? AND x = ? AND y = ?', [t.z, t.x, t.y]);
      over -= r['n'] as int;
    }
  }

  @override
  void dispose() {
    _stop = true;
    _db.close();
    super.dispose();
  }
}

final mapStoreProvider = FutureProvider<MapStore>((ref) async {
  final store = await MapStore.open();
  store.trim();
  ref.onDispose(store.dispose);
  return store;
});

typedef City = ({String name, String country, double lat, double lon, int thousands});

extension CityX on City {
  /// How far a download reaches by default. Larger cities spread further.
  double get km => thousands >= 5000 ? 25 : thousands >= 1000 ? 18 : thousands >= 200 ? 12 : 8;
}

/// 24,000 places with 15,000 people or more, from GeoNames (CC BY 4.0). Works offline.
final citiesProvider = FutureProvider<List<City>>((_) async {
  final data = await rootBundle.load('assets/data/cities.gz');
  return compute(parseCities, data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
});

List<City> parseCities(Uint8List data) {
  final lines = utf8.decode(gzip.decode(data)).split('\n');
  final countries = {for (final c in lines.first.split('|')) c.substring(0, 2): c.substring(3)};
  return [
    for (final line in lines.skip(1))
      if (line.split('\t') case [final name, final cc, final lat, final lon, final n])
        (name: name, country: countries[cc]!, lat: double.parse(lat), lon: double.parse(lon), thousands: int.parse(n)),
  ];
}

/// Largest first. Names that begin with what was typed come before the rest.
List<City> findCities(List<City> all, String typed) {
  final q = plain(typed.trim());
  if (q.length < 2) return const [];
  final starts = <City>[], has = <City>[];
  for (final c in all) {
    final n = plain(c.name);
    if (n.startsWith(q)) {
      starts.add(c);
      if (starts.length == 40) break;
    } else if (has.length < 20 && (n.contains(q) || plain('${c.name} ${c.country}').contains(q))) {
      has.add(c);
    }
  }
  return [...starts, ...has];
}

/// Lower case without the common accents, so "zurich" finds Zürich.
String plain(String s) {
  const from = 'àáâãäåāăąçćčďđèéêëēėęěğìíîïīįıķĺľłļñńňņòóôõöøōőŕřśşšșţťțùúûüūůűųýÿźżž';
  const to = 'aaaaaaaaacccddeeeeeeeegiiiiiiikllllnnnnoooooooorrsssstttuuuuuuuuyyzzz';
  final b = StringBuffer();
  for (final ch in s.toLowerCase().split('')) {
    final i = from.indexOf(ch);
    b.write(i < 0 ? ch : to[i]);
  }
  return b.toString();
}
