import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:globsi/core/data/country.dart';
import 'package:globsi/core/stats/review_schedule.dart';
import 'package:globsi/features/practice/engine/practice_filter.dart';
import 'package:globsi/features/practice/engine/question_generator.dart';

void main() {
  group('ReviewSchedule', () {
    test('wrong answers go to box 0, right ones move up to the top box', () {
      var s = const ReviewSchedule();
      s = s.record('flag', [(countryId: 'FR', correct: true)]);
      expect(s.entry('flag', 'FR')!.box, 0);
      for (var i = 0; i < 10; i++) {
        s = s.record('flag', [(countryId: 'FR', correct: true)]);
      }
      expect(s.entry('flag', 'FR')!.box, ReviewSchedule.maxBox);
      s = s.record('flag', [(countryId: 'FR', correct: false)]);
      expect(s.entry('flag', 'FR')!.box, 0);
      expect(s.rounds['flag'], 12);
      expect(s.entry('map', 'FR'), isNull);
    });

    test('weights favour mistakes and countries that are due', () {
      var s = const ReviewSchedule().record('flag', [
        (countryId: 'FR', correct: false),
        (countryId: 'DE', correct: true),
      ]);
      // Just asked: not due yet (box 0 is due after one round).
      expect(s.weight('flag', 'FR'), ReviewSchedule.boxWeights[0]);
      expect(s.weight('flag', 'IT'), 1);
      s = s.record('flag', const []);
      expect(
        s.weight('flag', 'FR'),
        ReviewSchedule.boxWeights[0] * ReviewSchedule.dueBoost,
      );
      // Answered right again and again: rarely asked.
      for (var i = 0; i < 4; i++) {
        s = s.record('flag', [(countryId: 'DE', correct: true)]);
      }
      expect(s.weight('flag', 'DE'), lessThan(1));
      // Other modes are independent.
      expect(s.weight('map', 'FR'), 1);
    });

    test('JSON round trip; broken data gives an empty schedule', () {
      final s = const ReviewSchedule().record('map', [
        (countryId: 'TR', correct: false),
        (countryId: 'GR', correct: true),
      ]);
      final back = ReviewSchedule.fromJson(jsonDecode(jsonEncode(s.toJson())));
      expect(back.entry('map', 'TR')!.box, 0);
      expect(back.entry('map', 'GR')!.lastRound, 1);
      expect(back.rounds, {'map': 1});
      expect(ReviewSchedule.fromJson(null).entries, isEmpty);
      expect(ReviewSchedule.fromJson({'version': 99}).entries, isEmpty);
      expect(
        ReviewSchedule.fromJson({'version': 1, 'entries': 3}).rounds,
        <String, int>{},
      );
    });
  });

  test('a missed country is asked clearly more often', () {
    final countries = [
      for (final c in (jsonDecode(
        File('assets/data/countries.json').readAsStringSync(),
      ) as List).cast<Map<String, Object?>>())
        Country.fromJson(c),
    ];
    var schedule = const ReviewSchedule().record('flag', [
      (countryId: 'BT', correct: false),
    ]);
    schedule = schedule.record('flag', const []);
    final generator = QuestionGenerator(
      countries: countries,
      filter: const PracticeFilter(),
      mode: PracticeMode.flag,
      random: Random(7),
      weight: (c) => schedule.weight('flag', c.id),
    );
    const rounds = 2000;
    final counts = <String, int>{};
    for (var i = 0; i < rounds; i++) {
      for (final q in generator.generateRound()) {
        counts.update(q.answer.id, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    final missed = counts['BT']! / rounds;
    final others = [
      for (final c in countries)
        if (c.id != 'BT') (counts[c.id] ?? 0) / rounds,
    ];
    final average = others.reduce((a, b) => a + b) / others.length;
    // Unseen countries come up in about 10/202 of rounds.
    expect(average, closeTo(10 / countries.length, 0.01));
    expect(missed, greaterThan(average * 5));
  });
}
