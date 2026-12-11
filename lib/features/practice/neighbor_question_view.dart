import 'package:globsi/core/data/country.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/core/sound/sound_effects.dart';
import 'package:globsi/core/ui/flag_image.dart';
import 'package:globsi/core/ui/readable_width.dart';
import 'package:globsi/features/practice/engine/neighbor_round.dart';
import 'package:globsi/features/practice/map_prompt.dart';
import 'package:globsi/features/practice/option_button.dart';
import 'package:globsi/features/practice/question_keys.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// One neighbour question: the country, a grid of names to pick from,
/// Confirm, then feedback per name and Continue. No ads here (§8).
class NeighborQuestionView extends StatefulWidget {
  const new({
    required this.state,
    required this.onConfirm,
    required this.onContinue,
    this.geometry,
    this.countryById,
    super.key,
  });

  final NeighborRoundState state;

  /// For the map shown after answering; left out while it loads.
  final GlobeGeometry? geometry;
  final Country? Function(String id)? countryById;
  final ValueChanged<Set<String>> onConfirm;
  final VoidCallback onContinue;

  @override
  State<NeighborQuestionView> createState() => _NeighborQuestionViewState();
}

class _NeighborQuestionViewState extends State<NeighborQuestionView> {
  final _picked = <String>{};

  @override
  void didUpdateWidget(NeighborQuestionView old) {
    super.didUpdateWidget(old);
    if (old.state.index != widget.state.index) _picked.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final state = widget.state;
    final question = state.current;
    final country = question.country;
    final result = state.currentResult;

    return QuestionKeys(
      onEnter: result != null
          ? widget.onContinue
          : _picked.isEmpty
          ? null
          : () => widget.onConfirm({..._picked}),
      child: ReadableWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
                    l10n.neighborPerfectCount(state.perfectCount),
                    style: theme.textTheme.titleSmall,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: LinearProgressIndicator(
                value:
                    (state.index + (state.isAnswered ? 1 : 0)) / state.length,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                spacing: 12,
                children: [
                  FlagImage(country: country, width: 64, height: 48),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          country.name.resolve(language),
                          style: theme.textTheme.titleLarge,
                        ),
                        Text(
                          '${l10n.neighborQuestion} · '
                          '${l10n.neighborCountHint(country.neighbors.length)}',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    if (result != null && widget.geometry != null)
                      SizedBox(
                        height: 200,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: MapPrompt(
                            key: ValueKey(country.id),
                            geometry: widget.geometry!,
                            country: country,
                            related: [
                              for (final id in country.neighbors)
                                ?widget.countryById?.call(id),
                            ],
                          ),
                        ),
                      ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final option in question.options)
                          _NeighborChip(
                            key: ValueKey(option.id),
                            country: option,
                            language: language,
                            selected: _picked.contains(option.id),
                            feedback: _feedbackFor(option.id, result),
                            onChanged: result != null
                                ? null
                                : (on) {
                                    playSfx(context, Sfx.tap);
                                    setState(
                                      () => on
                                          ? _picked.add(option.id)
                                          : _picked.remove(option.id),
                                    );
                                  },
                          ),
                      ],
                    ),
                  ],
                ),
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
                    if (result != null) ...[
                      _Legend(l10n: l10n),
                      Text(
                        l10n.neighborResult(
                          result.correct.length,
                          result.neighborCount,
                          result.wrong.length,
                        ),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: result.isPerfect
                              ? AnswerColors.correct(theme.brightness)
                              : null,
                        ),
                      ),
                      Text(
                        l10n.neighborAccuracy(
                          NumberFormat.percentPattern(l10n.localeName)
                              .format(result.accuracy),
                        ),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge,
                      ),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                        ),
                        onPressed: widget.onContinue,
                        child: Text(
                          state.index == state.length - 1
                              ? l10n.seeResults
                              : l10n.continueButton,
                        ),
                      ),
                    ] else
                      FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                        ),
                        onPressed: _picked.isEmpty
                            ? null
                            : () => widget.onConfirm({..._picked}),
                        child: Text(l10n.neighborConfirm),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static _ChipFeedback _feedbackFor(String id, NeighborResult? result) {
    if (result == null) return _ChipFeedback.none;
    if (result.correct.contains(id)) return _ChipFeedback.correct;
    if (result.wrong.contains(id)) return _ChipFeedback.wrong;
    if (result.missed.contains(id)) return _ChipFeedback.missed;
    return _ChipFeedback.dimmed;
  }
}

enum _ChipFeedback { none, correct, wrong, missed, dimmed }

/// A selectable country name; after Confirm it shows its result with a
/// color and an icon (not color alone).
class _NeighborChip extends StatelessWidget {
  const new({
    required this.country,
    required this.language,
    required this.selected,
    required this.feedback,
    required this.onChanged,
    super.key,
  });

  final Country country;
  final String language;
  final bool selected;
  final _ChipFeedback feedback;

  /// `null` once answered.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (Color? accent, IconData? icon) = switch (feedback) {
      _ChipFeedback.correct => (
        AnswerColors.correct(theme.brightness),
        Icons.check_circle,
      ),
      _ChipFeedback.wrong => (AnswerColors.wrong(scheme), Icons.cancel),
      _ChipFeedback.missed => (scheme.tertiary, Icons.error_outline),
      _ChipFeedback.none || _ChipFeedback.dimmed => (null, null),
    };
    final dimmed = feedback == _ChipFeedback.dimmed;

    final label = Text(country.name.resolve(language));
    final onChanged = this.onChanged;
    if (onChanged != null) {
      return FilterChip(
        label: label,
        selected: selected,
        onSelected: onChanged,
      );
    }
    // Answered: a plain (not disabled) chip, so results stay readable.
    return Chip(
      label: label,
      labelStyle: TextStyle(
        color: dimmed ? scheme.onSurface.withValues(alpha: 0.7) : null,
      ),
      avatar: icon == null ? null : Icon(icon, color: accent, size: 20),
      side: BorderSide(
        color: accent ?? scheme.outlineVariant,
        width: accent == null ? 1 : 2,
      ),
      backgroundColor: accent?.withValues(alpha: 0.14),
    );
  }
}

class _Legend extends StatelessWidget {
  const new({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget item(IconData icon, Color color, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Icon(icon, color: color, size: 18),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 16,
      children: [
        item(
          Icons.check_circle,
          AnswerColors.correct(theme.brightness),
          l10n.neighborLegendCorrect,
        ),
        item(
          Icons.cancel,
          AnswerColors.wrong(theme.colorScheme),
          l10n.neighborLegendWrong,
        ),
        item(
          Icons.error_outline,
          theme.colorScheme.tertiary,
          l10n.neighborLegendMissed,
        ),
      ],
    );
  }
}
