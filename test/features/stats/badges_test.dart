import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:globsi/core/data/country.dart';
import 'package:globsi/core/stats/practice_stats.dart';
import 'package:globsi/features/practice/engine/daily_challenge.dart';
import 'package:globsi/features/stats/badges.dart';

void main() {
  final countries = [
    for (final c in (jsonDecode(
      File('assets/data/countries.json').readAsStringSync(),
    ) as List).cast<Map<String, Object?>>())
      Country.fromJson(c),
  ];

  List<BadgeProgress> badges(
    PracticeStats stats, [
    DailyHistory daily = const DailyHistory(),
  ]) => computeBadges(stats: stats, daily: daily, countries: countries);

  BadgeProgress byId(List<BadgeProgress> list, String id) =>
      list.singleWhere((b) => b.id == id);

  PracticeStats round(
    PracticeStats s,
    String mode,
    Iterable<String> ids, {
    bool correct = true,
  }) => s.recordRound(
    mode: mode,
    filterKey: 'k',
    results: [for (final id in ids) (countryId: id, correct: correct)],
  );

  test('nothing is earned at the start; ids are unique', () {
    final list = badges(const PracticeStats());
    expect(list.where((b) => b.earned), isEmpty);
    expect(list.map((b) => b.id).toSet(), hasLength(list.length));
    expect(
      list.where((b) => b.kind == BadgeKind.continentFlags),
      hasLength(Continent.values.length),
    );
  });

  test('continent flags need every country of the continent right', () {
    final africa = [
      for (final c in countries)
        if (c.continent == Continent.africa) c.id,
    ];
    var stats = round(const PracticeStats(), 'flag', africa.skip(1));
    // Wrong answers and other modes do not count.
    stats = round(stats, 'flag', [africa.first], correct: false);
    stats = round(stats, 'map', [africa.first]);
    var b = byId(badges(stats), 'flags_africa');
    expect(b.earned, isFalse);
    expect(b.current, africa.length - 1);
    expect(b.target, africa.length);

    stats = round(stats, 'flag', [africa.first]);
    b = byId(badges(stats), 'flags_africa');
    expect(b.earned, isTrue);
    expect(byId(badges(stats), 'flags_europe').earned, isFalse);
    expect(byId(badges(stats), 'first_round').earned, isTrue);
  });

  test('a flawless full round or daily earns the perfect badge', () {
    final ids = [for (final c in countries.take(10)) c.id];
    expect(
      byId(
        badges(round(const PracticeStats(), 'flag', ids)),
        'perfect_round',
      ).earned,
      isTrue,
    );
    // A short round does not count.
    expect(
      byId(
        badges(round(const PracticeStats(), 'flag', ids.take(5))),
        'perfect_round',
      ).earned,
      isFalse,
    );
    final daily = const DailyHistory().record(DateTime(2026, 5, 2), 10);
    expect(
      byId(badges(const PracticeStats(), daily), 'perfect_round').earned,
      isTrue,
    );
  });

  test('streak badges use the longest daily streak ever', () {
    var daily = const DailyHistory();
    for (var d = 1; d <= 7; d++) {
      daily = daily.record(DateTime(2026, 4, 28 + d), 3);
    }
    daily = daily.record(DateTime(2026, 6, 2), 3);
    expect(daily.longestStreak, 7);
    final list = badges(const PracticeStats(), daily);
    expect(byId(list, 'streak_7').earned, isTrue);
    expect(byId(list, 'streak_30').current, 7);
  });

  test('newlyEarned lists only badges gained', () {
    final before = badges(const PracticeStats());
    final after = badges(round(const PracticeStats(), 'capital', ['FR']));
    expect(newlyEarned(before, after).map((b) => b.id), ['first_round']);
    expect(newlyEarned(after, after), isEmpty);
  });
}
