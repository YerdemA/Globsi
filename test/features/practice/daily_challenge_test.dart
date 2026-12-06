import 'dart:convert';
import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:globsi/core/data/country.dart';
import 'package:globsi/core/data/country_repository.dart';
import 'package:globsi/core/data/preferences.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/features/globe/globe_providers.dart';
import 'package:globsi/features/practice/daily_screen.dart';
import 'package:globsi/features/practice/daily_service.dart';
import 'package:globsi/features/practice/engine/daily_challenge.dart';
import 'package:globsi/features/practice/engine/practice_filter.dart';
import 'package:globsi/features/practice/option_button.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final countries = [
    for (final c in (jsonDecode(
      File('assets/data/countries.json').readAsStringSync(),
    ) as List).cast<Map<String, Object?>>())
      Country.fromJson(c),
  ];

  List<String> describe(List<DailyQuestion> qs) => [
    for (final q in qs)
      [
        q.mode.name,
        q.question.answer.id,
        for (final o in q.question.options) o.id,
      ].join(':'),
  ];

  group('DailyChallenge', () {
    test('the same day always gives the same questions', () {
      final morning = DateTime(2026, 12, 6, 7);
      final night = DateTime(2026, 12, 6, 23, 59);
      expect(
        describe(DailyChallenge.questionsFor(morning, countries)),
        describe(DailyChallenge.questionsFor(night, countries)),
      );
      expect(
        describe(DailyChallenge.questionsFor(morning, countries)),
        isNot(
          describe(
            DailyChallenge.questionsFor(DateTime(2026, 12, 7), countries),
          ),
        ),
      );
    });

    test('ten different countries in a fixed mix of modes', () {
      for (var d = 0; d < 60; d++) {
        final day = DateTime(2026, 1, 1 + d);
        final qs = DailyChallenge.questionsFor(day, countries);
        expect(qs, hasLength(10));
        expect(qs.map((q) => q.question.answer.id).toSet(), hasLength(10));
        expect(qs.where((q) => q.mode == PracticeMode.flag), hasLength(4));
        expect(qs.where((q) => q.mode == PracticeMode.map), hasLength(3));
        expect(qs.where((q) => q.mode == PracticeMode.capital), hasLength(3));
        for (final q in qs) {
          final ids = q.question.options.map((o) => o.id).toList();
          expect(ids, hasLength(4));
          expect(ids.toSet(), hasLength(4));
          expect(ids, contains(q.question.answer.id));
        }
      }
    });
  });

  group('DailyHistory', () {
    test('keeps the first score of a day', () {
      final day = DateTime(2026, 3, 5);
      final h = const DailyHistory().record(day, 7).record(day, 10);
      expect(h.scoreOn(DateTime(2026, 3, 5, 20)), 7);
      expect(h.scores.keys, ['2026-03-05']);
    });

    test('streak counts days in a row, today optional', () {
      var h = const DailyHistory();
      for (final d in [1, 2, 3, 5, 6]) {
        h = h.record(DateTime(2026, 3, d), 5);
      }
      expect(h.streak(DateTime(2026, 3, 6)), 2);
      // Today (7th) not played yet: the streak still stands.
      expect(h.streak(DateTime(2026, 3, 7)), 2);
      expect(h.streak(DateTime(2026, 3, 8)), 0);
      expect(h.streak(DateTime(2026, 3, 3)), 3);
      // Across a month end.
      h = h.record(DateTime(2026, 2, 28), 1).record(DateTime(2026, 2, 27), 1);
      expect(h.streak(DateTime(2026, 3, 3)), 5);
    });

    test('JSON round trip; broken data gives an empty history', () {
      final h = const DailyHistory().record(DateTime(2026, 12, 6), 9);
      expect(DailyHistory.fromJson(jsonDecode(jsonEncode(h.toJson()))).scores, {
        '2026-12-06': 9,
      });
      expect(DailyHistory.fromJson('x').scores, isEmpty);
      expect(DailyHistory.fromJson({'version': 2}).scores, isEmpty);
    });
  });

  group('DailyScreen', () {
    late CountryCatalog catalog;
    late GlobeGeometry geometry;

    setUpAll(() async {
      final repository = CountryRepository(rootBundle);
      catalog = await repository.loadCatalog();
      geometry = GlobeGeometry(await repository.loadGeo());
    });

    Future<ProviderContainer> pump(
      WidgetTester tester, {
      Map<String, Object> prefs = const {},
    }) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.625;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues(prefs);
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
          countryCatalogProvider.overrideWith((ref) => catalog),
          globeGeometryProvider.overrideWith((ref) => geometry),
          todayProvider.overrideWithValue(() => DateTime(2026, 12, 6, 10)),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: DailyScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return container;
    }

    testWidgets('play today once, then see the score and the calendar', (
      tester,
    ) async {
      final yesterday = jsonEncode(
        const DailyHistory().record(DateTime(2026, 12, 5), 6).toJson(),
      );
      final container = await pump(
        tester,
        prefs: {DailyService.storageKey: yesterday},
      );
      expect(find.text('1-day streak'), findsOneWidget);
      expect(find.text('December 2026'), findsOneWidget);
      expect(find.bySemanticsLabel('December 5, 2026: 6/10'), findsOneWidget);
      expect(
        find.bySemanticsLabel('December 6, 2026: not played'),
        findsOneWidget,
      );

      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      for (var i = 0; i < 10; i++) {
        expect(find.text('Question ${i + 1} of 10'), findsOneWidget);
        await tester.tap(find.byType(OptionButton).first);
        await tester.pumpAndSettle();
        await tester.tap(find.text(i == 9 ? 'See results' : 'Continue'));
        await tester.pumpAndSettle();
      }
      final score = container
          .read(dailyProvider)
          .scoreOn(DateTime(2026, 12, 6));
      expect(score, isNotNull);
      expect(find.text('$score / 10'), findsOneWidget);
      expect(find.text('2-day streak'), findsOneWidget);
      // No replay of the daily round.
      expect(find.text('Play again'), findsNothing);
      expect(find.text('Main menu'), findsOneWidget);
    });

    testWidgets('a played day shows its score instead of Start', (
      tester,
    ) async {
      final today = jsonEncode(
        const DailyHistory().record(DateTime(2026, 12, 6), 8).toJson(),
      );
      await pump(tester, prefs: {DailyService.storageKey: today});
      expect(
        find.text("Today's score: 8/10. New questions tomorrow!"),
        findsOneWidget,
      );
      expect(find.text('Start'), findsNothing);
    });
  });
}
