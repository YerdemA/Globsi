import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/core/data/country_repository.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/core/sound/sound_effects.dart';
import 'package:globsi/core/ui/country_search_delegate.dart';
import 'package:globsi/core/ui/split_layout.dart';
import 'package:globsi/features/globe/country_info_card.dart';
import 'package:globsi/features/globe/globe_controller.dart';
import 'package:globsi/features/globe/globe_labels.dart';
import 'package:globsi/features/globe/globe_painter.dart';
import 'package:globsi/features/globe/globe_providers.dart';
import 'package:globsi/features/globe/globe_view.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Explore: free globe with an info card for the tapped country.
class GlobeScreen extends ConsumerStatefulWidget {
  const new({this.focusId, super.key});

  /// Country to select and turn to when the screen opens.
  final String? focusId;

  @override
  ConsumerState<GlobeScreen> createState() => _GlobeScreenState();
}

class _GlobeScreenState extends ConsumerState<GlobeScreen>
    with SingleTickerProviderStateMixin {
  late final GlobeController _controller = GlobeController(vsync: this);
  String? _selectedId;
  bool _focusedInitially = false;
  GlobeLabels? _labels;
  Object? _labelsKey;

  @override
  void dispose() {
    _controller.dispose();
    _labels?.dispose();
    super.dispose();
  }

  /// Rebuilt only when the language, theme or text size changes.
  GlobeLabels _labelsFor(CountryCatalog catalog, GlobeGeometry geometry) {
    final theme = Theme.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final textScaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.3);
    final key = (language, theme.brightness, textScaler, catalog, geometry);
    if (_labels != null && key == _labelsKey) return _labels!;

    _labels?.dispose();
    _labelsKey = key;
    final colors = GlobeColors.of(theme.brightness);
    return _labels = GlobeLabels(
      targets: [
        for (final c in catalog.countries)
          (
            id: c.id,
            lat: c.centroidLat,
            lon: c.centroidLon,
            radius: geometry.featureById(c.id)?.mainRadius ?? 0,
          ),
      ],
      names: {
        for (final c in catalog.countries) c.id: c.name.resolve(language),
      },
      style: theme.textTheme.labelMedium!.copyWith(
        fontWeight: FontWeight.w600,
        height: 1.1,
      ),
      color: colors.labelText,
      haloColor: colors.labelHalo,
      textScaler: textScaler,
    );
  }

  void _select(String? id, CountryCatalog catalog, GlobeGeometry geometry) {
    setState(() => _selectedId = id);
    final country = id == null ? null : catalog[id];
    if (country == null) return;
    playSfx(context, Sfx.tap);
    unawaited(
      _controller.focusOn(
        geometry,
        country.id,
        lat: country.centroidLat,
        lon: country.centroidLon,
      ),
    );
  }

  Future<void> _search(CountryCatalog catalog, GlobeGeometry geometry) async {
    final id = await showSearch<String?>(
      context: context,
      delegate: CountrySearchDelegate(
        countries: catalog.countries,
        l10n: AppLocalizations.of(context),
      ),
    );
    if (id != null && mounted) _select(id, catalog, geometry);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final catalog = ref.watch(countryCatalogProvider);
    final geometry = ref.watch(globeGeometryProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.menuExplore),
        actions: [
          if ((catalog, geometry) case (
            AsyncData(value: final catalog),
            AsyncData(value: final geometry),
          ))
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: l10n.searchCountries,
              onPressed: () => _search(catalog, geometry),
            ),
        ],
      ),
      body: switch ((catalog, geometry)) {
        (AsyncData(value: final catalog), AsyncData(value: final geometry)) =>
          _buildGlobe(catalog, geometry),
        (AsyncError(), _) || (_, AsyncError()) => _LoadError(
          onRetry: () => ref
            ..invalidate(countryCatalogProvider)
            ..invalidate(geoDatasetProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _buildGlobe(CountryCatalog catalog, GlobeGeometry geometry) {
    final l10n = AppLocalizations.of(context);
    if (!_focusedInitially) {
      _focusedInitially = true;
      final id = widget.focusId;
      if (id != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _select(id, catalog, geometry);
        });
      }
    }
    final selected = _selectedId == null ? null : catalog[_selectedId!];
    final globeLayer = Stack(
      children: [
        Positioned.fill(
          child: GlobeView(
            controller: _controller,
            geometry: geometry,
            labels: _labelsFor(catalog, geometry),
            tinyTargets: [
              for (final c in catalog.countries)
                if (c.isTiny)
                  (id: c.id, lat: c.centroidLat, lon: c.centroidLon),
            ],
            selectedId: _selectedId,
            selectedMarker: selected != null && selected.isTiny
                ? (lat: selected.centroidLat, lon: selected.centroidLon)
                : null,
            onCountryTap: (id) => _select(id, catalog, geometry),
          ),
        ),
        Positioned(
          right: 12,
          top: 12,
          child: Column(
            spacing: 8,
            children: [
              IconButton.filledTonal(
                icon: const Icon(Icons.add),
                tooltip: l10n.zoomIn,
                onPressed: () => _controller.animateTo(
                  _controller.camera.zoomedBy(2),
                  duration: const Duration(milliseconds: 300),
                ),
              ),
              IconButton.filledTonal(
                icon: const Icon(Icons.remove),
                tooltip: l10n.zoomOut,
                onPressed: () => _controller.animateTo(
                  _controller.camera.zoomedBy(0.5),
                  duration: const Duration(milliseconds: 300),
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final card = AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      transitionBuilder: (child, animation) => SlideTransition(
        position: Tween(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
      child: selected == null
          ? const SizedBox.shrink()
          : CountryInfoCard(
              key: ValueKey(selected.id),
              country: selected,
              onClose: () => setState(() => _selectedId = null),
            ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        // Wide screens: the card beside the globe, which stays in view.
        if (SplitLayout.isWide(constraints)) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: globeLayer),
              if (selected != null)
                SizedBox(
                  width: SplitLayout.sideWidth(constraints).clamp(320, 400),
                  child: SafeArea(
                    left: false,
                    child: SingleChildScrollView(child: card),
                  ),
                ),
            ],
          );
        }
        return Stack(
          children: [
            Positioned.fill(child: globeLayer),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(top: false, child: card),
            ),
          ],
        );
      },
    );
  }
}

class _LoadError extends StatelessWidget {
  const new({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Text(l10n.loadError),
          FilledButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      ),
    );
  }
}
