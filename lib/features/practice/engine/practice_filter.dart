import 'package:globsi/core/data/country.dart';

/// Practice modes; the name is the key in the statistics.
enum PracticeMode {
  map,
  flag,

  /// Name the capital of the shown country.
  capital,

  /// Tap the named country on the globe.
  find,

  /// Pick a country's land neighbours (own engine: `neighbor_round.dart`).
  neighbors,

  /// Pick the flag of the named country.
  flagPick,

  /// Which of four countries is not a neighbour of the shown one?
  oddNeighbor,

  /// Which of four footballers played for the shown country?
  football,
}

enum DifficultyFilter {
  easy(1),
  medium(2),
  hard(3),
  mixed(null);

  new(this.level);

  /// Matching `difficulty` value, or `null` for any.
  final int? level;
}

/// Round settings chosen before a round starts.
class PracticeFilter {
  const new({
    this.continents = const {},
    this.difficulty = DifficultyFilter.mixed,
    this.similarChoices = true,
  });

  /// Parses [key]; unknown parts fall back to the defaults.
  factory fromKey(String key) {
    final parts = {
      for (final p in key.split(';'))
        if (p.indexOf('=') case final i when i > 0)
          p.substring(0, i): p.substring(i + 1),
    };
    final c = parts['c'];
    return PracticeFilter(
      continents: c == null || c == 'all'
          ? const {}
          : {
              for (final json in c.split('+'))
                ?Continent.values.where((v) => v.json == json).firstOrNull,
            },
      difficulty:
          DifficultyFilter.values
              .where((d) => d.name == parts['d'])
              .firstOrNull ??
          DifficultyFilter.mixed,
      similarChoices: parts['s'] != '0',
    );
  }

  /// Selected continents; empty means all.
  final Set<Continent> continents;
  final DifficultyFilter difficulty;

  /// Wrong options resemble the answer (similar flags, neighbours, same
  /// continent) instead of being random.
  final bool similarChoices;

  bool matches(Country c) =>
      (continents.isEmpty || continents.contains(c.continent)) &&
      (difficulty.level == null || c.difficulty == difficulty.level);

  PracticeFilter copyWith({
    Set<Continent>? continents,
    DifficultyFilter? difficulty,
    bool? similarChoices,
  }) => PracticeFilter(
    continents: continents ?? this.continents,
    difficulty: difficulty ?? this.difficulty,
    similarChoices: similarChoices ?? this.similarChoices,
  );

  /// Stable identifier of this combination (e.g. for best scores).
  String get key {
    final c = continents.isEmpty
        ? 'all'
        : (continents.map((c) => c.json).toList()..sort()).join('+');
    return 'c=$c;d=${difficulty.name};s=${similarChoices ? 1 : 0}';
  }
}
