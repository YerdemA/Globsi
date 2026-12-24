import 'package:globsi/app/theme.dart';
import 'package:globsi/core/data/province.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/core/sound/sound_effects.dart';
import 'package:globsi/core/ui/fill_or_scroll.dart';
import 'package:globsi/core/ui/split_layout.dart';
import 'package:globsi/features/practice/option_button.dart';
import 'package:globsi/features/practice/question_keys.dart';
import 'package:globsi/features/practice/round_widgets.dart';
import 'package:globsi/features/turkey/engine/exam_round.dart';
import 'package:globsi/features/turkey/turkey_map.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// One exam-prep question over the map of Turkey: four options, or a
/// province to tap and confirm. The picked province is not named before
/// answering. Province names appear on the map once answered. No ads (§8).
class ExamQuestionView extends StatefulWidget {
  const new({
    required this.round,
    required this.geometry,
    required this.provinces,
    required this.onAnswer,
    required this.onContinue,
    super.key,
  });

  final ExamRound round;
  final GlobeGeometry geometry;
  final List<Province> provinces;
  final ValueChanged<ExamAnswer> onAnswer;
  final VoidCallback onContinue;

  @override
  State<ExamQuestionView> createState() => _ExamQuestionViewState();
}

class _ExamQuestionViewState extends State<ExamQuestionView> {
  String? _picked;

  @override
  void didUpdateWidget(ExamQuestionView old) {
    super.didUpdateWidget(old);
    if (old.round.index != widget.round.index) {
      _picked = null;
    }
  }

  void _onTap(String? id) {
    final round = widget.round;
    if (round.isAnswered || !round.current.isFind || id == null) return;
    playSfx(context, Sfx.tap);
    setState(() => _picked = id);
  }

  void _confirm() => widget.onAnswer((option: null, province: _picked));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final round = widget.round;
    final question = round.current;
    final answer = round.currentAnswer;
    final answered = answer != null;
    final correct = answered && round.isCorrect(round.index);

    final header = <Widget>[
      RoundHeader(
        index: round.index,
        length: round.length,
        results: round.results,
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Text(
          question.prompt.resolve(language),
          style: theme.textTheme.titleLarge,
        ),
      ),
    ];

    final map = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        child: TurkeyMap(
          geometry: widget.geometry,
          provinces: widget.provinces,
          view: round.index,
          // A single asked province gets the main highlight color.
          selectedId: question.isFind
              ? (answer?.province ?? _picked)
              : question.highlight.length == 1
              ? question.highlight.single
              : null,
          relatedIds: answered
              ? {...question.highlight, ...question.reveal}
              : question.highlight,
          marker: question.marker != null && (answered || !question.isFind)
              ? question.marker
              : null,
          showLabels: answered,
          onProvinceTap: question.isFind ? _onTap : null,
        ),
      ),
    );

    final footer = SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            if (!question.isFind)
              for (final (i, option) in question.options.indexed)
                OptionButton(
                  index: i,
                  label: option.resolve(language),
                  feedback: !answered
                      ? OptionFeedback.none
                      : i == question.answerIndex
                      ? OptionFeedback.correct
                      : i == answer.option
                      ? OptionFeedback.wrong
                      : OptionFeedback.dimmed,
                  onPressed: answered
                      ? null
                      : () => widget.onAnswer((option: i, province: null)),
                )
            else if (!answered) ...[
              Text(
                _picked == null ? l10n.examFindHint : l10n.examPicked,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall,
              ),
              MainButton(
                onPressed: _picked == null ? null : _confirm,
                label: l10n.neighborConfirm,
              ),
            ],
            if (answered) ...[
              AnswerFeedback(
                correct: correct,
                text: correct
                    ? l10n.answerCorrect
                    : l10n.examAnswerWas(question.answer.resolve(language)),
              ),
              MainButton(
                onPressed: widget.onContinue,
                label: round.index == round.length - 1
                    ? l10n.seeResults
                    : l10n.continueButton,
              ),
            ],
          ],
        ),
      ),
    );

    return QuestionKeys(
      options: [
        if (!question.isFind && !answered)
          for (var i = 0; i < question.options.length; i++)
            () => widget.onAnswer((option: i, province: null)),
      ],
      onEnter: answered
          ? widget.onContinue
          : question.isFind && _picked != null
          ? _confirm
          : null,
      child: LayoutBuilder(
        builder: (context, constraints) => SplitLayout.isWide(constraints)
            ? SplitLayout.row(
                constraints,
                picture: map,
                side: [...header, footer],
              )
            // Large text or a short screen: the page scrolls and the map
            // keeps a fixed height.
            : FillOrScroll(
                minHeight: 720,
                builder: (context, scrolls, mapHeight) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...header,
                    if (scrolls)
                      SizedBox(height: mapHeight, child: map)
                    else
                      Expanded(child: map),
                    footer,
                  ],
                ),
              ),
      ),
    );
  }
}
