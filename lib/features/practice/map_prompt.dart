import 'dart:async';
import 'dart:math';

import 'package:globsi/core/data/country.dart';
import 'package:globsi/core/geo/globe_camera.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/features/globe/globe_controller.dart';
import 'package:globsi/features/globe/globe_view.dart';
import 'package:material_ui/material_ui.dart';

/// The globe turned to the asked country, which is highlighted (and circled
/// when tiny). Users can still drag and zoom to look around, but tapping
/// does not select anything.
class MapPrompt extends StatefulWidget {
  const new({
    required this.geometry,
    required this.country,
    this.related = const [],
    super.key,
  });

  final GlobeGeometry geometry;
  final Country country;

  /// Shown in a second color; the camera frames them too (e.g. neighbours).
  final List<Country> related;

  @override
  State<MapPrompt> createState() => _MapPromptState();
}

class _MapPromptState extends State<MapPrompt>
    with SingleTickerProviderStateMixin {
  late final GlobeController _controller = GlobeController(
    vsync: this,
    initial: _cameraFor(widget.country),
  );

  /// Leaves the surroundings in view: they are what the answer is read from.
  static const double _fraction = 0.24;

  GlobeCamera _cameraFor(Country c) {
    final feature = widget.geometry.featureById(c.id);
    var radius = feature?.mainRadius ?? pi / 2;
    for (final r in widget.related) {
      final extent = widget.geometry.featureById(r.id)?.mainRadius ?? 0;
      radius = max(radius, _angle(c, r) + extent * 0.6);
    }
    return GlobeCamera(
      centerLat: c.centroidLat,
      centerLon: c.centroidLon,
      // Neighbours sit around the edge; leave them a little more room.
      zoom: widget.related.isEmpty
          ? min(
              GlobeCamera.zoomToFit(radius, screenFraction: _fraction),
              // Tiny ones are circled, so a wider view still shows where.
              c.isTiny ? 6 : 16,
            )
          : GlobeCamera.zoomToFit(radius, screenFraction: 0.42),
    );
  }

  /// Angle between two centroids, in radians.
  static double _angle(Country a, Country b) {
    const rad = pi / 180;
    final lat1 = a.centroidLat * rad;
    final lat2 = b.centroidLat * rad;
    final cosine =
        sin(lat1) * sin(lat2) +
        cos(lat1) * cos(lat2) * cos((b.centroidLon - a.centroidLon) * rad);
    return acos(cosine.clamp(-1.0, 1.0));
  }

  @override
  void didUpdateWidget(MapPrompt old) {
    super.didUpdateWidget(old);
    if (old.country.id != widget.country.id) {
      unawaited(_controller.animateTo(_cameraFor(widget.country)));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.country;
    return GlobeView(
      controller: _controller,
      geometry: widget.geometry,
      selectedId: c.id,
      relatedIds: {for (final r in widget.related) r.id},
      selectedMarker: c.isTiny
          ? (lat: c.centroidLat, lon: c.centroidLon)
          : null,
    );
  }
}
