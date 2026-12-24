import 'dart:io';
import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:globsi/core/data/country_repository.dart';
import 'package:globsi/core/data/preferences.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/core/sound/sound_effects.dart';
import 'package:globsi/core/stats/review_service.dart';
import 'package:globsi/core/stats/stats_service.dart';
import 'package:globsi/features/globe/globe_providers.dart';
import 'package:globsi/features/globe/globe_view.dart';
import 'package:globsi/features/practice/engine/practice_filter.dart';
import 'package:globsi/features/practice/find_question_view.dart';
import 'package:globsi/features/practice/football_data.dart';
import 'package:globsi/features/practice/option_button.dart';
import 'package:globsi/features/practice/practice_screen.dart';
import 'package:globsi/features/practice/practice_variants_screen.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/sound/recording_sound_player.dart';

void main() {
  late CountryCatalog catalog;
  late GlobeGeometry geometry;
  late ProviderContainer container;
  late RecordingSoundPlayer sounds;

  setUpAll(() async {
    final repository = CountryRepository(rootBundle);
    catalog = await repository.loadCatalog();
    geometry = GlobeGeometry(await repository.loadGeo());
  });

  Future<void> pumpPractice(
    WidgetTester tester,
    PracticeMode mode, {
    bool variants = false,
  }) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    sounds = RecordingSoundPlayer();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        soundPlayerProvider.overrideWithValue(sounds),
        countryCatalogProvider.overrideWith((ref) => catalog),
        globeGeometryProvider.overrideWith((ref) => geometry),
        footballersProvider.overrideWith(
          (ref) => parseFootballers(
            File('assets/data/footballers.json').readAsStringSync(),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => variants
                          ? PracticeVariantsScreen(
                              initial: mode,
                              random: Random(3),
                            )
                          : PracticeScreen(mode: mode, random: Random(3)),
                    ),
                  ),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  /// Answers the current question with the first option.
  Future<void> answerFirst(WidgetTester tester) async {
    await tester.tap(find.byType(OptionButton).first);
    await tester.pumpAndSettle();
  }

  testWidgets('a flag round goes from filters through 10 questions to the '
      'summary', (tester) async {
    await pumpPractice(tester, PracticeMode.flag);
    expect(find.text('202 countries match these filters'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 10'), findsOneWidget);
    expect(find.text('Whose flag is this?'), findsOneWidget);
    expect(find.byType(OptionButton), findsNWidgets(4));
    expect(find.text('Continue'), findsNothing);

    for (var i = 0; i < 10; i++) {
      await answerFirst(tester);
      // Feedback uses an icon, not just color.
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(
        find.textContaining(RegExp(r'^(Correct!|Wrong\.)')),
        findsOneWidget,
      );
      // The answer is heard too.
      expect(
        sounds.played.last,
        find.text('Correct!').evaluate().isNotEmpty
            ? Sfx.correct.asset
            : Sfx.wrong.asset,
      );
      await tester.tap(find.text(i == 9 ? 'See results' : 'Continue'));
      await tester.pumpAndSettle();
    }

    expect(find.textContaining(' / 10'), findsOneWidget);
    expect(find.text('Play again'), findsOneWidget);
    final stats = container.read(statsProvider);
    expect(stats.roundsCompleted, 1);
    expect(stats.totals(mode: 'flag').total, 10);
    // Smart repetition remembers every asked country.
    final review = container.read(reviewProvider);
    expect(review.rounds['flag'], 1);
    expect(review.entries['flag'], hasLength(10));
    // The first round on a filter sets, but does not beat, a best score.
    expect(find.text('New best score!'), findsNothing);
    expect(find.text('New badge: First round'), findsOneWidget);
    expect(find.text('Main menu'), findsOneWidget);
    expect(
      sounds.played,
      containsAllInOrder([Sfx.roundEnd.asset, Sfx.badge.asset]),
    );

    await tester.tap(find.text('Play again'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 10'), findsOneWidget);
  });

  testWidgets('a small pool shortens the round and says so', (tester) async {
    await pumpPractice(tester, PracticeMode.flag);
    await tester.tap(find.widgetWithText(FilterChip, 'South America'));
    await tester.pump();
    await tester.tap(find.text('Easy'));
    await tester.pumpAndSettle();
    expect(find.textContaining('The round will have only'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pump();
    expect(find.textContaining('questions with these filters'), findsOneWidget);
    expect(
      find.textContaining(RegExp(r'Question 1 of [1-9]$')),
      findsOneWidget,
    );
  });

  testWidgets('map practice shows the globe and four names', (tester) async {
    await pumpPractice(tester, PracticeMode.map);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.text('Which country is highlighted?'), findsOneWidget);
    expect(find.byType(OptionButton), findsNWidgets(4));

    await answerFirst(tester);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Question 2 of 10'), findsOneWidget);
  });

  testWidgets('find on map: tap a country, confirm, see the answer', (
    tester,
  ) async {
    await pumpPractice(tester, PracticeMode.find);
    // No similar choices in this mode.
    expect(find.text('Similar choices'), findsNothing);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.text('Find this country on the globe'), findsOneWidget);
    expect(find.text('Tap the country, then confirm'), findsOneWidget);
    final confirm = find.widgetWithText(FilledButton, 'Confirm');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);

    final view = tester.widget<FindQuestionView>(find.byType(FindQuestionView));
    final answer = view.state.current.answer;
    final wrong = answer.id == 'FR' ? catalog['DE']! : catalog['FR']!;
    final globe = tester.widget<GlobeView>(find.byType(GlobeView));
    // Taps on the sea or on land outside the list are ignored.
    globe.onCountryTap!(null);
    globe.onCountryTap!('_GRL');
    await tester.pump();
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);

    // The continent hint outlines every country of the answer's continent.
    expect(globe.outlineIds, isEmpty);
    await tester.tap(find.text('Show the continent'));
    await tester.pumpAndSettle();
    final hinted = tester.widget<GlobeView>(find.byType(GlobeView)).outlineIds;
    expect(hinted, contains(answer.id));
    expect(hinted, {
      for (final c in catalog.countries)
        if (c.continent == answer.continent) c.id,
    });
    expect(find.text('Show the continent'), findsNothing);

    sounds.played.clear();
    globe.onCountryTap!(wrong.id);
    await tester.pump();
    expect(sounds.played, [Sfx.tap.asset]);
    // The pick is not named before answering: that would give it away.
    expect(find.textContaining(wrong.name.en), findsNothing);
    expect(
      find.text('Country picked. Confirm, or tap another one'),
      findsOneWidget,
    );
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(find.text('Wrong. You picked ${wrong.name.en}.'), findsOneWidget);
    final after = tester.widget<GlobeView>(find.byType(GlobeView));
    expect(after.selectedId, answer.id);
    expect(after.relatedIds, {wrong.id});
    // Taps no longer change anything.
    after.onCountryTap!(answer.id);
    await tester.pump();
    expect(find.text('Wrong. You picked ${wrong.name.en}.'), findsOneWidget);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    final next = tester
        .widget<FindQuestionView>(find.byType(FindQuestionView))
        .state
        .current
        .answer;
    // The hint is reset for the next question.
    expect(
      tester.widget<GlobeView>(find.byType(GlobeView)).outlineIds,
      isEmpty,
    );
    expect(find.text('Show the continent'), findsOneWidget);
    tester.widget<GlobeView>(find.byType(GlobeView)).onCountryTap!(next.id);
    await tester.pump();
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
    expect(find.text('Score: 1'), findsOneWidget);
  });

  testWidgets('flag practice switches to picking the flag, remembered', (
    tester,
  ) async {
    await pumpPractice(tester, PracticeMode.flag, variants: true);
    expect(find.text('Question type'), findsOneWidget);
    await tester.tap(find.text('Pick the flag'));
    await tester.pumpAndSettle();
    expect(
      container.read(sharedPreferencesProvider).getString('practiceType.flag'),
      'flagPick',
    );
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.text("Which is this country's flag?"), findsOneWidget);
    expect(find.bySemanticsLabel('Flag 1'), findsOneWidget);
    expect(find.bySemanticsLabel('Flag 4'), findsOneWidget);
    expect(find.byType(OptionButton), findsNothing);

    await tester.tap(find.bySemanticsLabel('Flag 1'));
    await tester.pumpAndSettle();
    // Names appear once answered.
    expect(find.bySemanticsLabel('Flag 1'), findsNothing);
    expect(
      find.textContaining(RegExp(r'^(Correct!|Wrong\. You picked)')),
      findsOneWidget,
    );
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('neighbour practice offers the odd-one-out question', (
    tester,
  ) async {
    await pumpPractice(tester, PracticeMode.neighbors, variants: true);
    expect(find.text('All neighbours'), findsOneWidget);
    await tester.tap(find.text('Odd one out'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Only countries with at least three land neighbours are asked.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(
      find.text('Which is not a neighbour of this country?'),
      findsOneWidget,
    );
    expect(find.byType(OptionButton), findsNWidgets(4));
    await answerFirst(tester);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Question 2 of 10'), findsOneWidget);
  });

  testWidgets('keys 1-4 answer and Enter moves on (web, desktop)', (
    tester,
  ) async {
    await pumpPractice(tester, PracticeMode.flag);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 10'), findsOneWidget);
    // Enter does nothing before an answer.
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit2);
    await tester.pumpAndSettle();
    final buttons = tester
        .widgetList<OptionButton>(find.byType(OptionButton))
        .toList();
    expect(buttons[1].feedback, isNot(OptionFeedback.none));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Question 2 of 10'), findsOneWidget);
  });

  testWidgets('football: players as options, their country once answered', (
    tester,
  ) async {
    await pumpPractice(tester, PracticeMode.football);
    expect(
      find.textContaining('Only countries with player data are asked.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(
      find.text("Who played for this country's national team?"),
      findsOneWidget,
    );
    final labels = [
      for (final b in tester.widgetList<OptionButton>(
        find.byType(OptionButton),
      ))
        b.label,
    ];
    final names = {for (final c in catalog.countries) c.name.en};
    expect(labels.any(names.contains), isFalse);
    await answerFirst(tester);
    // After answering each player shows the country they played for.
    final answered = [
      for (final b in tester.widgetList<OptionButton>(
        find.byType(OptionButton),
      ))
        b.label,
    ];
    expect(answered.every((l) => l.contains(' · ')), isTrue);
  });

  testWidgets('capital practice names capitals', (tester) async {
    await pumpPractice(tester, PracticeMode.capital);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.text('What is its capital?'), findsOneWidget);
    final labels = [
      for (final b in tester.widgetList<OptionButton>(
        find.byType(OptionButton),
      ))
        b.label,
    ];
    final capitals = {for (final c in catalog.countries) c.capital.en};
    expect(labels.every(capitals.contains), isTrue);
    await answerFirst(tester);
    expect(find.textContaining(RegExp(r'^(Correct!|Wrong\.)')), findsOneWidget);
  });

  testWidgets('leaving a round asks for confirmation', (tester) async {
    await pumpPractice(tester, PracticeMode.flag);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Leave this round?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 10'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(find.text('Start'), findsOneWidget);
  });

  testWidgets('filters are remembered per mode', (tester) async {
    await pumpPractice(tester, PracticeMode.flag);
    await tester.tap(find.widgetWithText(FilterChip, 'South America'));
    await tester.pump();
    await tester.tap(find.text('Easy'));
    await tester.pumpAndSettle();
    final prefs = container.read(sharedPreferencesProvider);
    expect(
      prefs.getString('practiceFilter.flag'),
      'c=south_america;d=easy;s=1',
    );
    expect(prefs.getString('practiceFilter.map'), isNull);
    final shortened = find.textContaining('The round will have only');
    expect(shortened, findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(shortened, findsOneWidget);
  });
}
