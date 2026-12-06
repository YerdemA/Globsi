import 'dart:async';

import 'package:globsi/core/data/country.dart';
import 'package:globsi/core/ui/flag_image.dart';
import 'package:globsi/core/ui/readable_width.dart';
import 'package:globsi/features/party/engine/party_game.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Page layout shared by the team mode screens: scrolling content and a
/// button row at the bottom (main action on the right).
class _PartyPage extends StatelessWidget {
  const new({required this.children, this.actions = const []});

  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => ReadableWidth(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            children: children,
          ),
        ),
        if (actions.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: 8,
              // A single main action sits on the right; several share the row.
              children: actions.length == 1
                  ? actions
                  : [for (final a in actions) Expanded(child: a)],
            ),
          ),
      ],
    ),
  );
}

ButtonStyle _bigButton() =>
    FilledButton.styleFrom(minimumSize: const Size(160, 56));

class PartySetupView extends StatelessWidget {
  const new({
    required this.players,
    required this.includeHard,
    required this.onPlayersChanged,
    required this.onIncludeHardChanged,
    required this.onContinue,
    super.key,
  });

  final int players;
  final bool includeHard;
  final ValueChanged<int> onPlayersChanged;
  final ValueChanged<bool> onIncludeHardChanged;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return _PartyPage(
      actions: [
        FilledButton(
          style: _bigButton(),
          onPressed: onContinue,
          child: Text(l10n.continueButton),
        ),
      ],
      children: [
        Text(
          l10n.partyPlayersQuestion,
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 24,
          children: [
            IconButton.filledTonal(
              iconSize: 32,
              tooltip: l10n.partyDecrease,
              icon: const Icon(Icons.remove),
              onPressed: players > PartyGame.minPlayers
                  ? () => onPlayersChanged(players - 1)
                  : null,
            ),
            SizedBox(
              width: 72,
              child: Text(
                '$players',
                style: theme.textTheme.displayMedium,
                textAlign: TextAlign.center,
              ),
            ),
            IconButton.filledTonal(
              iconSize: 32,
              tooltip: l10n.partyIncrease,
              icon: const Icon(Icons.add),
              onPressed: players < PartyGame.maxPlayers
                  ? () => onPlayersChanged(players + 1)
                  : null,
            ),
          ],
        ),
        Text(
          l10n.partyPlayersRange(PartyGame.minPlayers, PartyGame.maxPlayers),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        if (players == PartyGame.minPlayers)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.partyThreePlayersNote,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.tertiary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(height: 16),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.partyIncludeHard),
          value: includeHard,
          onChanged: onIncludeHardChanged,
        ),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(l10n.partyHowTo),
          childrenPadding: const EdgeInsets.only(bottom: 8),
          children: [
            for (final line in l10n.partyRules.split('\n'))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(line, style: theme.textTheme.bodyMedium),
              ),
          ],
        ),
      ],
    );
  }
}

class PartyIntroView extends StatelessWidget {
  const new({required this.onStart, super.key});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return _PartyPage(
      actions: [
        FilledButton(
          style: _bigButton(),
          onPressed: onStart,
          child: Text(l10n.practiceStart),
        ),
      ],
      children: [
        const SizedBox(height: 32),
        Icon(Icons.visibility_off_outlined, size: 72, color: theme.hintColor),
        const SizedBox(height: 24),
        Text(
          l10n.partyIntro,
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// One player's role. The Next button wakes up after a moment, so a double
/// tap cannot skip the next player's screen.
class PartyRoleView extends StatefulWidget {
  const new({
    required this.player,
    required this.role,
    required this.country,
    required this.isLast,
    required this.onNext,
    super.key,
  });

  final int player;
  final PartyRole role;
  final Country country;
  final bool isLast;
  final VoidCallback onNext;

  @override
  State<PartyRoleView> createState() => _PartyRoleViewState();
}

class _PartyRoleViewState extends State<PartyRoleView> {
  static const _lock = Duration(milliseconds: 700);
  bool _ready = false;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_lock, () {
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final agent = widget.role == PartyRole.agent;
    return _PartyPage(
      actions: [
        FilledButton(
          style: _bigButton(),
          onPressed: _ready ? widget.onNext : null,
          child: Text(widget.isLast ? l10n.partyStartGame : l10n.next),
        ),
      ],
      children: [
        Text(
          l10n.partyPlayer(widget.player),
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          agent ? l10n.partyRoleAgent : l10n.partyRoleOfficer,
          style: theme.textTheme.headlineMedium?.copyWith(
            color: agent ? theme.colorScheme.error : theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        if (agent)
          Icon(Icons.help_outline, size: 120, color: theme.colorScheme.error)
        else ...[
          Center(
            child: FlagImage(country: widget.country, width: 240, height: 180),
          ),
          const SizedBox(height: 12),
          Text(
            widget.country.name.resolve(language),
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: 24),
        Text(
          agent ? l10n.partyRoleAgentHint : l10n.partyRoleOfficerHint,
          style: theme.textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// Shown while the phone is passed on: no country, no role.
class PartyCountdownView extends StatelessWidget {
  const new({required this.seconds, required this.nextPlayer, super.key});

  final int seconds;
  final int nextPlayer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return _PartyPage(
      children: [
        const SizedBox(height: 32),
        Text(
          l10n.partyPassPhone,
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.partyPlayer(nextPlayer),
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        Text(
          '$seconds',
          style: theme.textTheme.displayLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// Covers a role after the app was in the background.
class PartyConcealedView extends StatelessWidget {
  const new({required this.onShow, super.key});

  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return _PartyPage(
      actions: [
        FilledButton(
          style: _bigButton(),
          onPressed: onShow,
          child: Text(l10n.partyShowRole),
        ),
      ],
      children: [
        const SizedBox(height: 32),
        Icon(Icons.visibility_off_outlined, size: 72, color: theme.hintColor),
        const SizedBox(height: 16),
        Text(
          l10n.partyRoleHidden,
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// "1, 2, 4" for 0-based players 0, 1 and 3.
String _playerList(List<int> players) =>
    players.map((p) => '${p + 1}').join(', ');

class PartyQuestionView extends StatelessWidget {
  const new({
    required this.number,
    required this.question,
    required this.remaining,
    required this.onNext,
    super.key,
  });

  final int number;
  final String question;

  /// Players still in the game (0-based).
  final List<int> remaining;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return _PartyPage(
      actions: [
        FilledButton(
          style: _bigButton(),
          onPressed: onNext,
          child: Text(l10n.next),
        ),
      ],
      children: [
        Text(
          l10n.partyQuestionTitle(number),
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        Text(
          question,
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        Text(
          l10n.partyAnswerHint,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.partyRemaining(_playerList(remaining)),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class PartyVoteView extends StatelessWidget {
  const new({
    required this.remaining,
    required this.onEliminate,
    required this.onPass,
    super.key,
  });

  final List<int> remaining;
  final ValueChanged<int> onEliminate;
  final VoidCallback onPass;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return _PartyPage(
      actions: [
        OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: const Size(160, 56)),
          onPressed: onPass,
          child: Text(l10n.partyPass),
        ),
      ],
      children: [
        Text(
          l10n.partyVoteTitle,
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.partyVoteHint,
          style: theme.textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final p in remaining)
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(140, 56),
                ),
                icon: const Icon(Icons.person_outline),
                label: Text(l10n.partyPlayer(p + 1)),
                onPressed: () => onEliminate(p),
              ),
          ],
        ),
      ],
    );
  }
}

class PartyAgentGuessView extends StatelessWidget {
  const new({required this.agentPlayer, required this.onGuess, super.key});

  final int agentPlayer;
  final VoidCallback onGuess;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return _PartyPage(
      actions: [
        FilledButton.icon(
          style: _bigButton(),
          icon: const Icon(Icons.search),
          label: Text(l10n.partyGuessButton),
          onPressed: onGuess,
        ),
      ],
      children: [
        const SizedBox(height: 24),
        Text(
          l10n.partyWasAgent(l10n.partyPlayer(agentPlayer)),
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.error,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.partyAgentGuessHint,
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class PartyResultView extends StatelessWidget {
  const new({
    required this.game,
    required this.country,
    required this.guess,
    required this.onPlayAgain,
    required this.onMainMenu,
    super.key,
  });

  final PartyGame game;
  final Country country;

  /// The caught agent's guess, if any.
  final Country? guess;
  final VoidCallback onPlayAgain;
  final VoidCallback onMainMenu;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final agentWon = game.winner == PartyWinner.agent;
    final lastOut = game.lastEliminated;
    return _PartyPage(
      actions: [
        OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56)),
          onPressed: onMainMenu,
          child: Text(l10n.mainMenu),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 56)),
          icon: const Icon(Icons.replay),
          label: Text(l10n.playAgain),
          onPressed: onPlayAgain,
        ),
      ],
      children: [
        Icon(
          agentWon ? Icons.help_outline : Icons.emoji_events,
          size: 72,
          color: agentWon
              ? theme.colorScheme.error
              : theme.colorScheme.tertiary,
        ),
        const SizedBox(height: 8),
        Text(
          agentWon ? l10n.partyAgentWins : l10n.partyOfficersWin,
          style: theme.textTheme.headlineMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        if (guess == null && lastOut != null) ...[
          Text(
            l10n.partyWasOfficer(l10n.partyPlayer(lastOut + 1)),
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          Text(
            l10n.partyOneOfficerLeft,
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
        ],
        if (guess case final guess?)
          Text(
            l10n.partyAgentGuessed(guess.name.resolve(language)),
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
        const SizedBox(height: 16),
        Text(
          l10n.partyAgentWas(l10n.partyPlayer(game.agent + 1)),
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        Text(
          l10n.partyCountryWas,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Center(child: FlagImage(country: country, width: 160, height: 120)),
        const SizedBox(height: 8),
        Text(
          country.name.resolve(language),
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
