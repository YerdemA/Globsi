import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/core/data/province.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/core/sound/sound_effects.dart';
import 'package:globsi/features/turkey/region_names.dart';
import 'package:globsi/features/turkey/turkey_map.dart';
import 'package:globsi/features/turkey/turkey_providers.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Turkey's provinces to explore: tap one to see its name, plate number and
/// region; the rest of the region is shaded too.
class TurkeyExploreScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<TurkeyExploreScreen> createState() =>
      _TurkeyExploreScreenState();
}

class _TurkeyExploreScreenState extends ConsumerState<TurkeyExploreScreen> {
  String? _selectedId;

  void _select(String? id) {
    if (id != null) playSfx(context, Sfx.tap);
    setState(() => _selectedId = id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final geometry = ref.watch(turkeyGeometryProvider);
    final provinces = ref.watch(provincesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.menuTurkeyMap)),
      body: switch ((geometry, provinces)) {
        (AsyncData(value: final g), AsyncData(value: final p)) => _body(g, p),
        (AsyncError(), _) ||
        (_, AsyncError()) => Center(child: Text(l10n.loadError)),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _body(GlobeGeometry geometry, List<Province> provinces) {
    final selected = _selectedId == null
        ? null
        : provinces.where((p) => p.id == _selectedId).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: TurkeyMap(
            geometry: geometry,
            provinces: provinces,
            selectedId: selected?.id,
            relatedIds: selected == null
                ? const {}
                : {
                    for (final p in provinces)
                      if (p.region == selected.region && p != selected) p.id,
                  },
            onProvinceTap: _select,
          ),
        ),
        SafeArea(
          top: false,
          child: AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: selected == null
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      AppLocalizations.of(context).turkeyExploreHint,
                      textAlign: TextAlign.center,
                    ),
                  )
                : _ProvinceCard(province: selected),
          ),
        ),
      ],
    );
  }
}

class _ProvinceCard extends StatelessWidget {
  const new({required this.province});

  final Province province;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // Laid out like the plates it is named after: the number first.
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Row(
        spacing: 16,
        children: [
          Text(
            province.id,
            style: theme.textTheme.displayMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(province.name, style: theme.textTheme.headlineSmall),
                Text(
                  l10n.provinceDetails(
                    province.plate,
                    province.region.label(l10n),
                  ),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
