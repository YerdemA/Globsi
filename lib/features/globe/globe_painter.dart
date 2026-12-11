import 'package:flutter/foundation.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/features/globe/globe_controller.dart';
import 'package:globsi/features/globe/globe_labels.dart';
import 'package:globsi/features/globe/globe_paths.dart';
import 'package:material_ui/material_ui.dart';

/// Map colors for light and dark themes.
class GlobeColors {
  const new({
    required this.ocean,
    required this.oceanShade,
    required this.land,
    required this.otherLand,
    required this.landBorder,
    required this.coast,
    required this.highlight,
    required this.highlightBorder,
    required this.related,
    required this.relatedBorder,
    required this.hintOutline,
    required this.labelText,
    required this.labelHalo,
  });

  factory of(Brightness brightness) =>
      brightness == Brightness.dark ? _dark : _light;

  static const _light = GlobeColors(
    ocean: Color(0xFF9FD0F0),
    oceanShade: Color(0xFF4F93C7),
    land: [
      Color(0xFFE9DCA9),
      Color(0xFFC6DFA3),
      Color(0xFFF2C9A2),
      Color(0xFFD9C6E4),
      Color(0xFFB4D9C9),
    ],
    otherLand: Color(0xFFDCDCD6),
    landBorder: Color(0x8C3D3D3D),
    coast: Color(0xFF3F7DAE),
    highlight: Color(0xFFFFA726),
    highlightBorder: Color(0xFFB45309),
    related: Color(0xFF4DB6AC),
    relatedBorder: Color(0xFF00695C),
    hintOutline: Color(0xFFB45309),
    labelText: Color(0xFF141B33),
    labelHalo: Color(0xD9FFFFFF),
  );

  static const _dark = GlobeColors(
    ocean: Color(0xFF16466B),
    oceanShade: Color(0xFF0A2440),
    land: [
      Color(0xFF8C8461),
      Color(0xFF6F8460),
      Color(0xFF907261),
      Color(0xFF7D6F88),
      Color(0xFF5F8173),
    ],
    otherLand: Color(0xFF6B6B68),
    landBorder: Color(0x99101010),
    coast: Color(0xFF7FB3DA),
    highlight: Color(0xFFFFB74D),
    highlightBorder: Color(0xFFFFE0B2),
    related: Color(0xFF26A69A),
    relatedBorder: Color(0xFFB2DFDB),
    hintOutline: Color(0xFFFFC857),
    labelText: Color(0xFFFFFFFF),
    labelHalo: Color(0xB3000000),
  );

  final Color ocean;
  final Color oceanShade;

  /// One color per [GlobeGeometry.colorCount] slot.
  final List<Color> land;
  final Color otherLand;
  final Color landBorder;
  final Color coast;
  final Color highlight;
  final Color highlightBorder;

  /// Countries shown together with the highlighted one (e.g. neighbours).
  final Color related;
  final Color relatedBorder;

  /// Outline of a group of countries (e.g. the continent hint).
  final Color hintOutline;
  final Color labelText;
  final Color labelHalo;
}

/// A second map drawn under the main one (see [GlobePainter.backdrop]).
class GlobeBackdrop {
  new(this.geometry, {this.skipIds = const {}});

  final GlobeGeometry geometry;
  final Set<String> skipIds;

  /// Paths of the last frame, reused while the camera is still.
  final cache = GlobePathCache();
}

/// Draws the globe for [controller]'s camera. Repaints whenever the camera
/// moves; paths are reused from [cache] when nothing changed.
class GlobePainter extends CustomPainter {
  new({
    required this.controller,
    required this.geometry,
    required this.colors,
    required this.cache,
    this.selectedId,
    this.selectedMarker,
    this.relatedIds = const {},
    this.outlineIds = const {},
    this.backdrop,
    this.labels,
  }) : super(repaint: controller);

  final GlobeController controller;
  final GlobeGeometry geometry;
  final GlobeColors colors;
  final GlobePathCache cache;
  final String? selectedId;

  /// Lat/lon of the selected tiny country, circled so it can be found.
  final ({double lat, double lon})? selectedMarker;

  /// Countries drawn in the [GlobeColors.related] color.
  final Set<String> relatedIds;

  /// Countries whose shared outer edge is drawn as one outline.
  final Set<String> outlineIds;

  /// Map drawn under [geometry] in a single land color, e.g. the world
  /// around Turkey's provinces; its [GlobeBackdrop.skipIds] are left out.
  final GlobeBackdrop? backdrop;
  final GlobeLabels? labels;

  static const double _markerRadius = 16;

  @override
  void paint(Canvas canvas, Size size) {
    final camera = controller.camera;
    final frame = cache.frameFor(
      geometry,
      camera,
      size,
      selectedId,
      relatedIds: relatedIds,
      outlineIds: outlineIds,
    );
    final layout = frame.layout;
    final rim = Rect.fromCircle(center: layout.center, radius: layout.radius);

    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawOval(
        rim,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(-0.35, -0.4),
            radius: 1.1,
            colors: [colors.ocean, colors.oceanShade],
          ).createShader(rim),
      );

    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    if (backdrop case final backdrop?) {
      final under = backdrop.cache.frameFor(
        backdrop.geometry,
        camera,
        size,
        null,
        skipIds: backdrop.skipIds,
      );
      fill.color = colors.otherLand;
      for (final path in under.fills) {
        canvas.drawPath(path, fill);
      }
      canvas
        ..drawPath(under.otherLand, fill)
        ..drawPath(
          under.coasts,
          stroke
            ..color = colors.coast
            ..strokeWidth = 0.7,
        )
        ..drawPath(
          under.landBorders,
          stroke
            ..color = colors.landBorder
            ..strokeWidth = 0.8,
        );
    }
    for (final (i, path) in frame.fills.indexed) {
      canvas.drawPath(path, fill..color = colors.land[i % colors.land.length]);
    }
    canvas
      ..drawPath(frame.otherLand, fill..color = colors.otherLand)
      ..drawPath(
        frame.coasts,
        stroke
          ..color = colors.coast
          ..strokeWidth = 0.7,
      )
      ..drawPath(
        frame.landBorders,
        stroke
          ..color = colors.landBorder
          ..strokeWidth = 0.8,
      );

    if (frame.related case final related?) {
      canvas
        ..drawPath(related, fill..color = colors.related)
        ..drawPath(
          related,
          stroke
            ..color = colors.relatedBorder
            ..strokeWidth = 1.2,
        );
    }

    if (frame.outline case final outline?) {
      canvas.drawPath(
        outline,
        stroke
          ..color = colors.hintOutline
          ..strokeWidth = 2.5,
      );
    }

    if (frame.selected case final selected?) {
      canvas
        ..drawPath(selected, fill..color = colors.highlight)
        ..drawPath(
          selected,
          stroke
            ..color = colors.highlightBorder
            ..strokeWidth = 1.5,
        );
    }

    // Lakes over everything filled, so a highlighted province keeps its
    // lake.
    if (frame.water case final water?) {
      canvas
        ..drawPath(water, fill..color = colors.ocean)
        ..drawPath(
          water,
          stroke
            ..color = colors.coast
            ..strokeWidth = 0.7,
        );
    }

    if (selectedMarker case final m?) {
      final (x, y, z) = camera.projection.project(m.lat, m.lon);
      if (z >= 0) {
        canvas.drawCircle(
          layout.toScreen(x, y),
          _markerRadius,
          stroke
            ..color = colors.highlightBorder
            ..strokeWidth = 2.5,
        );
      }
    }

    // Soft limb darkening for a 3D look.
    canvas.drawOval(
      rim,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.transparent,
            Colors.transparent,
            Colors.black.withValues(alpha: 0.18),
          ],
          stops: const [0, 0.82, 1],
        ).createShader(rim),
    );
    labels?.paint(canvas, geometry.data, camera, layout, size);
    canvas.restore();
  }

  @override
  bool shouldRepaint(GlobePainter old) =>
      old.geometry != geometry ||
      old.colors != colors ||
      old.selectedId != selectedId ||
      old.selectedMarker != selectedMarker ||
      !setEquals(old.relatedIds, relatedIds) ||
      !setEquals(old.outlineIds, outlineIds) ||
      old.backdrop != backdrop ||
      old.labels != labels ||
      old.controller != controller;
}
