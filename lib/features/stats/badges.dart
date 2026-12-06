import 'package:globsi/core/data/country.dart';
import 'package:globsi/core/stats/practice_stats.dart';
import 'package:globsi/features/practice/engine/daily_challenge.dart';

/// What a badge rewards; labels and icons live in the UI.
enum BadgeKind {
  firstRound,
  rounds,
  correctAnswers,
  perfectRound,
  continentFlags,
  worldFlags,
  mapCountries,
  capitals,
  neighbors,
  dailyStreak,
}

/// One badge with the user's progress towards it.
class BadgeProgress {
  const new({
    required this.id,
    required this.kind,
    required this.current,
    required this.target,
    this.continent,
  });

  final String id;
  final BadgeKind kind;

  /// Progress, capped at [target].
  final int current;
  final int target;

  /// For [BadgeKind.continentFlags].
  final Continent? continent;

  bool get earned => current >= target;
}

/// Badges, derived from the practice statistics and the daily history
/// (ROADMAP stage 11). Nothing extra is stored: resetting the statistics
/// resets the badges too. Pure Dart.
List<BadgeProgress> computeBadges({
  required PracticeStats stats,
  required DailyHistory daily,
  required List<Country> countries,
}) {
  Set<String> rightIn(Iterable<String> modes) => {
    for (final mode in modes)
      for (final MapEntry(:key, :value) in (stats.answers[mode] ?? {}).entries)
        if (value.correct > 0) key,
  };

  final flags = rightIn(['flag']);
  final perfect =
      stats.bestScores.values.any((b) => b.total >= 10 && b.score == b.total) ||
      daily.scores.values.any((s) => s >= DailyChallenge.modeMix.length);

  BadgeProgress badge(
    String id,
    BadgeKind kind,
    int current,
    int target, {
    Continent? continent,
  }) => BadgeProgress(
    id: id,
    kind: kind,
    current: current > target ? target : current,
    target: target,
    continent: continent,
  );

  return [
    badge('first_round', BadgeKind.firstRound, stats.roundsCompleted, 1),
    badge('rounds_25', BadgeKind.rounds, stats.roundsCompleted, 25),
    badge('rounds_100', BadgeKind.rounds, stats.roundsCompleted, 100),
    badge('correct_100', BadgeKind.correctAnswers, stats.totals().correct, 100),
    badge(
      'correct_1000',
      BadgeKind.correctAnswers,
      stats.totals().correct,
      1000,
    ),
    badge('perfect_round', BadgeKind.perfectRound, perfect ? 1 : 0, 1),
    for (final continent in Continent.values)
      if (countries.where((c) => c.continent == continent).toList()
          case final members when members.isNotEmpty)
        badge(
          'flags_${continent.json}',
          BadgeKind.continentFlags,
          members.where((c) => flags.contains(c.id)).length,
          members.length,
          continent: continent,
        ),
    badge(
      'flags_world',
      BadgeKind.worldFlags,
      countries.where((c) => flags.contains(c.id)).length,
      countries.length,
    ),
    badge(
      'map_50',
      BadgeKind.mapCountries,
      rightIn(['map', 'find']).length,
      50,
    ),
    badge('capitals_50', BadgeKind.capitals, rightIn(['capital']).length, 50),
    badge(
      'neighbors_10',
      BadgeKind.neighbors,
      rightIn(['neighbors']).length,
      10,
    ),
    for (final days in [3, 7, 30])
      badge('streak_$days', BadgeKind.dailyStreak, daily.longestStreak, days),
  ];
}

/// Badges earned in [after] but not in [before].
List<BadgeProgress> newlyEarned(
  List<BadgeProgress> before,
  List<BadgeProgress> after,
) {
  final had = {
    for (final b in before)
      if (b.earned) b.id,
  };
  return [
    for (final b in after)
      if (b.earned && !had.contains(b.id)) b,
  ];
}
