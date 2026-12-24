import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/core/data/province.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/features/globe/globe_controller.dart';
import 'package:globsi/features/globe/globe_labels.dart';
import 'package:globsi/features/globe/globe_painter.dart';
import 'package:globsi/features/globe/globe_providers.dart';
import 'package:globsi/features/globe/globe_view.dart';
import 'package:globsi/features/turkey/turkey_providers.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Turkey's provinces on the globe, turned to Turkey and zoomed in so it
/// reads as a flat map, with the world drawn around it. Shared by the
/// Turkey screens; zoom buttons included.
class TurkeyMap extends ConsumerStatefulWidget {
  const new({
    required this.geometry,
    required this.provinces,
    this.view = 0,
    this.selectedId,
    this.relatedIds = const {},
    this.outlineIds = const {},
    this.marker,
    this.showLabels = true,
    this.onProvinceTap,
    super.key,
  });

  final GlobeGeometry geometry;
  final List<Province> provinces;

  /// The map returns to the whole of Turkey when this changes (the next
  /// question).
  final int view;
  final String? selectedId;

  /// Provinces drawn in the second color (e.g. the rest of a region).
  final Set<String> relatedIds;
  final Set<String> outlineIds;

  /// A point circled on the map (a lake, a strait).
  final ({double lat, double lon})? marker;

  /// Province names; off in questions where they give the answer away.
  final bool showLabels;
  final ValueChanged<String?>? onProvinceTap;

  @override
  ConsumerState<TurkeyMap> createState() => _TurkeyMapState();
}

class _TurkeyMapState extends ConsumerState<TurkeyMap>
    with SingleTickerProviderStateMixin {
  late final GlobeController _controller = GlobeController(
    vsync: this,
    initial: turkeyCameraFor(_size),
  );
  Size _size = Size.zero;
  GlobeBackdrop? _backdrop;
  GlobeLabels? _labels;
  Object? _labelsKey;

  @override
  void didUpdateWidget(TurkeyMap old) {
    super.didUpdateWidget(old);
    if (old.view != widget.view) _reset();
  }

  @override
  void dispose() {
    _controller.dispose();
    _labels?.dispose();
    super.dispose();
  }

  GlobeBackdrop? _backdropFor(GlobeGeometry? world) {
    if (world == null) return null;
    if (_backdrop?.geometry != world) {
      // Turkey itself comes from the detailed province data.
      _backdrop = GlobeBackdrop(world, skipIds: const {'TR'});
    }
    return _backdrop;
  }

  GlobeLabels _labelsFor() {
    final theme = Theme.of(context);
    final textScaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.3);
    final key = (theme.brightness, textScaler, widget.provinces);
    if (_labels != null && key == _labelsKey) return _labels!;
    _labels?.dispose();
    _labelsKey = key;
    final colors = GlobeColors.of(theme.brightness);
    return _labels = GlobeLabels(
      targets: [
        for (final p in widget.provinces)
          (
            id: p.id,
            lat: p.centroidLat,
            lon: p.centroidLon,
            radius: widget.geometry.featureById(p.id)?.mainRadius ?? 0,
          ),
      ],
      names: {for (final p in widget.provinces) p.id: p.name},
      style: theme.textTheme.labelSmall!.copyWith(
        fontWeight: FontWeight.w600,
        height: 1.1,
      ),
      color: colors.labelText,
      haloColor: colors.labelHalo,
      textScaler: textScaler,
    );
  }

  void _zoom(double factor) => unawaited(
    _controller.animateTo(
      _controller.camera.zoomedBy(factor),
      duration: const Duration(milliseconds: 300),
    ),
  );

  void _reset() => unawaited(_controller.animateTo(turkeyCameraFor(_size)));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final marker = widget.marker;
    return ClipRect(
      child: Stack(
        children: [
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                _size = constraints.biggest;
                return GlobeView(
                  controller: _controller,
                  geometry: widget.geometry,
                  backdrop: _backdropFor(
                    ref.watch(globeGeometryProvider).value,
                  ),
                  selectedId: widget.selectedId,
                  selectedMarker: marker,
                  relatedIds: widget.relatedIds,
                  outlineIds: widget.outlineIds,
                  labels: widget.showLabels ? _labelsFor() : null,
                  onCountryTap: widget.onProvinceTap,
                );
              },
            ),
          ),
          Positioned(
            // Below Turkey, which leaves room there at any size.
            right: 8,
            bottom: 8,
            child: Row(
              spacing: 4,
              children: [
                IconButton.filledTonal(
                  icon: const Icon(Icons.add),
                  tooltip: l10n.zoomIn,
                  onPressed: () => _zoom(2),
                ),
                IconButton.filledTonal(
                  icon: const Icon(Icons.remove),
                  tooltip: l10n.zoomOut,
                  onPressed: () => _zoom(0.5),
                ),
                IconButton.filledTonal(
                  icon: const Icon(Icons.center_focus_strong_outlined),
                  tooltip: l10n.turkeyRecenter,
                  onPressed: _reset,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
