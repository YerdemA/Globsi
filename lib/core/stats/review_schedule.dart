import 'dart:math';

/// Where one country stands in spaced repetition for one mode.
class ReviewEntry {
  const new({required this.box, required this.lastRound});

  factory fromJson(Object? json) {
    final list = (json! as List<Object?>).cast<int>();
    return ReviewEntry(box: list[0], lastRound: list[1]);
  }

  /// Leitner box: 0 after a wrong answer, one up after each right one.
  final int box;

  /// The mode's round number when this country was last asked.
  final int lastRound;

  List<int> toJson() => [box, lastRound];
}

/// Simple Leitner boxes per mode (ROADMAP stage 11, "smart repetition").
///
/// A wrong answer puts the country in box 0, a right one moves it up a box.
/// Low boxes are asked more often; a country not asked for longer than its
/// box's interval gets a boost. Unseen countries have weight 1.
///
/// Immutable; [record] returns an updated copy. Pure Dart.
class ReviewSchedule {
  const new({this.entries = const {}, this.rounds = const {}});

  /// Reads [toJson] output; broken data gives an empty schedule.
  factory fromJson(Object? json) {
    try {
      final map = json! as Map<String, Object?>;
      if (map['version'] != version) return const ReviewSchedule();
      return ReviewSchedule(
        entries: {
          for (final MapEntry(key: mode, value: perCountry)
              in (map['entries']! as Map<String, Object?>).entries)
            mode: {
              for (final MapEntry(:key, :value)
                  in (perCountry! as Map<String, Object?>).entries)
                key: ReviewEntry.fromJson(value),
            },
        },
        rounds: (map['rounds']! as Map<String, Object?>).cast<String, int>(),
      );
    } on Object {
      return const ReviewSchedule();
    }
  }

  static const int version = 1;

  /// Selection weight per box.
  static const List<double> boxWeights = [6, 3, 1.5, 1, 0.5];

  /// Rounds after which a country in each box is due again.
  static const List<int> intervals = [1, 2, 4, 8, 16];

  /// Weight multiplier for a country that is due.
  static const double dueBoost = 2;

  static int get maxBox => boxWeights.length - 1;

  /// mode → country id → entry.
  final Map<String, Map<String, ReviewEntry>> entries;

  /// Rounds recorded per mode.
  final Map<String, int> rounds;

  ReviewEntry? entry(String mode, String countryId) =>
      entries[mode]?[countryId];

  /// How likely [countryId] is to be asked in [mode], relative to an
  /// unseen country (1).
  double weight(String mode, String countryId) {
    final e = entry(mode, countryId);
    if (e == null) return 1;
    final since = (rounds[mode] ?? 0) - e.lastRound;
    final due = since >= intervals[e.box];
    return boxWeights[e.box] * (due ? dueBoost : 1);
  }

  /// Adds one finished round of [mode].
  ReviewSchedule record(
    String mode,
    Iterable<({String countryId, bool correct})> results,
  ) {
    final round = (rounds[mode] ?? 0) + 1;
    final perCountry = {...?entries[mode]};
    for (final r in results) {
      final box = perCountry[r.countryId]?.box ?? -1;
      perCountry[r.countryId] = ReviewEntry(
        box: r.correct ? min(box + 1, maxBox) : 0,
        lastRound: round,
      );
    }
    return ReviewSchedule(
      entries: {...entries, mode: perCountry},
      rounds: {...rounds, mode: round},
    );
  }

  Map<String, Object?> toJson() => {
    'version': version,
    'entries': {
      for (final MapEntry(key: mode, value: perCountry) in entries.entries)
        mode: {
          for (final MapEntry(:key, :value) in perCountry.entries)
            key: value.toJson(),
        },
    },
    'rounds': rounds,
  };
}
