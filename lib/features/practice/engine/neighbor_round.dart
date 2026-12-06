import 'dart:math';

import 'package:globsi/core/data/country.dart';
import 'package:globsi/features/practice/engine/practice_filter.dart';

/// "Which countries border [country]?": pick the neighbours among [options].
class NeighborQuestion {
  const new({required this.country, required this.options});

  final Country country;

  /// Shuffled; includes every neighbour, no duplicates.
  final List<Country> options;

  Set<String> get neighborIds => country.neighbors.toSet();
}

/// How well a set of picked countries matches the real neighbours.
class NeighborResult {
  new(NeighborQuestion question, Set<String> picked)
    : correct = picked.intersection(question.neighborIds),
      wrong = picked.difference(question.neighborIds),
      missed = question.neighborIds.difference(picked);

  /// Picked and real neighbours.
  final Set<String> correct;

  /// Picked but not neighbours.
  final Set<String> wrong;

  /// Real neighbours left unpicked.
  final Set<String> missed;

  int get neighborCount => correct.length + missed.length;

  /// `correct / (neighbours + wrong)`: 1 only when exactly the neighbours
  /// were picked; both missing and extra picks lower it.
  double get accuracy => correct.length / (neighborCount + wrong.length);

  bool get isPerfect => wrong.isEmpty && missed.isEmpty;
}

/// Builds neighbour rounds. Islands (no land neighbours) are left out.
class NeighborQuestionGenerator {
  new({
    required List<Country> countries,
    required PracticeFilter filter,
    Random? random,
  }) : _all = countries,
       _byId = {for (final c in countries) c.id: c},
       _random = random ?? Random(),
       pool = [
         for (final c in countries)
           if (c.neighbors.isNotEmpty && filter.matches(c)) c,
       ];

  static const int roundLength = 10;

  /// At least this many options, even for a single neighbour.
  static const int minOptions = 4;

  final List<Country> _all;
  final Map<String, Country> _byId;
  final Random _random;

  /// Countries that can be asked.
  final List<Country> pool;

  static int optionCountFor(Country c) =>
      max(minOptions, c.neighbors.length * 2);

  List<NeighborQuestion> generateRound() {
    final countries = [...pool]..shuffle(_random);
    return [
      for (final c in countries.take(roundLength))
        NeighborQuestion(country: c, options: _optionsFor(c)),
    ];
  }

  List<Country> _optionsFor(Country country) {
    final neighbors = [for (final id in country.neighbors) ?_byId[id]];
    final count = optionCountFor(country);
    final seen = {country.id, for (final n in neighbors) n.id};
    final options = [...neighbors];

    // Distractors should be plausible: first the neighbours' neighbours,
    // then the nearest other countries.
    final secondRing = [
      for (final n in neighbors)
        for (final id in n.neighbors)
          if (!seen.contains(id)) ?_byId[id],
    ]..shuffle(_random);
    for (final c in secondRing) {
      if (options.length >= count) break;
      if (seen.add(c.id)) options.add(c);
    }
    if (options.length < count) {
      final nearest = [
        for (final c in _all)
          if (!seen.contains(c.id)) c,
      ]..sort((a, b) => _distance(country, a).compareTo(_distance(country, b)));
      for (final c in nearest) {
        if (options.length >= count) break;
        if (seen.add(c.id)) options.add(c);
      }
    }
    return options..shuffle(_random);
  }

  /// Angular distance between centroids (radians).
  static double _distance(Country a, Country b) {
    const rad = pi / 180;
    final lat1 = a.centroidLat * rad;
    final lat2 = b.centroidLat * rad;
    final dLon = (b.centroidLon - a.centroidLon) * rad;
    final c = sin(lat1) * sin(lat2) + cos(lat1) * cos(lat2) * cos(dLon);
    return acos(c.clamp(-1.0, 1.0));
  }
}

/// Progress through a neighbour round. Immutable.
class NeighborRoundState {
  const new _({
    required this.questions,
    required this.index,
    required this.results,
  });

  factory start(List<NeighborQuestion> questions) {
    if (questions.isEmpty) {
      throw ArgumentError.value(questions, 'questions', 'must not be empty');
    }
    return NeighborRoundState._(
      questions: List.unmodifiable(questions),
      index: 0,
      results: const [],
    );
  }

  final List<NeighborQuestion> questions;
  final int index;
  final List<NeighborResult> results;

  int get length => questions.length;
  bool get isShortened => length < NeighborQuestionGenerator.roundLength;
  bool get isFinished => index >= length;
  NeighborQuestion get current => questions[index];
  bool get isAnswered => results.length > index;
  NeighborResult? get currentResult => isAnswered ? results[index] : null;

  /// Questions answered exactly right.
  int get perfectCount => results.where((r) => r.isPerfect).length;

  /// Mean accuracy over answered questions, 0–1.
  double get averageAccuracy => results.isEmpty
      ? 0
      : results.map((r) => r.accuracy).reduce((a, b) => a + b) / results.length;

  NeighborRoundState answer(Set<String> picked) {
    if (isFinished || isAnswered) {
      throw StateError('Question already answered');
    }
    final ids = {for (final o in current.options) o.id};
    if (!ids.containsAll(picked)) {
      throw ArgumentError.value(picked, 'picked', 'not all are options');
    }
    return NeighborRoundState._(
      questions: questions,
      index: index,
      results: List.unmodifiable([...results, NeighborResult(current, picked)]),
    );
  }

  NeighborRoundState next() {
    if (!isAnswered) throw StateError('Answer the question first');
    return NeighborRoundState._(
      questions: questions,
      index: index + 1,
      results: results,
    );
  }
}
