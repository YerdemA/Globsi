import 'package:globsi/app/mode_colors.dart';
import 'package:globsi/app/theme.dart';
import 'package:globsi/features/practice/option_button.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Parts shared by every round, whatever is asked: the header over a
/// question, the line after answering and the score on the summary.

/// "Question 3 / 10", the score, and one tick per question.
class RoundHeader extends StatelessWidget {
  const new({
    required this.index,
    required this.length,
    required this.results,
    this.scoreText,
    super.key,
  });

  final int index;
  final int length;

  /// Right or wrong for each question answered so far.
  final List<bool> results;

  /// Defaults to the number of right answers.
  final String? scoreText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.questionProgress(index + 1, length),
                  style: text.titleSmall,
                ),
              ),
              Text(
                scoreText ?? l10n.scoreLabel(results.where((r) => r).length),
                style: text.titleSmall,
              ),
            ],
          ),
          RoundTicks(length: length, results: results, current: index),
        ],
      ),
    );
  }
}

/// One tick per question: filled when right, hollow when wrong (so it does
/// not rely on color), plain when still to come.
class RoundTicks extends StatelessWidget {
  const new({
    required this.length,
    required this.results,
    this.current,
    this.height = 8,
    super.key,
  });

  final int length;
  final List<bool> results;

  /// The question on screen, outlined until it is answered.
  final int? current;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    BoxDecoration look(int i) {
      final radius = BorderRadius.circular(height / 2);
      if (i < results.length) {
        final color = results[i]
            ? AnswerColors.correct(theme.brightness)
            : AnswerColors.wrong(scheme);
        return BoxDecoration(
          borderRadius: radius,
          color: results[i] ? color : null,
          border: Border.all(color: color, width: 2),
        );
      }
      return BoxDecoration(
        borderRadius: radius,
        color: i == current ? scheme.primary : scheme.surfaceContainerHighest,
      );
    }

    return ExcludeSemantics(
      child: Row(
        spacing: 4,
        children: [
          for (var i = 0; i < length; i++)
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: height,
                decoration: look(i),
              ),
            ),
        ],
      ),
    );
  }
}

/// Right / wrong in words, with an icon as well as a color.
class AnswerFeedback extends StatelessWidget {
  const new({required this.correct, required this.text, super.key});

  final bool correct;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = correct
        ? AnswerColors.correct(theme.brightness)
        : AnswerColors.wrong(theme.colorScheme);
    return Semantics(
      liveRegion: true,
      child: Row(
        spacing: 8,
        children: [
          Icon(correct ? Icons.check_circle : Icons.cancel, color: color),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.titleMedium?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// The result of a round: a big score, a verdict and the ticks.
class ScoreHeader extends StatelessWidget {
  const new({
    required this.score,
    required this.total,
    required this.results,
    this.notes = const [],
    super.key,
  });

  final int score;
  final int total;
  final List<bool> results;

  /// Lines under the verdict.
  final List<Widget> notes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final ratio = total == 0 ? 0 : score / total;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 16,
            children: [
              Text(l10n.summaryScore(score, total), style: text.displayLarge),
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  ratio >= 0.8
                      ? l10n.summaryGreat
                      : ratio >= 0.5
                      ? l10n.summaryGood
                      : l10n.summaryKeepGoing,
                  style: text.titleLarge,
                ),
              ),
            ],
          ),
          RoundTicks(length: total, results: results, height: 12),
          ...notes,
        ],
      ),
    );
  }
}

/// The mode's drawing with its question, at the top of a setup page.
class ModeBanner extends StatelessWidget {
  const new({
    required this.text,
    required this.colors,
    required this.art,
    super.key,
  });

  final String text;
  final ModeColors colors;
  final Widget art;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.headlineSmall
        ?.copyWith(color: colors.ink);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      child: ColoredBox(
        color: colors.field,
        child: Stack(
          children: [
            Positioned.fill(child: ExcludeSemantics(child: art)),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 168),
              child: Align(
                alignment: AlignmentDirectional.topStart,
                heightFactor: 1,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 72),
                  child: Text(text, style: style),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The main button of a page, full width at the bottom.
class MainButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.icon,
    super.key,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  static final ButtonStyle _style = FilledButton.styleFrom(
    minimumSize: const Size.fromHeight(56),
  );

  @override
  Widget build(BuildContext context) => icon == null
      ? FilledButton(style: _style, onPressed: onPressed, child: Text(label))
      : FilledButton.icon(
          style: _style,
          onPressed: onPressed,
          icon: Icon(icon),
          label: Text(label),
        );
}
