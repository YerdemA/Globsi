import 'package:globsi/core/data/country.dart';
import 'package:globsi/core/ui/flag_image.dart';
import 'package:globsi/core/ui/readable_width.dart';
import 'package:globsi/features/flags_learn/flag_detail_sheet.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// A country answered wrongly, with a line on what went wrong.
typedef SummaryMistake = ({Country country, String detail});

/// Score and mistakes after a round. Tapping a mistake opens its info card.
class RoundSummaryView extends StatelessWidget {
  const new({
    required this.score,
    required this.total,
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
    final ratio = score / total;

    return ReadableWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 24),
              children: [
                Text(
                  l10n.summaryScore(score, total),
                  style: theme.textTheme.displayMedium,
                  textAlign: TextAlign.center,
                ),
                Text(
                  ratio >= 0.8
                      ? l10n.summaryGreat
                      : ratio >= 0.5
                      ? l10n.summaryGood
                      : l10n.summaryKeepGoing,
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                if (note case final note?)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      note,
                      style: theme.textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                if (isNewBest)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 8,
                      children: [
                        Icon(
                          Icons.emoji_events,
                          color: theme.colorScheme.tertiary,
                        ),
                        Text(
                          l10n.summaryNewBest,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.tertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                for (final badge in newBadges)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 8,
                      children: [
                        Icon(
                          Icons.military_tech,
                          color: theme.colorScheme.tertiary,
                        ),
                        Flexible(
                          child: Text(
                            l10n.badgeNew(badge),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.tertiary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    mistakes.isEmpty
                        ? l10n.summaryNoMistakes
                        : l10n.summaryMistakes,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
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
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                      icon: const Icon(Icons.replay),
                      label: Text(l10n.playAgain),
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
