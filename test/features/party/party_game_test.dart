import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:globsi/features/party/engine/party_game.dart';

void main() {
  PartyGame start({int players = 5, int seed = 1, int questions = 40}) =>
      PartyGame.start(
        playerCount: players,
        countryIds: const ['TR', 'FR', 'BR'],
        questionCount: questions,
        random: Random(seed),
      );

  /// Reveals every role and plays [n] questions without eliminating.
  PartyGame playQuestions(PartyGame start, int n) {
    var g = start;
    while (g.phase == PartyPhase.reveal) {
      g = g.nextReveal();
    }
    for (var i = 0; i < n; i++) {
      g = g.finishQuestion();
      if (g.phase == PartyPhase.elimination) g = g.pass();
    }
    return g;
  }

  test('exactly one agent; everyone sees a role in turn', () {
    for (var seed = 0; seed < 50; seed++) {
      final g = start(seed: seed);
      final agents = [
        for (var p = 0; p < g.playerCount; p++)
          if (g.roleOf(p) == PartyRole.agent) p,
      ];
      expect(agents, hasLength(1));
      expect(['TR', 'FR', 'BR'], contains(g.countryId));
    }
    var g = start(players: 3);
    expect(g.phase, PartyPhase.reveal);
    expect(g.revealIndex, 0);
    g = g.nextReveal();
    expect(g.revealIndex, 1);
    g = g.nextReveal();
    expect(g.isLastReveal, isTrue);
    g = g.nextReveal();
    expect(g.phase, PartyPhase.question);
    expect(g.questionNumber, 1);
  });

  test('the agent is spread over all players', () {
    final seen = {for (var s = 0; s < 200; s++) start(seed: s).agent};
    expect(seen, {0, 1, 2, 3, 4});
  });

  test('eliminations start after the third question', () {
    var g = playQuestions(start(), 0);
    g = g.finishQuestion();
    expect(g.phase, PartyPhase.question);
    g = g.finishQuestion();
    expect(g.questionNumber, 3);
    g = g.finishQuestion();
    expect(g.phase, PartyPhase.elimination);
    g = g.pass();
    expect(g.phase, PartyPhase.question);
    expect(g.questionNumber, 4);
    // From now on, after every question.
    expect(g.finishQuestion().phase, PartyPhase.elimination);
  });

  test('questions do not repeat until the pool is used up', () {
    var g = playQuestions(start(questions: 10), 0);
    final asked = <int>[];
    for (var i = 0; i < 10; i++) {
      asked.add(g.currentQuestion);
      g = g.finishQuestion();
      if (g.phase == PartyPhase.elimination) g = g.pass();
    }
    expect(asked.toSet(), hasLength(10));
    // Passing forever never runs out of questions.
    expect(g.currentQuestion, asked.first);
  });

  test('voting out an officer continues the game', () {
    var g = playQuestions(start(), 2).finishQuestion();
    final officer = g.remaining.firstWhere((p) => p != g.agent);
    g = g.eliminate(officer);
    expect(g.phase, PartyPhase.question);
    expect(g.lastEliminated, officer);
    expect(g.remaining, isNot(contains(officer)));
    expect(() => g.eliminate(officer), throwsStateError);
  });

  test('the agent wins when one officer is left', () {
    // 3 players: one wrong vote leaves the agent and one officer.
    var g = playQuestions(start(players: 3), 2).finishQuestion();
    g = g.eliminate(g.remaining.firstWhere((p) => p != g.agent));
    expect(g.phase, PartyPhase.finished);
    expect(g.winner, PartyWinner.agent);

    // 4 players: two wrong votes.
    g = playQuestions(start(players: 4), 2).finishQuestion();
    g = g.eliminate(g.remaining.firstWhere((p) => p != g.agent));
    expect(g.phase, PartyPhase.question);
    g = g.finishQuestion();
    g = g.eliminate(g.remaining.firstWhere((p) => p != g.agent));
    expect(g.winner, PartyWinner.agent);
  });

  test('a caught agent wins only with the right country', () {
    var g = playQuestions(start(), 2).finishQuestion();
    g = g.eliminate(g.agent);
    expect(g.phase, PartyPhase.agentGuess);
    final right = g.guess(g.countryId);
    expect(right.winner, PartyWinner.agent);
    final wrong = g.guess(g.countryId == 'TR' ? 'FR' : 'TR');
    expect(wrong.winner, PartyWinner.officers);
    expect(wrong.phase, PartyPhase.finished);
  });

  test('actions out of turn are refused', () {
    final g = start();
    expect(g.finishQuestion, throwsStateError);
    expect(g.pass, throwsStateError);
    expect(() => g.guess('TR'), throwsStateError);
    expect(
      () => PartyGame.start(
        playerCount: 2,
        countryIds: const ['TR'],
        questionCount: 1,
        random: Random(),
      ),
      throwsRangeError,
    );
  });
}
