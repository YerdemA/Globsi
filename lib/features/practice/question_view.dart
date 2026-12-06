import 'package:globsi/core/data/country.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/core/ui/fill_or_scroll.dart';
import 'package:globsi/core/ui/flag_image.dart';
import 'package:globsi/core/ui/split_layout.dart';
import 'package:globsi/features/practice/engine/practice_filter.dart';
import 'package:globsi/features/practice/engine/question_generator.dart';
import 'package:globsi/features/practice/engine/round_state.dart';
import 'package:globsi/features/practice/map_prompt.dart';
import 'package:globsi/features/practice/option_button.dart';
import 'package:globsi/features/practice/question_keys.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// One question: the prompt (highlighted country or flag), four options,
/// feedback after answering and a Continue button. No ads here (§8).
class QuestionView extends StatelessWidget {
  const new({
    required this.mode,
    required this.state,
    required this.onAnswer,
    required this.onContinue,
    this.geometry,
    super.key,
  });

  final PracticeMode mode;
  final RoundState state;

  /// Needed for [PracticeMode.map].
  final GlobeGeometry? geometry;
  final ValueChanged<String> onAnswer;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final question = state.current;
    final answer = question.answer;
    final choice = state.currentChoice;

    // Footballers get their country once answered.
    String answeredLabel(Question question, Country option) {
      final label = optionLabel(mode, question, option, language);
      return mode == PracticeMode.football && choice != null
          ? '$label · ${option.name.resolve(language)}'
          : label;
    }

    OptionFeedback feedbackFor(String id) {
      if (choice == null) return OptionFeedback.none;
      if (id == answer.id) return OptionFeedback.correct;
      if (id == choice.id) return OptionFeedback.wrong;
      return OptionFeedback.dimmed;
    }

    final prompt = switch (mode) {
      PracticeMode.map => MapPrompt(geometry: geometry!, country: answer),
      PracticeMode.neighbors || PracticeMode.find => throw StateError(
        '$mode questions have their own view',
      ),
      PracticeMode.flagPick => const SizedBox.shrink(),
      PracticeMode.oddNeighbor => Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              Flexible(
                child: FittedBox(
                  child: FlagImage(
                    country: question.asked,
                    width: 160,
                    height: 120,
                  ),
                ),
              ),
              Text(
                question.asked.name.resolve(language),
                style: theme.textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
      PracticeMode.capital || PracticeMode.football => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              Flexible(
                child: FittedBox(
                  child: FlagImage(country: answer, width: 240, height: 180),
                ),
              ),
              Text(
                answer.name.resolve(language),
                style: theme.textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
      PracticeMode.flag => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          // Shrinks the 4:3 box as a whole on short screens, so the outline
          // keeps hugging the flag.
          child: FittedBox(
            child: FlagImage(
              country: answer,
              width: 320,
              height: 240,
              semanticsLabel: l10n.flagQuestion,
            ),
          ),
        ),
      ),
    };

    final headerParts = <Widget>[
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.questionProgress(state.index + 1, state.length),
                style: theme.textTheme.titleSmall,
              ),
            ),
            Text(
              l10n.scoreLabel(state.score),
              style: theme.textTheme.titleSmall,
            ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: LinearProgressIndicator(
          value: (state.index + (state.isAnswered ? 1 : 0)) / state.length,
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: Text(
          switch (mode) {
            PracticeMode.map => l10n.mapQuestion,
            PracticeMode.capital => l10n.capitalQuestion,
            PracticeMode.flagPick => l10n.flagPickQuestion,
            PracticeMode.oddNeighbor => l10n.oddNeighborQuestion,
            PracticeMode.football => l10n.footballQuestion,
            _ => l10n.flagQuestion,
          },
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
      ),
      if (mode == PracticeMode.flagPick)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Text(
            answer.name.resolve(language),
            style: theme.textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
        ),
    ];
    Widget picture(Widget Function(Widget child, {double factor}) fill) =>
        mode == PracticeMode.flagPick
        ? fill(
            factor: 1.6,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _FlagGrid(
                options: question.options,
                feedbackFor: feedbackFor,
                showNames: choice != null,
                language: language,
                onPressed: choice == null ? onAnswer : null,
              ),
            ),
          )
        : fill(ClipRect(child: prompt));
    final answers = SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            if (mode != PracticeMode.flagPick)
              for (final option in question.options)
                OptionButton(
                  key: ValueKey(option.id),
                  label: answeredLabel(question, option),
                  feedback: feedbackFor(option.id),
                  onPressed: choice == null ? () => onAnswer(option.id) : null,
                ),
            const SizedBox(height: 4),
            if (choice != null) ...[
              Text(
                state.isCurrentCorrect
                    ? l10n.answerCorrect
                    : mode == PracticeMode.flagPick
                    ? l10n.flagPickWrong(choice.name.resolve(language))
                    : l10n.answerWrong(
                        optionLabel(mode, question, answer, language),
                      ),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: state.isCurrentCorrect
                      ? AnswerColors.correct(theme.brightness)
                      : AnswerColors.wrong(theme.colorScheme),
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: onContinue,
                child: Text(
                  state.index == state.length - 1
                      ? l10n.seeResults
                      : l10n.continueButton,
                ),
              ),
            ] else
              // Keeps the layout from jumping when feedback appears.
              const SizedBox(height: 56 + 8 + 24),
          ],
        ),
      ),
    );

    return QuestionKeys(
      options: [
        if (choice == null)
          for (final option in question.options) () => onAnswer(option.id),
      ],
      onEnter: choice == null ? null : onContinue,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Landscape phones, tablets and desktop: picture on the left,
          // question and options on the right.
          if (SplitLayout.isWide(constraints)) {
            return SplitLayout.row(
              constraints,
              picture: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    picture((child, {factor = 1}) => Expanded(child: child)),
                  ],
                ),
              ),
              side: [...headerParts, answers],
            );
          }
          return FillOrScroll(
            builder: (context, scrolls, pictureHeight) {
              Widget fill(Widget child, {double factor = 1}) => scrolls
                  ? SizedBox(height: pictureHeight * factor, child: child)
                  : Expanded(child: child);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [...headerParts, picture(fill), answers],
              );
            },
          );
        },
      ),
    );
  }
}

/// How an option of [question] is written: its own label (a footballer),
/// the capital in capital practice, otherwise the country name.
String optionLabel(
  PracticeMode mode,
  Question question,
  Country country,
  String language,
) =>
    question.optionLabels?[country.id] ??
    (mode == PracticeMode.capital
        ? country.capital.resolve(language)
        : country.name.resolve(language));

/// Four flags to choose from (2 × 2). Options are announced by number so
/// screen readers do not give the answer away; names appear once answered.
class _FlagGrid extends StatelessWidget {
  const new({
    required this.options,
    required this.feedbackFor,
    required this.showNames,
    required this.language,
    required this.onPressed,
  });

  final List<Country> options;
  final OptionFeedback Function(String id) feedbackFor;
  final bool showNames;
  final String language;

  /// `null` once answered.
  final ValueChanged<String>? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    Widget tile(int i) {
      final option = options[i];
      final feedback = feedbackFor(option.id);
      final (Color? accent, IconData? icon) = switch (feedback) {
        OptionFeedback.correct => (
          AnswerColors.correct(theme.brightness),
          Icons.check_circle,
        ),
        OptionFeedback.wrong => (AnswerColors.wrong(scheme), Icons.cancel),
        OptionFeedback.none || OptionFeedback.dimmed => (null, null),
      };
      final onPressed = this.onPressed;
      return Semantics(
        button: true,
        label: showNames
            ? option.name.resolve(language)
            : l10n.flagOption(i + 1),
        // The InkWell's own action is excluded with its semantics.
        onTap: onPressed == null ? null : () => onPressed(option.id),
        excludeSemantics: true,
        child: Material(
          key: ValueKey(option.id),
          color: accent?.withValues(alpha: 0.14) ?? Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: accent ?? scheme.outlineVariant,
              width: accent == null ? 1 : 3,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed == null ? null : () => onPressed(option.id),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                spacing: 4,
                children: [
                  Expanded(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Opacity(
                          opacity: feedback == OptionFeedback.dimmed ? 0.5 : 1,
                          child: FittedBox(
                            child: FlagImage(
                              country: option,
                              width: 160,
                              height: 120,
                            ),
                          ),
                        ),
                        if (icon != null)
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: CircleAvatar(
                              radius: 14,
                              backgroundColor: scheme.surface,
                              child: Icon(icon, color: accent, size: 26),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (showNames)
                    Text(
                      option.name.resolve(language),
                      style: theme.textTheme.labelLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      spacing: 12,
      children: [
        for (final row in [
          [0, 1],
          [2, 3],
        ])
          Expanded(
            child: Row(
              spacing: 12,
              children: [
                for (final i in row)
                  if (i < options.length) Expanded(child: tile(i)),
              ],
            ),
          ),
      ],
    );
  }
}
