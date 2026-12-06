import 'package:flutter/material.dart';
import 'package:globsi/app/localized_names.dart';
import 'package:globsi/features/flags_learn/flashcard_deck.dart';
import 'package:globsi/features/practice/engine/practice_filter.dart';
import 'package:globsi/l10n/app_localizations.dart';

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
  };

  IconData get icon => switch (this) {
    PracticeMode.map => Icons.travel_explore,
    PracticeMode.flag => Icons.flag,
    PracticeMode.capital => Icons.location_city,
    PracticeMode.find => Icons.touch_app_outlined,
    PracticeMode.neighbors => Icons.hub_outlined,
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
