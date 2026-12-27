import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide Theme;
import 'package:flutter/material.dart' as m show Theme;
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vector_tile_renderer/vector_tile_renderer.dart' as v;

import '../core/theme.dart';
import '../data/providers.dart';
import '../services/map_store.dart';
import 'map_style.dart';

/// The streets under a route, drawn on the phone from its own copy of the map.
/// Pictures are 512 points wide, so that few names are cut at an edge.
class StreetLayer extends ConsumerStatefulWidget {
  const StreetLayer({super.key});

  @override
  ConsumerState<StreetLayer> createState() => _StreetLayerState();
}

class _StreetLayerState extends ConsumerState<StreetLayer> {
  _Tiles? _tiles;

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(mapStoreProvider).value;
    if (store == null) return const SizedBox();
    final online = ref.watch(profileProvider).value?.streets ?? true;
    final brightness = m.Theme.of(context).brightness;
    final scale = MediaQuery.devicePixelRatioOf(context).clamp(1.0, 2.0);
    if (_tiles case final t when t == null || t.store != store || t.online != online || t.brightness != brightness || t.scale != scale) {
      _tiles = _Tiles(store, online, brightness, scale);
    }
    return TileLayer(
      key: ValueKey((brightness, online)),
      tileDimension: 512,
      zoomOffset: -1,
      maxNativeZoom: 18,
      panBuffer: 0,
      tileProvider: _tiles!,
      // Tried again when it comes back into view, in case the connection has returned.
      evictErrorTileStrategy: EvictErrorTileStrategy.notVisible,
      errorTileCallback: (tile, error, stack) {},
    );
  }
}

class _Tiles extends TileProvider {
  final MapStore store;
  final bool online;
  final Brightness brightness;
  final double scale;

  _Tiles(this.store, this.online, this.brightness, this.scale);

  @override
  ImageProvider getImage(TileCoordinates c, TileLayer options) => _TileImage(this, (z: c.z + options.zoomOffset.toInt(), x: c.x, y: c.y));
}

/// Finished pictures are kept by Flutter's image cache under this key.
@immutable
class _TileImage extends ImageProvider<_TileImage> {
  final _Tiles from;
  final TileId tile;

  const _TileImage(this.from, this.tile);

  @override
  Future<_TileImage> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_TileImage key, ImageDecoderCallback decode) => _Picture(_load());

  Future<ImageInfo> _load() async {
    try {
      return ImageInfo(image: await drawTile(from.store, tile, online: from.online, brightness: from.brightness, scale: from.scale), scale: from.scale);
    } catch (_) {
      // Forgotten, so that it is tried again later.
      scheduleMicrotask(() => PaintingBinding.instance.imageCache.evict(this));
      rethrow;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is _TileImage && other.tile == tile && other.from.store == from.store && other.from.brightness == from.brightness && other.from.scale == from.scale;

  @override
  int get hashCode => Object.hash(tile, from.brightness, from.scale);
}

/// One picture. Being offline is normal, so there is always someone here who takes
/// the bad news, and it is not logged as a fault of the app.
class _Picture extends ImageStreamCompleter {
  _Picture(Future<ImageInfo> image) {
    final calm = ImageStreamListener((info, _) => info.dispose(), onError: (_, __) {});
    addListener(calm);
    image.then(setImage, onError: (Object e, StackTrace s) => reportError(exception: e, stack: s, silent: true)).whenComplete(() => removeListener(calm));
  }
}

/// Only a few at a time, so that the map stays smooth under the finger.
int _busy = 0;
final _queue = <Completer<void>>[];

Future<ui.Image> drawTile(MapStore store, TileId tile, {required bool online, required Brightness brightness, required double scale}) async {
  if (_busy >= 3) {
    final turn = Completer<void>();
    _queue.add(turn);
    await turn.future;
  }
  _busy++;
  try {
    // Beyond the most detailed tile, a part of it is drawn larger.
    final up = math.max(0, tile.z - MapStore.maxZoom);
    final source = (z: tile.z - up, x: tile.x >> up, y: tile.y >> up);
    final data = await store.tile(source, online: online);
    if (data == null) throw StateError('This part of the map is not on the phone');
    final theme = mapTheme(brightness);
    final tileset = data.isEmpty ? v.Tileset(const {}) : await _read(data, brightness);
    final factor = 2.0 * (1 << up);
    final part = 256.0 / (1 << up);
    final clip = Rect.fromLTWH((tile.x & ((1 << up) - 1)) * part, (tile.y & ((1 << up) - 1)) * part, part, part);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..scale(scale * factor)
      ..translate(-clip.left, -clip.top)
      ..clipRect(clip);
    v.Renderer(theme: theme).render(canvas, v.TileSource(tileset: tileset), clip: clip, zoomScaleFactor: factor, zoom: tile.z + 1, rotation: 0);
    final picture = recorder.endRecording();
    try {
      return await picture.toImage((512 * scale).round(), (512 * scale).round());
    } finally {
      picture.dispose();
    }
  } finally {
    _busy--;
    if (_queue.isNotEmpty) _queue.removeLast().complete(); // the newest is most likely still on screen
  }
}

/// Unpacking is the slow part, so it happens away from the screen's own thread.
Future<v.Tileset> _read(Uint8List data, Brightness brightness) => Isolate.run(() {
      final tile = v.TileFactory(mapTheme(brightness), const v.Logger.noop()).create(v.VectorTileReader().read(data));
      return v.Tileset({'openmaptiles': tile});
    });

/// Required by the licence of the map data.
class MapCredit extends StatelessWidget {
  const MapCredit({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = m.Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.bottomRight,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 5),
        decoration: BoxDecoration(color: scheme.surface.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(6)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Text('© OpenStreetMap, OpenMapTiles, OpenFreeMap', style: body(11, color: scheme.onSurface)),
        ),
      ),
    );
  }
}
