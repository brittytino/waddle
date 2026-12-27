import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/dates.dart';
import '../core/theme.dart';
import '../data/providers.dart';
import '../services/map_store.dart';
import '../services/tracker.dart';
import '../widgets/common.dart';

String sizeText(num bytes) => bytes < 950000 ? '${(bytes / 1000).round()} KB' : bytes < 95000000 ? '${(bytes / 1000000).toStringAsFixed(1)} MB' : '${(bytes / 1000000).round()} MB';

/// Choosing cities to keep on the phone.
class MapsScreen extends ConsumerStatefulWidget {
  const MapsScreen({super.key});

  @override
  ConsumerState<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends ConsumerState<MapsScreen> {
  final _text = TextEditingController();
  bool _locating = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _around() async {
    setState(() => _locating = true);
    final gps = ref.read(gpsProvider);
    try {
      final problem = await gps.prepare();
      if (problem != null) {
        if (mounted) showNote(context, problem);
        return;
      }
      final f = ref.read(liveTrackProvider).here ?? await gps.positions(null).first.timeout(const Duration(seconds: 40));
      final cities = await ref.read(citiesProvider.future);
      double off(City c) => (c.lat - f.lat) * (c.lat - f.lat) + (c.lon - f.lon) * (c.lon - f.lon);
      final near = cities.reduce((a, b) => off(a) <= off(b) ? a : b);
      if (mounted) _choose('Around ${near.name}', f.lat, f.lon, 12);
    } catch (_) {
      if (mounted) showNote(context, 'No position yet. Try again outdoors, or search for your city.');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _choose(String name, double lat, double lon, double km) {
    var reach = km;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (c) => StatefulBuilder(
        builder: (c, set) {
          final tiles = MapStore.tilesFor(lat, lon, reach).length;
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, style: display(26)),
                const SizedBox(height: 6),
                Text('How far around the centre?', style: body(16)),
                const SizedBox(height: 10),
                Wrap(spacing: 8, children: [
                  for (final r in {8.0, 12.0, 18.0, 25.0, 40.0})
                    ChoiceChip(label: Text('${r.round()} km'), selected: reach == r, onSelected: (_) => set(() => reach = r)),
                ]),
                const SizedBox(height: 14),
                Text('Roughly ${sizeText(MapStore.estimate(tiles))}. Streets, paths, parks and names. Wi-Fi is the better choice for the larger ones.${MapStore.estimate(tiles) > 45000000 ? ' It comes in parts, the centre first, because the free map server limits each download.' : ''}', style: body(15)),
                const SizedBox(height: 16),
                SolidButton('Download', icon: LucideIcons.download, color: AppColors.green, onTap: () {
                  Navigator.pop(c);
                  FocusManager.instance.primaryFocus?.unfocus();
                  _text.clear();
                  setState(() {});
                  _get(name, lat, lon, reach);
                }),
              ]),
            ),
          );
        },
      ),
    );
  }

  Future<void> _get(String name, double lat, double lon, double km) async {
    final store = await ref.read(mapStoreProvider.future);
    await store.download(name: name, lat: lat, lon: lon, km: km);
    final a = store.areas.where((a) => a.name == name && a.km == km).firstOrNull;
    if (!mounted || a == null) return;
    showNote(context, store.problem ?? (a.done < a.tiles ? 'The centre of $name is on this phone. Tap it for the next part.' : '$name is on this phone.'));
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(mapStoreProvider).value;
    final cities = ref.watch(citiesProvider).value ?? const <City>[];
    final online = ref.watch(profileProvider).value?.streets ?? true;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    if (store == null) return const Loading();
    final results = findCities(cities, _text.text);
    return Scaffold(
      appBar: AppBar(title: const Text('Maps')),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final active = store.active;
          final areas = store.areas;
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
            children: [
              Text('Download your city once and the streets are there without a connection.', style: body(16, color: muted)),
              const SizedBox(height: 14),
              TextField(
                controller: _text,
                textInputAction: TextInputAction.search,
                autocorrect: false,
                decoration: InputDecoration(
                  hintText: 'Search for a city or town',
                  prefixIcon: const Icon(LucideIcons.search, size: 20),
                  suffixIcon: _text.text.isEmpty ? null : IconButton(tooltip: 'Clear', icon: const Icon(LucideIcons.x, size: 18), onPressed: () => setState(_text.clear)),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 10),
              if (_text.text.trim().length > 1) ...[
                for (final c in results)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                    title: Text(c.name, style: body(17, weight: FontWeight.w600)),
                    subtitle: Text(c.country, style: body(14, color: muted)),
                    trailing: const Icon(LucideIcons.download, size: 19),
                    onTap: active != null ? () => showNote(context, 'One at a time. ${active.name} is still downloading.') : () => _choose(c.name, c.lat, c.lon, c.km),
                  ),
                if (results.isEmpty) Padding(padding: const EdgeInsets.all(6), child: Text('Not in the list. It has places with 15,000 people or more. Pick the nearest one, or use the area around you.', style: body(16, color: muted))),
              ] else ...[
                SolidButton(_locating ? 'Finding you' : 'The area around me', icon: LucideIcons.locateFixed, color: AppColors.blue, onTap: _locating || active != null ? null : _around),
                const SizedBox(height: 20),
                if (active != null)
                  Tile(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Downloading ${active.name}', style: display(20)),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(value: active.done / active.tiles, minHeight: 14, color: AppColors.green, backgroundColor: Theme.of(context).colorScheme.outlineVariant, semanticsLabel: 'Download'),
                      ),
                      const SizedBox(height: 8),
                      Row(children: [
                        Expanded(child: Text('${active.done} of ${active.tiles} pieces', style: body(15, color: muted))),
                        TextButton(onPressed: store.stop, child: const Text('Stop')),
                      ]),
                    ]),
                  ),
                for (final a in areas)
                  if (a.id != active?.id)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Tile(
                        padding: EdgeInsets.zero,
                        child: ListTile(
                          title: Text(a.name, style: display(18)),
                          subtitle: Text(
                            a.done < a.tiles
                                ? '${(100 * a.done / a.tiles).floor()} percent done, from the centre out. Tap for more.'
                                : '${a.km.round()} km around the centre, ${sizeText(a.bytes)}, from ${friendlyDate(isoOf(DateTime.fromMillisecondsSinceEpoch(a.at))).toLowerCase()}',
                            style: body(14, color: muted),
                          ),
                          onTap: a.done < a.tiles && active == null ? () => _get(a.name, a.lat, a.lon, a.km) : null,
                          trailing: PopupMenuButton<String>(
                            tooltip: 'More',
                            enabled: active == null,
                            onSelected: (v) => v == 'delete' ? store.remove(a) : _get(a.name, a.lat, a.lon, a.km),
                            itemBuilder: (_) => [
                              PopupMenuItem(value: 'update', child: Text(a.done < a.tiles ? 'Carry on' : 'Update')),
                              const PopupMenuItem(value: 'delete', child: Text('Delete')),
                            ],
                          ),
                        ),
                      ),
                    ),
                const SizedBox(height: 16),
                Tile(
                  padding: EdgeInsets.zero,
                  child: SwitchListTile(
                    title: Text('Load streets online', style: body(17, weight: FontWeight.w600)),
                    subtitle: Text('For places you have not downloaded. The map server, OpenFreeMap, then sees which area is asked for. Off: only what is on this phone.', style: body(14, color: muted)),
                    value: online,
                    onChanged: (v) => ref.read(journalProvider).set({'map_online': '$v'}),
                  ),
                ),
                const SizedBox(height: 14),
                Text('Map data from OpenStreetMap, prepared by OpenMapTiles and served by OpenFreeMap. City names from GeoNames.', style: body(14, color: muted)),
              ],
            ],
          );
        },
      ),
    );
  }
}
