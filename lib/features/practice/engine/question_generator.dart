import 'dart:math';

import 'package:globsi/core/data/country.dart';
import 'package:globsi/features/practice/engine/practice_filter.dart';

/// One question: identify [answer] among [options] (shuffled, includes
/// [answer], no duplicates).
class Question {
  const new({
    required this.answer,
    required this.options,
    this.openAnswer = false,
    this.subject,
    this.optionLabels,
  });

  final Country answer;
  final List<Country> options;

  /// The country the question is about, when that is not [answer] (the
  /// odd-neighbour question asks about [subject]; [answer] is the option
  /// that is not its neighbour).
  final Country? subject;

  /// How options are shown when not by country (football: a player of
  /// each option's country), by country id.
  final Map<String, String>? optionLabels;

  /// The country the question is about: statistics and smart repetition
  /// count it.
  Country get asked => subject ?? answer;

  /// Any country may be given as the answer, not only [options] (find on
  /// the map: the user taps the globe).
  final bool openAnswer;
}

/// Builds practice rounds from the country list.
class QuestionGenerator {
  new({
    required List<Country> countries,
    required this.filter,
    required this.mode,
    Random? random,
    this.weight,
    this.players = const {},
  }) : _all = countries,
       _byId = {for (final c in countries) c.id: c},
       _random = random ?? Random(),
       pool = [
         for (final c in countries)
           if (filter.matches(c) &&
               (mode != PracticeMode.oddNeighbor ||
                   c.neighbors.length >= optionCount - 1) &&
               (mode != PracticeMode.football ||
                   (players[c.id]?.isNotEmpty ?? false)))
             c,
       ];

  static const int roundLength = 10;
  static const int optionCount = 4;

  final List<Country> _all;
  final Map<String, Country> _byId;
  final Random _random;
  final PracticeFilter filter;
  final PracticeMode mode;

  /// Countries the filter allows to be asked about (for the odd-neighbour
  /// question: those with at least three neighbours).
  final List<Country> pool;

  /// Footballer names by country id, for [PracticeMode.football]: only
  /// countries with players are asked or offered.
  final Map<String, List<String>> players;

  /// Relative chance of each country being asked (smart repetition); all
  /// equal when `null`. Must be positive.
  final double Function(Country country)? weight;

  /// Questions for one round: up to [roundLength] different countries from
  /// [pool]. Shorter when the pool is smaller.
  List<Question> generateRound() {
    final answers = _drawAnswers();
    return [
      for (final answer in answers.take(roundLength)) questionFor(answer),
    ];
  }

  /// A question about [country] in this generator's mode.
  Question questionFor(Country country) => switch (mode) {
    PracticeMode.find => Question(
      answer: country,
      options: [country],
      openAnswer: true,
    ),
    PracticeMode.oddNeighbor => _oddNeighborFor(country),
    PracticeMode.football => _footballFor(country),
    _ => Question(answer: country, options: _optionsFor(country)),
  };

  /// Four countries with players; each is shown as one of its players.
  Question _footballFor(Country country) {
    final options = _optionsFor(country);
    return Question(
      answer: country,
      options: options,
      optionLabels: {
        for (final o in options)
          o.id: players[o.id]![_random.nextInt(players[o.id]!.length)],
      },
    );
  }

  /// Three of [subject]'s neighbours and one country that is not.
  Question _oddNeighborFor(Country subject) {
    final neighbourIds = subject.neighbors.toSet();
    final neighbours = [for (final id in subject.neighbors) ?_byId[id]]
      ..shuffle(_random);
    bool outsider(Country c) =>
        c.id != subject.id && !neighbourIds.contains(c.id);
    // With similar choices the odd one is close by (a neighbour's
    // neighbour, else the same continent), so geography matters.
    final candidates = filter.similarChoices
        ? [
            for (final n in neighbours)
              for (final id in n.neighbors)
                if (_byId[id] case final c? when outsider(c)) c,
          ]
        : <Country>[];
    if (candidates.isEmpty && filter.similarChoices) {
      candidates.addAll(
        _all.where((c) => c.continent == subject.continent && outsider(c)),
      );
    }
    if (candidates.isEmpty) candidates.addAll(_all.where(outsider));
    final odd = candidates[_random.nextInt(candidates.length)];
    return Question(
      answer: odd,
      subject: subject,
      options: [...neighbours.take(optionCount - 1), odd]..shuffle(_random),
    );
  }

  /// The pool in random order; with [weight], heavier countries tend to
  /// come first (weighted sampling without replacement, Efraimidis–Spirakis:
  /// sort by u^(1/w)).
  List<Country> _drawAnswers() {
    final weight = this.weight;
    if (weight == null) return [...pool]..shuffle(_random);
    final keyed = [
      for (final c in pool)
        (country: c, key: pow(_random.nextDouble(), 1 / weight(c)).toDouble()),
    ]..sort((a, b) => b.key.compareTo(a.key));
    return [for (final k in keyed) k.country];
  }

  List<Country> _optionsFor(Country answer) {
    final chosen = <Country>[answer];
    final seen = {answer.id};

    // Capital options are shown by capital name, which two countries can
    // share in one language (Lefkoşa for Cyprus and Northern Cyprus).
    bool clashes(Country c) =>
        mode == PracticeMode.capital &&
        chosen.any(
          (o) => o.capital.tr == c.capital.tr || o.capital.en == c.capital.en,
        );

    void takeFrom(Iterable<Country> candidates) {
      final list = candidates.where((c) => !seen.contains(c.id)).toList()
        ..shuffle(_random);
      for (final c in list) {
        if (chosen.length >= optionCount) return;
        if (clashes(c)) continue;
        if (mode == PracticeMode.football &&
            !(players[c.id]?.isNotEmpty ?? false)) {
          continue;
        }
        if (seen.add(c.id)) chosen.add(c);
      }
    }

    if (filter.similarChoices) {
      Iterable<Country> ids(List<String> list) => [
        for (final id in list) ?_byId[id],
      ];
      final similarFlags = ids(answer.similarTo);
      final neighbours = ids(answer.neighbors);
      // Flags are confused by look, places by location: look-alike flags
      // only help in flag questions.
      [
        if (mode == PracticeMode.flag || mode == PracticeMode.flagPick)
          similarFlags,
        neighbours,
        pool.where((c) => c.continent == answer.continent),
        _all.where((c) => c.continent == answer.continent),
      ].forEach(takeFrom);
    } else {
      takeFrom(pool);
    }
    // Small pools: fill up from all countries.
    takeFrom(_all);
    return chosen..shuffle(_random);
  }
}
