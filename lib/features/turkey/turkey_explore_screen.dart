import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/core/data/province.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/core/sound/sound_effects.dart';
import 'package:globsi/features/globe/globe_controller.dart';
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

class _TurkeyExploreScreenState extends ConsumerState<TurkeyExploreScreen>
    with SingleTickerProviderStateMixin {
  late final GlobeController _controller = GlobeController(
    vsync: this,
    initial: turkeyCamera,
  );
  String? _selectedId;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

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
            controller: _controller,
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
    return Card.filled(
      margin: const EdgeInsets.all(12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          foregroundColor: theme.colorScheme.onPrimaryContainer,
          child: Text(province.id),
        ),
        title: Text(province.name, style: theme.textTheme.titleLarge),
        subtitle: Text(
          l10n.provinceDetails(province.plate, province.region.label(l10n)),
        ),
      ),
    );
  }
}
