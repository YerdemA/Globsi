import 'dart:math';

/// Stages of a party game.
enum PartyPhase {
  /// Players see their roles one by one ([PartyGame.revealIndex]).
  reveal,

  /// A question is on screen for everyone to answer.
  question,

  /// The group votes someone out (or passes).
  elimination,

  /// The agent was voted out and guesses the country.
  agentGuess,

  /// [PartyGame.winner] is set.
  finished,
}

enum PartyRole { officer, agent }

enum PartyWinner { officers, agent }

/// One game of the agent / officers party mode (CLAUDE.md, ROADMAP stage 10).
///
/// Players are numbered from 0. One random player is the agent; the others
/// are officers and know [countryId]. After [firstEliminationAfter]
/// questions, every question is followed by an elimination. The officers
/// win when they vote the agent out and it then fails to guess the country;
/// the agent wins with a right guess or when only one officer is left.
///
/// Immutable: every action returns a new state.
class PartyGame {
  const new _({
    required this.playerCount,
    required this.agent,
    required this.countryId,
    required this.questionOrder,
    required this.phase,
    required this.revealIndex,
    required this.questionNumber,
    required this.eliminated,
    required this.lastEliminated,
    required this.winner,
    required this.agentGuessId,
  });

  /// A new game: picks the agent, the country (from [countryIds]) and the
  /// question order (indexes into a pool of [questionCount]).
  factory start({
    required int playerCount,
    required List<String> countryIds,
    required int questionCount,
    required Random random,
  }) {
    if (playerCount < minPlayers || playerCount > maxPlayers) {
      throw RangeError.range(playerCount, minPlayers, maxPlayers);
    }
    if (countryIds.isEmpty) {
      throw ArgumentError.value(countryIds, 'countryIds', 'must not be empty');
    }
    if (questionCount < 1) {
      throw ArgumentError.value(questionCount, 'questionCount');
    }
    return PartyGame._(
      playerCount: playerCount,
      agent: random.nextInt(playerCount),
      countryId: countryIds[random.nextInt(countryIds.length)],
      questionOrder: List.unmodifiable(
        List.generate(questionCount, (i) => i)..shuffle(random),
      ),
      phase: PartyPhase.reveal,
      revealIndex: 0,
      questionNumber: 0,
      eliminated: const {},
      lastEliminated: null,
      winner: null,
      agentGuessId: null,
    );
  }

  static const int minPlayers = 3;
  static const int maxPlayers = 12;

  /// Eliminations start after this many questions.
  static const int firstEliminationAfter = 3;

  final int playerCount;

  /// The agent's player number.
  final int agent;
  final String countryId;

  /// Order in which pool questions are asked; repeats once used up.
  final List<int> questionOrder;
  final PartyPhase phase;

  /// Player currently seeing their role (during [PartyPhase.reveal]).
  final int revealIndex;

  /// Questions asked so far, counting the one on screen (1-based once
  /// playing).
  final int questionNumber;
  final Set<int> eliminated;

  /// The player voted out in the last elimination, if any.
  final int? lastEliminated;
  final PartyWinner? winner;

  /// The agent's guess, once made.
  final String? agentGuessId;

  PartyRole roleOf(int player) =>
      player == agent ? PartyRole.agent : PartyRole.officer;

  bool get isLastReveal => revealIndex == playerCount - 1;

  /// Pool index of the question on screen.
  int get currentQuestion =>
      questionOrder[(questionNumber - 1) % questionOrder.length];

  /// Players still in the game, in order.
  List<int> get remaining => [
    for (var p = 0; p < playerCount; p++)
      if (!eliminated.contains(p)) p,
  ];

  int get officersLeft => remaining.where((p) => p != agent).length;

  /// Whether finishing the current question leads to an elimination.
  bool get eliminationAfterQuestion => questionNumber >= firstEliminationAfter;

  /// Shows the role to the next player, or starts the questions after the
  /// last one.
  PartyGame nextReveal() {
    _expect(PartyPhase.reveal);
    if (!isLastReveal) return _copy(revealIndex: revealIndex + 1);
    return _copy(phase: PartyPhase.question, questionNumber: 1);
  }

  /// Everyone has answered: an elimination follows from the third question
  /// on, otherwise the next question.
  PartyGame finishQuestion() {
    _expect(PartyPhase.question);
    if (eliminationAfterQuestion) {
      return _copy(phase: PartyPhase.elimination, lastEliminated: null);
    }
    return _copy(questionNumber: questionNumber + 1);
  }

  /// Votes [player] out. An officer leaves the game (the agent wins when
  /// one officer is left); the agent gets to guess the country.
  PartyGame eliminate(int player) {
    _expect(PartyPhase.elimination);
    if (!remaining.contains(player)) {
      throw ArgumentError.value(player, 'player', 'not in the game');
    }
    if (player == agent) {
      return _copy(phase: PartyPhase.agentGuess, lastEliminated: player);
    }
    final next = _copy(
      eliminated: Set.unmodifiable({...eliminated, player}),
      lastEliminated: player,
    );
    if (next.officersLeft <= 1) {
      return next._copy(phase: PartyPhase.finished, winner: PartyWinner.agent);
    }
    return next._copy(
      phase: PartyPhase.question,
      questionNumber: questionNumber + 1,
    );
  }

  /// Nobody is voted out (a pass or a tied vote): next question.
  PartyGame pass() {
    _expect(PartyPhase.elimination);
    return _copy(
      phase: PartyPhase.question,
      questionNumber: questionNumber + 1,
      lastEliminated: null,
    );
  }

  /// The caught agent's last chance.
  PartyGame guess(String id) {
    _expect(PartyPhase.agentGuess);
    return _copy(
      phase: PartyPhase.finished,
      agentGuessId: id,
      winner: id == countryId ? PartyWinner.agent : PartyWinner.officers,
    );
  }

  void _expect(PartyPhase expected) {
    if (phase != expected) {
      throw StateError('Expected $expected, but the game is in $phase');
    }
  }

  PartyGame _copy({
    PartyPhase? phase,
    int? revealIndex,
    int? questionNumber,
    Set<int>? eliminated,
    Object? lastEliminated = _keep,
    PartyWinner? winner,
    String? agentGuessId,
  }) => PartyGame._(
    playerCount: playerCount,
    agent: agent,
    countryId: countryId,
    questionOrder: questionOrder,
    phase: phase ?? this.phase,
    revealIndex: revealIndex ?? this.revealIndex,
    questionNumber: questionNumber ?? this.questionNumber,
    eliminated: eliminated ?? this.eliminated,
    lastEliminated: identical(lastEliminated, _keep)
        ? this.lastEliminated
        : lastEliminated as int?,
    winner: winner ?? this.winner,
    agentGuessId: agentGuessId ?? this.agentGuessId,
  );

  static const Object _keep = Object();
}
