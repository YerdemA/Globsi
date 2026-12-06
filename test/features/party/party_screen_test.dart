import 'dart:convert';
import 'dart:math';

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:globsi/core/data/country.dart';
import 'package:globsi/core/data/country_repository.dart';
import 'package:globsi/features/party/party_questions.dart';
import 'package:globsi/features/party/party_screen.dart';
import 'package:globsi/features/party/party_views.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late CountryCatalog catalog;
  late List<LocalizedText> questions;

  setUpAll(() async {
    catalog = await CountryRepository(rootBundle).loadCatalog();
    questions = [
      for (final q in (jsonDecode(
        await rootBundle.loadString(partyQuestionsAsset),
      ) as List<Object?>))
        LocalizedText.fromJson(q! as Map<String, Object?>),
    ];
  });

  Future<void> pumpScreen(WidgetTester tester, {int seed = 3}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          countryCatalogProvider.overrideWith((ref) => catalog),
          partyQuestionsProvider.overrideWith((ref) => questions),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: PartyScreen(random: Random(seed), countdownSeconds: 2),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Plays from the player count screen to the first question with
  /// [players] players; returns the agent's player number (1-based) and the
  /// officers' country name.
  Future<(int, String)> revealRoles(WidgetTester tester, int players) async {
    final minus = find.byTooltip('Fewer');
    final plus = find.byTooltip('More');
    while (int.parse(_text(tester, find.textContaining(RegExp(r'^\d+$')))) >
        players) {
      await tester.tap(minus);
      await tester.pump();
    }
    while (int.parse(_text(tester, find.textContaining(RegExp(r'^\d+$')))) <
        players) {
      await tester.tap(plus);
      await tester.pump();
    }
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Hold the phone'), findsOneWidget);
    await tester.tap(find.text('Start'));
    await tester.pump();

    int? agent;
    String? country;
    for (var p = 1; p <= players; p++) {
      expect(find.text('Player $p'), findsOneWidget);
      final view = tester.widget<PartyRoleView>(find.byType(PartyRoleView));
      if (find.text('You are the agent').evaluate().isNotEmpty) {
        agent = p;
        // The agent never sees the country.
        expect(find.text(view.country.name.en), findsNothing);
      } else {
        expect(find.text('You are an officer'), findsOneWidget);
        country = view.country.name.en;
        expect(find.text(country), findsOneWidget);
      }
      final button = p == players ? 'Start the game' : 'Next';
      // Locked for a moment against double taps.
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, button))
            .onPressed,
        isNull,
      );
      await tester.pump(const Duration(milliseconds: 800));
      await tester.tap(find.text(button));
      await tester.pump();
      if (p < players) {
        // Passing the phone: nothing secret on screen.
        expect(find.text('Pass the phone to the next player'), findsOneWidget);
        expect(find.byType(PartyRoleView), findsNothing);
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        await tester.pump();
      }
    }
    expect(find.text('Question 1'), findsOneWidget);
    return (agent!, country!);
  }

  Future<void> answerQuestions(WidgetTester tester, int n) async {
    for (var i = 0; i < n; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('officers catch the agent, who then guesses wrong', (
    tester,
  ) async {
    await pumpScreen(tester);
    final (agent, country) = await revealRoles(tester, 4);
    await answerQuestions(tester, 3);
    expect(find.text('Time to vote'), findsOneWidget);

    // A pass (or a tie) goes on to the next question.
    await tester.tap(find.text('Pass / tie'));
    await tester.pumpAndSettle();
    expect(find.text('Question 4'), findsOneWidget);
    await answerQuestions(tester, 1);

    await tester.tap(find.text('Player $agent'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vote out'));
    await tester.pumpAndSettle();
    expect(find.text('Player $agent was the agent!'), findsOneWidget);

    await tester.tap(find.text('Pick the country'));
    await tester.pumpAndSettle();
    final wrong = country == 'France' ? 'Germany' : 'France';
    await tester.enterText(find.byType(TextField), wrong);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, wrong));
    await tester.pumpAndSettle();

    expect(find.text('The officers win!'), findsOneWidget);
    expect(find.text("The agent's guess: $wrong"), findsOneWidget);
    expect(find.text('The agent: Player $agent'), findsOneWidget);
    expect(find.text(country), findsOneWidget);
  });

  testWidgets('with three players one wrong vote lets the agent win', (
    tester,
  ) async {
    await pumpScreen(tester, seed: 8);
    final (agent, _) = await revealRoles(tester, 3);
    await answerQuestions(tester, 3);
    final officer = agent == 1 ? 2 : 1;
    await tester.tap(find.text('Player $officer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vote out'));
    await tester.pumpAndSettle();
    expect(find.text('The agent wins!'), findsOneWidget);
    expect(find.text('Only one officer is left.'), findsOneWidget);
  });

  testWidgets('leaving a game asks first', (tester) async {
    await pumpScreen(tester);
    await revealRoles(tester, 3);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    await navigator.maybePop();
    await tester.pumpAndSettle();
    expect(find.text('Leave the game?'), findsOneWidget);
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(find.text('How many players?'), findsOneWidget);
  });
}

String _text(WidgetTester tester, Finder finder) =>
    tester.widget<Text>(finder.first).data!;
