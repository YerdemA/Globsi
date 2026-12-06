import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:globsi/core/data/country.dart';
import 'package:globsi/features/practice/engine/neighbor_round.dart';
import 'package:globsi/features/practice/engine/practice_filter.dart';

void main() {
  final countries = [
    for (final c in (jsonDecode(
      File('assets/data/countries.json').readAsStringSync(),
    ) as List).cast<Map<String, Object?>>())
      Country.fromJson(c),
  ];
  final byId = {for (final c in countries) c.id: c};

  NeighborQuestionGenerator generator({
    PracticeFilter filter = const PracticeFilter(),
    int seed = 1,
  }) => NeighborQuestionGenerator(
    countries: countries,
    filter: filter,
    random: Random(seed),
  );

  group('NeighborQuestionGenerator', () {
    test('leaves out countries without land neighbours', () {
      final pool = generator().pool;
      expect(pool.every((c) => c.neighbors.isNotEmpty), isTrue);
      expect(pool.map((c) => c.id), isNot(contains('IS')));
      expect(pool.map((c) => c.id), contains('TR'));
    });

    test('every pool country gets all neighbours and the right option '
        'count, without duplicates', () {
      final g = generator();
      for (var seed = 0; seed < 30; seed++) {
        final round = generator(seed: seed).generateRound();
        for (final q in round) {
          final ids = q.options.map((o) => o.id).toList();
          expect(ids.toSet(), hasLength(ids.length));
          expect(ids, isNot(contains(q.country.id)));
          expect(ids.toSet().containsAll(q.country.neighbors), isTrue);
          expect(
            ids,
            hasLength(NeighborQuestionGenerator.optionCountFor(q.country)),
          );
        }
      }
      expect(g.pool.length, greaterThan(150));
    });

    test('a single neighbour still gets four options', () {
      final haiti = byId['HT']!;
      expect(haiti.neighbors, ['DO']);
      expect(NeighborQuestionGenerator.optionCountFor(haiti), 4);
      expect(NeighborQuestionGenerator.optionCountFor(byId['TR']!), 16);
    });

    test('distractors are nearby', () {
      final q = generator().generateRound().firstWhere(
        (q) => q.country.continent == Continent.europe,
        orElse: () => throw StateError('no European question'),
      );
      final wrong = q.options.where((o) => !q.country.neighbors.contains(o.id));
      // Second-ring neighbours or close countries, not across the world.
      expect(wrong.where((o) => o.continent == Continent.oceania), isEmpty);
    });

    test('a round has 10 different countries and respects the filter', () {
      final round = generator(
        filter: const PracticeFilter(continents: {Continent.africa}),
      ).generateRound();
      expect(round, hasLength(10));
      expect(round.map((q) => q.country.id).toSet(), hasLength(10));
      expect(
        round.every((q) => q.country.continent == Continent.africa),
        isTrue,
      );
    });
  });

  test('every filter combination gives valid rounds or an empty pool', () {
    for (var mask = 0; mask < 1 << Continent.values.length; mask++) {
      final continents = {
        for (final (i, c) in Continent.values.indexed)
          if (mask & (1 << i) != 0) c,
      };
      for (final difficulty in DifficultyFilter.values) {
        final g = generator(
          filter: PracticeFilter(
            continents: continents,
            difficulty: difficulty,
          ),
          seed: mask,
        );
        if (g.pool.isEmpty) continue;
        final round = g.generateRound();
        expect(round, hasLength(min(10, g.pool.length)));
        for (final q in round) {
          expect(
            q.options.map((o) => o.id).toSet().containsAll(q.neighborIds),
            isTrue,
          );
        }
      }
    }
  });

  group('NeighborResult', () {
    final question = NeighborQuestion(
      country: byId['TR']!,
      options: [
        for (final id in [...byId['TR']!.neighbors, 'RS', 'UA']) byId[id]!,
      ],
    );
    final all = byId['TR']!.neighbors.toSet();

    test('exactly the neighbours is perfect', () {
      final r = NeighborResult(question, all);
      expect(r.isPerfect, isTrue);
      expect(r.accuracy, 1);
    });

    test('nothing picked scores zero', () {
      final r = NeighborResult(question, {});
      expect(r.accuracy, 0);
      expect(r.missed, all);
    });

    test('picking everything is penalised for the wrong ones', () {
      final r = NeighborResult(question, {...all, 'RS', 'UA'});
      expect(r.wrong, {'RS', 'UA'});
      expect(r.accuracy, closeTo(all.length / (all.length + 2), 1e-9));
      expect(r.isPerfect, isFalse);
    });

    test('a missed neighbour counts against the score', () {
      final picked = {...all}..remove(all.first);
      final r = NeighborResult(question, picked);
      expect(r.missed, {all.first});
      expect(r.accuracy, closeTo((all.length - 1) / all.length, 1e-9));
    });
  });

  group('NeighborRoundState', () {
    test('records answers and computes the summary', () {
      final round = generator().generateRound().take(2).toList();
      var state = NeighborRoundState.start(round);
      state = state.answer(round[0].neighborIds).next();
      expect(() => state.next(), throwsStateError);
      state = state.answer({}).next();
      expect(state.isFinished, isTrue);
      expect(state.perfectCount, 1);
      expect(state.averageAccuracy, closeTo(0.5, 1e-9));
    });

    test('rejects picks that are not options', () {
      final round = generator().generateRound();
      final state = NeighborRoundState.start(round);
      expect(() => state.answer({'XX'}), throwsArgumentError);
    });
  });
}
