import 'dart:math';

import 'package:globsi/core/data/country.dart';
import 'package:globsi/features/practice/engine/practice_filter.dart';
import 'package:globsi/features/practice/engine/question_generator.dart';

/// One daily question; modes are mixed within a day.
typedef DailyQuestion = ({PracticeMode mode, Question question});

/// The daily challenge: ten questions derived from the date only, so every
/// device with the same data gets the same ones, offline.
abstract final class DailyChallenge {
  /// Question types of a day: four flags, three map and three capitals.
  static const List<PracticeMode> modeMix = [
    PracticeMode.flag,
    PracticeMode.flag,
    PracticeMode.flag,
    PracticeMode.flag,
    PracticeMode.map,
    PracticeMode.map,
    PracticeMode.map,
    PracticeMode.capital,
    PracticeMode.capital,
    PracticeMode.capital,
  ];

  static int seedFor(DateTime day) =>
      day.year * 10000 + day.month * 100 + day.day;

  /// The questions of [day] (its time of day is ignored).
  static List<DailyQuestion> questionsFor(
    DateTime day,
    List<Country> countries,
  ) {
    final random = Random(seedFor(day));
    final modes = [...modeMix]..shuffle(random);
    final answers = [...countries]..shuffle(random);
    QuestionGenerator generator(PracticeMode mode) => QuestionGenerator(
      countries: countries,
      filter: const PracticeFilter(),
      mode: mode,
      random: random,
    );
    final generators = {for (final m in modeMix.toSet()) m: generator(m)};
    return [
      for (final (i, mode) in modes.indexed)
        (mode: mode, question: generators[mode]!.questionFor(answers[i])),
    ];
  }
}

/// Days on which the daily challenge was completed, with their scores.
/// Immutable; pure Dart.
class DailyHistory {
  const new({this.scores = const {}});

  /// Reads [toJson] output; broken data gives an empty history.
  factory fromJson(Object? json) {
    try {
      final map = json! as Map<String, Object?>;
      if (map['version'] != version) return const DailyHistory();
      return DailyHistory(
        scores: (map['days']! as Map<String, Object?>).cast<String, int>(),
      );
    } on Object {
      return const DailyHistory();
    }
  }

  static const int version = 1;

  /// `yyyy-mm-dd` → score out of [DailyChallenge.modeMix] length.
  final Map<String, int> scores;

  static String keyFor(DateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  int? scoreOn(DateTime day) => scores[keyFor(day)];

  bool isDone(DateTime day) => scores.containsKey(keyFor(day));

  /// Saves the first result of [day]; a later one does not replace it.
  DailyHistory record(DateTime day, int score) => isDone(day)
      ? this
      : DailyHistory(scores: {...scores, keyFor(day): score});

  /// Days in a row up to [today]; today not yet played does not break it.
  int streak(DateTime today) {
    var day = DateTime(today.year, today.month, today.day);
    if (!isDone(day)) day = DateTime(day.year, day.month, day.day - 1);
    var count = 0;
    while (isDone(day)) {
      count++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return count;
  }

  /// The most days ever completed in a row.
  int get longestStreak {
    final days = [for (final key in scores.keys) ?DateTime.tryParse(key)]
      ..sort();
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final d in days) {
      final next = previous == null
          ? null
          : DateTime(previous.year, previous.month, previous.day + 1);
      run = next != null && _sameDay(next, d) ? run + 1 : 1;
      best = max(best, run);
      previous = d;
    }
    return best;
  }

  Map<String, Object?> toJson() => {'version': version, 'days': scores};
}

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
