import 'package:flutter/material.dart' show Brightness;
import 'package:vector_tile_renderer/vector_tile_renderer.dart';

/// Waddle's own look for OpenStreetMap: quiet ground, clear paths, readable names,
/// and nothing in the route's red. Layer names follow the OpenMapTiles schema.
final Map<Brightness, Theme> _themes = {};

Theme mapTheme(Brightness brightness) => _themes[brightness] ??= ThemeReader().read(_style(brightness == Brightness.dark));

Map<String, dynamic> _style(bool dark) {
  final (ground, built, green, wood, water, building, small, big, path, rail, casing, ink, halo, waterInk) = dark
      ? ('#1b2130', '#202738', '#1d3a37', '#1b3532', '#173a5e', '#2a3246', '#39435a', '#55627f', '#6fae98', '#47516a', '#151a26', '#e6e9f2', '#151a26', '#8fc0f0')
      : ('#f4f1ea', '#ece8de', '#cdeed9', '#bfe5cd', '#a9d6f7', '#e2dcd0', '#ffffff', '#ffe49a', '#3a9c78', '#b9b3a6', '#d8d1c3', '#28303f', '#ffffff', '#1f6aa8');

  List<Object> widths(List<(int, double)> stops) => ['interpolate', ['linear'], ['zoom'], for (final (z, w) in stops) ...[z, w]];
  Map<String, dynamic> layer(String id, String type, String source, {Object? filter, num? from, Map<String, Object> layout = const {}, required Map<String, Object> paint}) => {
        'id': id, 'type': type, 'source': 'openmaptiles', 'source-layer': source,
        if (filter != null) 'filter': filter, if (from != null) 'minzoom': from, 'layout': layout, 'paint': paint,
      };
  List<Object> kind(List<String> classes) => ['in', 'class', ...classes];
  Map<String, dynamic> line(String id, List<String> classes, String color, List<(int, double)> stops, {num? from, List<num>? dash}) =>
      layer('$id-line', 'line', 'transportation', filter: kind(classes), from: from,
          layout: const {'line-cap': 'round', 'line-join': 'round'}, paint: {'line-color': color, 'line-width': widths(stops), if (dash != null) 'line-dasharray': dash});

  const name = ['coalesce', ['get', 'name:latin'], ['get', 'name_en'], ['get', 'name']];
  Map<String, dynamic> label(String id, String source, List<(int, double)> sizes, {Object? filter, num? from, String? color, bool along = false, num wrap = 8}) =>
      layer(id, 'symbol', source, filter: filter, from: from, layout: {
        'text-field': name, 'text-font': const ['Outfit'], 'text-size': widths(sizes), 'text-max-width': wrap, if (along) 'symbol-placement': 'line',
      }, paint: {'text-color': color ?? ink, 'text-halo-color': halo, 'text-halo-width': 1.4});

  const main = ['motorway', 'trunk', 'primary'];
  const mid = ['secondary', 'tertiary'];
  const minor = ['minor', 'service', 'busway'];
  const feet = ['path', 'track', 'pedestrian'];
  const mainW = [(6, 0.6), (10, 2.0), (13, 4.5), (16, 14.0), (18, 26.0)];
  const midW = [(9, 0.5), (12, 2.0), (14, 4.5), (16, 11.0), (18, 22.0)];
  const minorW = [(12, 0.6), (14, 2.4), (16, 7.5), (18, 17.0)];
  List<(int, double)> wider(List<(int, double)> w) => [for (final (z, v) in w) (z, v + (z < 12 ? 0.6 : 1.8))];

  return {
    'version': 8,
    'id': dark ? 'waddle-dark' : 'waddle-light',
    'metadata': {'version': '1'},
    'layers': [
      {'id': 'ground', 'type': 'background', 'paint': {'background-color': ground}},
      layer('built', 'fill', 'landuse', filter: kind(['residential', 'commercial', 'industrial', 'retail', 'suburb', 'neighbourhood']), paint: {'fill-color': built}),
      layer('grass', 'fill', 'landcover', filter: kind(['grass', 'farmland', 'wetland']), paint: {'fill-color': green}),
      layer('wood', 'fill', 'landcover', filter: kind(['wood', 'forest']), paint: {'fill-color': wood}),
      layer('park', 'fill', 'park', paint: {'fill-color': green}),
      layer('pitch', 'fill', 'landuse', filter: kind(['pitch', 'stadium', 'track', 'playground', 'cemetery']), paint: {'fill-color': wood}),
      layer('water', 'fill', 'water', paint: {'fill-color': water}),
      layer('river', 'line', 'waterway', paint: {'line-color': water, 'line-width': widths([(9, 0.8), (14, 2.5), (18, 9.0)])}),
      layer('building', 'fill', 'building', from: 14, paint: {'fill-color': building}),
      line('feet', feet, path, const [(13, 0.8), (16, 2.0), (18, 3.6)], from: 13, dash: const [2, 1.4]),
      line('minor-edge', minor, casing, wider(minorW), from: 13),
      line('mid-edge', mid, casing, wider(midW), from: 10),
      line('main-edge', main, casing, wider(mainW), from: 7),
      line('minor', minor, small, minorW, from: 12),
      line('mid', mid, small, midW, from: 9),
      line('main', main, big, mainW, from: 5),
      line('rail', ['rail', 'transit'], rail, const [(10, 0.7), (16, 2.2)], from: 11, dash: const [4, 2]),
      layer('border', 'line', 'boundary', filter: ['<=', 'admin_level', 4], paint: {'line-color': rail, 'line-width': 1.0, 'line-dasharray': const [3, 2]}),
      label('street', 'transportation_name', const [(13, 11.0), (16, 13.0), (18, 15.0)], filter: ['!=', 'class', 'ferry'], from: 14, along: true),
      label('lake', 'water_name', const [(9, 11.0), (15, 14.0)], from: 9, color: waterInk),
      label('park-name', 'poi', const [(14, 11.0), (17, 13.0)], filter: kind(['park', 'stadium', 'railway', 'hospital', 'college']), from: 15),
      label('quarter', 'place', const [(11, 11.0), (15, 14.0)], filter: kind(['suburb', 'quarter', 'neighbourhood', 'village']), from: 11),
      label('town', 'place', const [(6, 10.0), (10, 14.0), (14, 18.0)], filter: kind(['town']), from: 7),
      label('city', 'place', const [(3, 10.0), (8, 15.0), (12, 21.0)], filter: kind(['city']), from: 3),
    ],
  };
}
