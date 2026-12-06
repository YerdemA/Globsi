import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/app/router.dart';
import 'package:globsi/core/data/country.dart';
import 'package:globsi/core/data/country_repository.dart';
import 'package:globsi/core/ui/country_search_delegate.dart';
import 'package:globsi/features/party/engine/party_game.dart';
import 'package:globsi/features/party/party_questions.dart';
import 'package:globsi/features/party/party_views.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Team mode: one phone passed around, one hidden agent. No ads (§8).
class PartyScreen extends ConsumerStatefulWidget {
  const new({this.random, this.countdownSeconds = 5, super.key});

  /// Roles, country and question order; injectable for tests.
  final Random? random;

  /// Time to pass the phone between two role screens.
  final int countdownSeconds;

  @override
  ConsumerState<PartyScreen> createState() => _PartyScreenState();
}

enum _Stage { setup, intro, game }

class _PartyScreenState extends ConsumerState<PartyScreen>
    with WidgetsBindingObserver {
  late final Random _random = widget.random ?? Random();
  _Stage _stage = _Stage.setup;
  int _players = 4;
  bool _includeHard = false;
  PartyGame? _game;

  /// Seconds left while the phone is passed on; `null` otherwise.
  int? _countdown;
  Timer? _timer;

  /// The role screen was covered because the app went to the background.
  bool _concealed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Never leave a role on screen when the phone is put away.
    if (state != AppLifecycleState.resumed &&
        _game?.phase == PartyPhase.reveal &&
        !_concealed) {
      setState(() => _concealed = true);
    }
  }

  void _startGame(CountryCatalog catalog, List<LocalizedText> questions) {
    final maxDifficulty = _includeHard ? 3 : 2;
    setState(() {
      _game = PartyGame.start(
        playerCount: _players,
        countryIds: [
          for (final c in catalog.countries)
            if (c.difficulty <= maxDifficulty) c.id,
        ],
        questionCount: questions.length,
        random: _random,
      );
      _stage = _Stage.game;
      _concealed = false;
    });
  }

  /// After a role: the last player starts the game, otherwise the phone is
  /// passed on during a countdown that shows nothing.
  void _afterRole() {
    final game = _game!;
    if (game.isLastReveal) {
      setState(() => _game = game.nextReveal());
      return;
    }
    setState(() => _countdown = widget.countdownSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final left = _countdown! - 1;
      if (left > 0) {
        setState(() => _countdown = left);
      } else {
        timer.cancel();
        setState(() {
          _countdown = null;
          _game = _game!.nextReveal();
        });
      }
    });
  }

  Future<void> _eliminate(int player) async {
    final l10n = AppLocalizations.of(context);
    final name = l10n.partyPlayer(player + 1);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.partyEliminateConfirm(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.partyEliminate),
          ),
        ],
      ),
    );
    if (!(ok ?? false) || !mounted) return;
    final next = _game!.eliminate(player);
    setState(() => _game = next);
    // An officer out and the game goes on: say so before the next question.
    if (next.phase == PartyPhase.question) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.partyWasOfficer(name)),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.continueButton),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _guess(CountryCatalog catalog) async {
    final id = await showSearch<String?>(
      context: context,
      delegate: CountrySearchDelegate(
        countries: catalog.countries,
        l10n: AppLocalizations.of(context),
      ),
    );
    if (id != null && mounted) setState(() => _game = _game!.guess(id));
  }

  void _toSetup() {
    _timer?.cancel();
    setState(() {
      _stage = _Stage.setup;
      _game = null;
      _countdown = null;
    });
  }

  Future<void> _confirmQuit() async {
    final l10n = AppLocalizations.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.partyQuitTitle),
        content: Text(l10n.partyQuitBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.quitRoundConfirm),
          ),
        ],
      ),
    );
    if ((leave ?? false) && mounted) _toSetup();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final catalog = ref.watch(countryCatalogProvider);
    final questions = ref.watch(partyQuestionsProvider);
    final inGame = _stage == _Stage.game && _game?.phase != PartyPhase.finished;

    final Widget body;
    if (catalog.hasError || questions.hasError) {
      body = Center(
        child: FilledButton(
          onPressed: () => ref
            ..invalidate(countryCatalogProvider)
            ..invalidate(partyQuestionsProvider),
          child: Text(l10n.retry),
        ),
      );
    } else if ((catalog.value, questions.value) case (
      final catalog?,
      final questions?,
    )) {
      body = _buildStage(catalog, questions);
    } else {
      body = const Center(child: CircularProgressIndicator());
    }

    return PopScope(
      canPop: !inGame,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmQuit());
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.menuParty)),
        body: SafeArea(top: false, child: body),
      ),
    );
  }

  Widget _buildStage(CountryCatalog catalog, List<LocalizedText> questions) {
    switch (_stage) {
      case _Stage.setup:
        return PartySetupView(
          players: _players,
          includeHard: _includeHard,
          onPlayersChanged: (n) => setState(() => _players = n),
          onIncludeHardChanged: (v) => setState(() => _includeHard = v),
          onContinue: () => setState(() => _stage = _Stage.intro),
        );
      case _Stage.intro:
        return PartyIntroView(onStart: () => _startGame(catalog, questions));
      case _Stage.game:
        return _buildGame(_game!, catalog, questions);
    }
  }

  Widget _buildGame(
    PartyGame game,
    CountryCatalog catalog,
    List<LocalizedText> questions,
  ) {
    final language = Localizations.localeOf(context).languageCode;
    if (_countdown case final seconds?) {
      return PartyCountdownView(
        seconds: seconds,
        nextPlayer: game.revealIndex + 2,
      );
    }
    switch (game.phase) {
      case PartyPhase.reveal:
        if (_concealed) {
          return PartyConcealedView(
            onShow: () => setState(() => _concealed = false),
          );
        }
        return PartyRoleView(
          key: ValueKey(game.revealIndex),
          player: game.revealIndex + 1,
          role: game.roleOf(game.revealIndex),
          country: catalog[game.countryId]!,
          isLast: game.isLastReveal,
          onNext: _afterRole,
        );
      case PartyPhase.question:
        return PartyQuestionView(
          number: game.questionNumber,
          question: questions[game.currentQuestion].resolve(language),
          remaining: game.remaining,
          onNext: () => setState(() => _game = game.finishQuestion()),
        );
      case PartyPhase.elimination:
        return PartyVoteView(
          remaining: game.remaining,
          onEliminate: _eliminate,
          onPass: () => setState(() => _game = game.pass()),
        );
      case PartyPhase.agentGuess:
        return PartyAgentGuessView(
          agentPlayer: game.agent + 1,
          onGuess: () => _guess(catalog),
        );
      case PartyPhase.finished:
        return PartyResultView(
          game: game,
          country: catalog[game.countryId]!,
          guess: game.agentGuessId == null ? null : catalog[game.agentGuessId!],
          onPlayAgain: () => setState(() {
            _game = null;
            _stage = _Stage.intro;
          }),
          onMainMenu: () => context.go(Routes.home),
        );
    }
  }
}
