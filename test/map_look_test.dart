// A look at the map with real tiles. Point WADDLE_MBTILES at any OpenMapTiles
// ignore_for_file: avoid_print
// file and WADDLE_SHOTS at a folder; skipped otherwise.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:waddle/services/map_store.dart';
import 'package:waddle/widgets/street_layer.dart';

void main() {
  final tiles = Platform.environment['WADDLE_MBTILES'];
  final shots = Platform.environment['WADDLE_SHOTS'];
  testWidgets('map look', skip: tiles == null || shots == null, (t) async {
    await t.runAsync(() async {
      await (FontLoader('Outfit')..addFont(rootBundle.load('assets/fonts/Outfit.ttf'))).load();
      final source = sqlite3.open(tiles!, mode: OpenMode.readOnly);
      final store = MapStore(sqlite3.openInMemory(), (id) async {
        final r = source.select('SELECT tile_data FROM tiles WHERE zoom_level = ? AND tile_column = ? AND tile_row = ?', [id.z, id.x, (1 << id.z) - 1 - id.y]);
        return r.isEmpty ? Uint8List(0) : r.first['tile_data'] as Uint8List;
      });
      for (final z in [10, 12, 14, 15, 16]) {
        for (final b in ui.Brightness.values) {
          final n = 1 << z;
          final tile = (z: z, x: (n * (8.541 + 180) / 360).floor(), y: (n * 0.350235).floor());
          final time = Stopwatch()..start();
          final image = await drawTile(store, tile, online: true, brightness: b, scale: 2);
          print('$tile ${b.name} ${time.elapsedMilliseconds} ms');
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$shots/tile-$z-${b.name}.png').writeAsBytesSync(png!.buffer.asUint8List());
        }
      }
    });
  });
}
