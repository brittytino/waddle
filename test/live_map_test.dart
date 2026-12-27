import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:waddle/services/map_store.dart';

// Asks the real map server, so it only runs when WADDLE_LIVE names a file to keep the tiles in.
void main() {
  final file = Platform.environment['WADDLE_LIVE'];
  test('a real city, within the limits of the server', () async {
    final store = MapStore(sqlite3.open(file!));
    await HttpOverrides.runWithHttpOverrides(() => store.download(name: 'Coimbatore', lat: 11.0055, lon: 76.9661, km: 12), _Real());
    final a = store.areas.single;
    // ignore: avoid_print
    print('$a, ${a.bytes ~/ a.tiles} bytes a tile, ${store.problem}');
    expect((a.done, store.problem), (a.tiles, null));
    expect(a.bytes, lessThan(50000000));
    store.dispose();
  }, skip: file == null, timeout: const Timeout(Duration(minutes: 2)));
}

class _Real extends HttpOverrides {}
