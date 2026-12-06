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
import 'package:globsi/core/stats/stats_service.dart';
import 'package:globsi/features/globe/globe_providers.dart';
import 'package:globsi/features/practice/map_prompt.dart';
import 'package:globsi/features/practice/neighbor_practice_screen.dart';
import 'package:globsi/features/practice/neighbor_question_view.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late CountryCatalog catalog;
  late GlobeGeometry geometry;
  late ProviderContainer container;

  setUpAll(() async {
    final repository = CountryRepository(rootBundle);
    catalog = await repository.loadCatalog();
    geometry = GlobeGeometry(await repository.loadGeo());
  });

  Future<void> pumpScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        countryCatalogProvider.overrideWith((ref) => catalog),
        globeGeometryProvider.overrideWith((ref) => geometry),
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
          home: NeighborPracticeScreen(random: Random(5)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapChip(WidgetTester tester, String name) async {
    final chip = find.widgetWithText(FilterChip, name);
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();
  }

  testWidgets('a perfect round picks exactly the neighbours', (tester) async {
    await pumpScreen(tester);
    // No "similar options" switch in this mode.
    expect(find.text('Similar choices'), findsNothing);
    expect(find.textContaining('Island countries'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 10'), findsOneWidget);

    for (var i = 0; i < 10; i++) {
      final view = tester.widget<NeighborQuestionView>(
        find.byType(NeighborQuestionView),
      );
      final question = view.state.current;
      // Confirm needs at least one pick.
      final confirm = find.widgetWithText(FilledButton, 'Confirm');
      expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
      for (final id in question.country.neighbors) {
        await tapChip(tester, catalog[id]!.name.en);
      }
      await tester.tap(confirm);
      await tester.pumpAndSettle();
      final n = question.country.neighbors.length;
      expect(find.text('Found $n of $n neighbours, 0 wrong'), findsOneWidget);
      expect(find.text('Accuracy: 100%'), findsOneWidget);
      await tester.tap(find.text(i == 9 ? 'See results' : 'Continue'));
      await tester.pumpAndSettle();
    }

    expect(find.text('10 / 10'), findsOneWidget);
    expect(find.text('Average accuracy: 100%'), findsOneWidget);
    final stats = container.read(statsProvider);
    expect(stats.totals(mode: 'neighbors').correct, 10);
  });

  testWidgets('a wrong pick and a missed neighbour are shown', (tester) async {
    await pumpScreen(tester);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();

    final question = tester
        .widget<NeighborQuestionView>(find.byType(NeighborQuestionView))
        .state
        .current;
    final wrong = question.options.firstWhere(
      (o) => !question.country.neighbors.contains(o.id),
    );
    await tapChip(tester, wrong.name.en);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    final n = question.country.neighbors.length;
    expect(find.text('Found 0 of $n neighbours, 1 wrong'), findsOneWidget);
    expect(find.text('Accuracy: 0%'), findsOneWidget);
    expect(find.byIcon(Icons.cancel), findsWidgets);
    expect(find.byIcon(Icons.error_outline), findsWidgets);
    expect(find.text('Missed'), findsOneWidget);
    // The answer is shown on a small map.
    expect(find.byType(MapPrompt), findsOneWidget);
  });
}
