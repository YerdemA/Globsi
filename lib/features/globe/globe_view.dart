import 'dart:math' as math;

import 'package:flutter/gestures.dart';

import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/core/geo/globe_hit_test.dart';
import 'package:globsi/features/globe/globe_controller.dart';
import 'package:globsi/features/globe/globe_labels.dart';
import 'package:globsi/features/globe/globe_painter.dart';
import 'package:globsi/features/globe/globe_paths.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Interactive globe: drag to rotate (with inertia), pinch to zoom (around
/// the fingers), tap to
/// pick a country.
class GlobeView extends StatefulWidget {
  const new({
    required this.controller,
    required this.geometry,
    this.tinyTargets = const [],
    this.selectedId,
    this.selectedMarker,
    this.relatedIds = const {},
    this.outlineIds = const {},
    this.backdrop,
    this.labels,
    this.onCountryTap,
    this.interactive = true,
    super.key,
  });

  final GlobeController controller;
  final GlobeGeometry geometry;

  /// Small countries that stay selectable near their marker point.
  final List<TinyTarget> tinyTargets;
  final String? selectedId;
  final ({double lat, double lon})? selectedMarker;

  /// Countries shown with the selected one in a second color.
  final Set<String> relatedIds;

  /// Countries outlined together as one group (e.g. a continent hint).
  final Set<String> outlineIds;

  /// Map drawn under [geometry], not tappable (e.g. the world around
  /// Turkey). Keep one instance per screen: it holds a path cache.
  final GlobeBackdrop? backdrop;

  /// Country names; left out in map practice, where they would give away the
  /// answer.
  final GlobeLabels? labels;

  /// Called with the tapped country id, or `null` for sea and other land.
  final ValueChanged<String?>? onCountryTap;

  /// When false, gestures are ignored (e.g. map practice).
  final bool interactive;

  @override
  State<GlobeView> createState() => _GlobeViewState();
}

class _GlobeViewState extends State<GlobeView> {
  /// Tap tolerance around tiny countries, in logical pixels.
  static const double _tinyTolerance = 24;

  final _cache = GlobePathCache();
  double _lastScale = 1;
  int _pointers = 0;
  Size _size = Size.zero;

  GlobeLayout get _layout => GlobeLayout(_size, widget.controller.camera.zoom);

  void _onScaleStart(ScaleStartDetails details) {
    widget.controller.stop();
    _lastScale = 1;
    _pointers = details.pointerCount;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    _pointers = details.pointerCount;
    final controller = widget.controller;
    if (details.scale != _lastScale) {
      final (x, y) = _layout.toDisk(details.localFocalPoint);
      controller.zoomAbout(details.scale / _lastScale, x, y);
      _lastScale = details.scale;
    }
    final delta = details.focalPointDelta;
    if (delta != Offset.zero) {
      controller.dragBy(delta.dx, delta.dy, _layout.radius);
    }
  }

  /// Mouse wheel (web and desktop): zoom about the pointer.
  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || event.scrollDelta.dy == 0) return;
    final (x, y) = _layout.toDisk(event.localPosition);
    widget.controller.zoomAbout(
      math.pow(2, -event.scrollDelta.dy / 300).toDouble(),
      x,
      y,
    );
  }

  void _onScaleEnd(ScaleEndDetails details) {
    if (_pointers > 1) return;
    final v = details.velocity.pixelsPerSecond;
    widget.controller.fling(v.dx, v.dy, _layout.radius);
  }

  void _onTapUp(TapUpDetails details) {
    final layout = _layout;
    final (x, y) = layout.toDisk(details.localPosition);
    widget.onCountryTap?.call(
      countryAt(
        data: widget.geometry.data,
        projection: widget.controller.camera.projection,
        x: x,
        y: y,
        tinyTargets: widget.tinyTargets,
        tolerance: _tinyTolerance / layout.radius,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final painter = CustomPaint(
      size: Size.infinite,
      painter: GlobePainter(
        controller: widget.controller,
        geometry: widget.geometry,
        colors: GlobeColors.of(Theme.of(context).brightness),
        cache: _cache,
        selectedId: widget.selectedId,
        selectedMarker: widget.selectedMarker,
        relatedIds: widget.relatedIds,
        outlineIds: widget.outlineIds,
        backdrop: widget.backdrop,
        labels: widget.labels,
      ),
    );
    final l10n = AppLocalizations.of(context);
    return Semantics(
      // Countries cannot be picked by touch exploration; screens offer a
      // search or options instead (ROADMAP stage 13).
      label: l10n.globeSemantics,
      hint: widget.onCountryTap == null ? null : l10n.globeSemanticsHint,
      image: true,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          _size = constraints.biggest;
          return RepaintBoundary(
            child: widget.interactive
                ? Listener(
                    onPointerSignal: _onPointerSignal,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onScaleStart: _onScaleStart,
                      onScaleUpdate: _onScaleUpdate,
                      onScaleEnd: _onScaleEnd,
                      onTapUp: widget.onCountryTap == null ? null : _onTapUp,
                      child: painter,
                    ),
                  )
                : painter,
          );
        },
      ),
    );
  }
}
