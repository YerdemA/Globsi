import 'package:globsi/app/localized_names.dart';
import 'package:globsi/features/flags_learn/flashcard_deck.dart';
import 'package:globsi/features/practice/engine/practice_filter.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

extension DifficultyFilterName on DifficultyFilter {
  String label(AppLocalizations l10n) => switch (this) {
    DifficultyFilter.easy => l10n.difficultyEasy,
    DifficultyFilter.medium => l10n.difficultyMedium,
    DifficultyFilter.hard => l10n.difficultyHard,
    DifficultyFilter.mixed => l10n.difficultyMixed,
  };
}

extension PracticeModeName on PracticeMode {
  String label(AppLocalizations l10n) => switch (this) {
    PracticeMode.map => l10n.menuMapPractice,
    PracticeMode.flag => l10n.menuFlagPractice,
    PracticeMode.capital => l10n.menuCapitalPractice,
    PracticeMode.find => l10n.menuFindPractice,
    PracticeMode.neighbors => l10n.menuNeighborPractice,
    PracticeMode.flagPick => l10n.modeFlagPick,
    PracticeMode.oddNeighbor => l10n.modeOddNeighbor,
    PracticeMode.football => l10n.menuFootball,
  };

  /// The question it asks, for the setup page.
  String question(AppLocalizations l10n) => switch (this) {
    PracticeMode.map => l10n.menuMapPracticeSubtitle,
    PracticeMode.flag => l10n.menuFlagPracticeSubtitle,
    PracticeMode.capital => l10n.menuCapitalPracticeSubtitle,
    PracticeMode.find => l10n.menuFindPracticeSubtitle,
    PracticeMode.neighbors => l10n.menuNeighborPracticeSubtitle,
    PracticeMode.flagPick => l10n.flagPickQuestion,
    PracticeMode.oddNeighbor => l10n.oddNeighborQuestion,
    PracticeMode.football => l10n.menuFootballSubtitle,
  };

  /// Short name among the question types of one screen ([variants]).
  String variantLabel(AppLocalizations l10n) => switch (this) {
    PracticeMode.flag => l10n.variantFlag,
    PracticeMode.flagPick => l10n.variantFlagPick,
    PracticeMode.neighbors => l10n.variantNeighbors,
    PracticeMode.oddNeighbor => l10n.variantOddNeighbor,
    _ => label(l10n),
  };

  /// Question types offered together on one practice screen; empty when
  /// the mode stands alone.
  List<PracticeMode> get variants => switch (this) {
    PracticeMode.flag ||
    PracticeMode.flagPick => const [PracticeMode.flag, PracticeMode.flagPick],
    PracticeMode.neighbors || PracticeMode.oddNeighbor => const [
      PracticeMode.neighbors,
      PracticeMode.oddNeighbor,
    ],
    _ => const [],
  };

  IconData get icon => switch (this) {
    PracticeMode.map => Icons.travel_explore,
    PracticeMode.flag => Icons.flag,
    PracticeMode.capital => Icons.location_city,
    PracticeMode.find => Icons.touch_app_outlined,
    PracticeMode.neighbors => Icons.hub_outlined,
    PracticeMode.flagPick => Icons.grid_view,
    PracticeMode.oddNeighbor => Icons.block,
    PracticeMode.football => Icons.sports_soccer,
  };

  /// Whether the "similar options" switch applies.
  bool get hasSimilarChoices =>
      this != PracticeMode.neighbors && this != PracticeMode.find;

  /// Whether questions are asked on the globe (geometry must be loaded).
  bool get usesGlobe => this == PracticeMode.map || this == PracticeMode.find;
}

/// One-line description, e.g. "Avrupa, Asya · Kolay · benzer şıklar".
/// Without [withChoices], the options setting is left out.
String describeFilter(
  PracticeFilter filter,
  AppLocalizations l10n, {
  bool withChoices = true,
}) {
  final continents = filter.continents.isEmpty
      ? l10n.filterAll
      : [
          for (final c in continentOrder)
            if (filter.continents.contains(c)) c.label(l10n),
        ].join(', ');
  return [
    continents,
    filter.difficulty.label(l10n),
    if (withChoices && filter.similarChoices) l10n.filterSimilarShort,
    if (withChoices && !filter.similarChoices) l10n.filterRandomShort,
  ].join(' · ');
}
