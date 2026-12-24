import 'package:globsi/app/theme.dart';
import 'package:globsi/core/data/country.dart';
import 'package:globsi/core/ui/flag_image.dart';
import 'package:globsi/core/ui/readable_width.dart';
import 'package:globsi/features/flags_learn/flag_detail_sheet.dart';
import 'package:globsi/features/practice/round_widgets.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// A country answered wrongly, with a line on what went wrong.
typedef SummaryMistake = ({Country country, String detail});

/// Score and mistakes after a round. Tapping a mistake opens its info card.
class RoundSummaryView extends StatelessWidget {
  const new({
    required this.score,
    required this.total,
    required this.results,
    required this.mistakes,
    required this.onMainMenu,
    this.onPlayAgain,
    this.onChangeFilters,
    this.isNewBest = false,
    this.note,
    this.newBadges = const [],
    super.key,
  });

  final int score;
  final int total;

  /// Right or wrong per question.
  final List<bool> results;
  final List<SummaryMistake> mistakes;

  /// Optional line under the verdict (e.g. average accuracy).
  final String? note;

  /// Left out (with [onChangeFilters]) when a round cannot be replayed,
  /// e.g. the daily challenge.
  final VoidCallback? onPlayAgain;
  final VoidCallback? onChangeFilters;
  final VoidCallback onMainMenu;

  /// Beat the previous best score for this mode and filter.
  final bool isNewBest;

  /// Names of badges this round earned.
  final List<String> newBadges;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);

    return ReadableWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                ScoreHeader(
                  score: score,
                  total: total,
                  results: results,
                  notes: [
                    if (note case final note?)
                      Text(note, style: theme.textTheme.titleMedium),
                    if (isNewBest)
                      _Award(
                        icon: Icons.emoji_events,
                        text: l10n.summaryNewBest,
                      ),
                    for (final badge in newBadges)
                      _Award(
                        icon: Icons.military_tech,
                        text: l10n.badgeNew(badge),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    mistakes.isEmpty
                        ? l10n.summaryNoMistakes
                        : l10n.summaryMistakes,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 4),
                for (final m in mistakes)
                  ListTile(
                    leading: FlagImage(
                      country: m.country,
                      width: 48,
                      height: 36,
                    ),
                    title: Text(m.country.name.resolve(language)),
                    subtitle: Text(m.detail),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => showFlagDetail(context, m.country),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  if (onPlayAgain case final onPlayAgain?)
                    MainButton(
                      icon: Icons.replay,
                      label: l10n.playAgain,
                      onPressed: onPlayAgain,
                    ),
                  Row(
                    spacing: 8,
                    children: [
                      if (onChangeFilters case final onChangeFilters?)
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                            onPressed: onChangeFilters,
                            child: Text(l10n.changeFilters),
                          ),
                        ),
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                          onPressed: onMainMenu,
                          child: Text(l10n.mainMenu),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A record or badge won in the round.
class _Award extends StatelessWidget {
  const new({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          spacing: 10,
          children: [
            Icon(icon, color: scheme.onTertiaryContainer),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(color: scheme.onTertiaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
