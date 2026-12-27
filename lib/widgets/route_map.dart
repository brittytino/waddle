import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/movement.dart';
import '../core/theme.dart';
import 'street_layer.dart';

/// Draws a route on the streets.
class RouteMap extends ConsumerStatefulWidget {
  final List<Point> points;

  /// Keeps the newest place in the middle until the user moves the map.
  final bool follow;

  /// Where the phone is now.
  final Fix? here;

  /// Shown until there is a first position.
  final String waiting;

  const RouteMap(this.points, {super.key, this.follow = false, this.here, this.waiting = 'Looking for GPS. It is quickest outdoors.'});

  @override
  ConsumerState<RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends ConsumerState<RouteMap> {
  final _controller = MapController();
  bool _ready = false;
  bool _away = false;

  LatLng? get _here {
    if (widget.here case final h?) return LatLng(h.lat, h.lon);
    return widget.points.isEmpty ? null : LatLng(widget.points.last.lat, widget.points.last.lon);
  }

  @override
  void didUpdateWidget(RouteMap old) {
    super.didUpdateWidget(old);
    final here = _here;
    if (!widget.follow || _away || !_ready || here == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_away) _controller.move(here, _controller.camera.zoom);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final line = [for (final p in widget.points) LatLng(p.lat, p.lon)];
    final ground = dark ? const Color(0xFF1B2130) : const Color(0xFFF4F1EA);
    final scheme = Theme.of(context).colorScheme;
    final here = _here;

    if (here == null) {
      return ColoredBox(
        color: ground,
        child: Center(
          child: Padding(padding: const EdgeInsets.all(28), child: Text(widget.waiting, textAlign: TextAlign.center, style: body(17, color: scheme.onSurfaceVariant))),
        ),
      );
    }
    Marker dot(LatLng at, Color color, [double size = 20]) => Marker(
          point: at,
          width: size,
          height: size,
          child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: size / 7))),
        );
    return Semantics(
      label: 'Map of your route',
      child: FlutterMap(
        mapController: _controller,
        options: MapOptions(
          backgroundColor: ground,
          initialCenter: here,
          initialZoom: 16.5,
          initialCameraFit: widget.follow || line.length < 2 ? null : CameraFit.coordinates(coordinates: line, padding: const EdgeInsets.all(36), maxZoom: 17),
          minZoom: 3,
          maxZoom: 19,
          onMapReady: () => _ready = true,
          onPositionChanged: (_, byHand) {
            if (byHand && widget.follow && !_away) setState(() => _away = true);
          },
          interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
        ),
        children: [
          const StreetLayer(),
          if (widget.here case final h? when h.accuracy > 8)
            CircleLayer(circles: [
              CircleMarker(point: here, radius: h.accuracy, useRadiusInMeter: true, color: AppColors.blue.withValues(alpha: 0.15), borderColor: AppColors.blue.withValues(alpha: 0.4), borderStrokeWidth: 1),
            ]),
          if (line.length > 1)
            PolylineLayer(polylines: [
              Polyline(points: line, strokeWidth: 6, color: AppColors.red, borderStrokeWidth: 2.5, borderColor: AppColors.ink, strokeJoin: StrokeJoin.round),
            ]),
          MarkerLayer(markers: [
            if (line.isNotEmpty) dot(line.first, AppColors.green),
            if (widget.follow) dot(here, AppColors.blue, 26) else if (line.length > 1) dot(line.last, AppColors.violet),
          ]),
          const MapCredit(),
          if (_away)
            Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: FloatingActionButton.small(
                  heroTag: null,
                  tooltip: 'Back to where I am',
                  backgroundColor: AppColors.cream,
                  foregroundColor: AppColors.ink,
                  onPressed: () {
                    setState(() => _away = false);
                    _controller.move(here, 16.5);
                  },
                  child: const Icon(LucideIcons.locateFixed),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
