import 'dart:async';

import 'package:globsi/app/localized_names.dart';
import 'package:globsi/core/data/country.dart';
import 'package:globsi/core/geo/globe_camera.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/core/geo/mean_direction.dart';
import 'package:globsi/core/sound/sound_effects.dart';
import 'package:globsi/core/ui/flag_image.dart';
import 'package:globsi/core/ui/split_layout.dart';
import 'package:globsi/features/globe/globe_controller.dart';
import 'package:globsi/features/globe/globe_view.dart';
import 'package:globsi/features/practice/engine/round_state.dart';
import 'package:globsi/features/practice/option_button.dart';
import 'package:globsi/features/practice/question_keys.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Find on the map: a country is named and the user taps it on the globe,
/// then confirms. Afterwards the globe turns to the right country; a wrong
/// pick stays shown in the second color. The picked country is not named
/// before answering (that would give it away). A hint button outlines the
/// answer's continent. No ads here (§8).
class FindQuestionView extends StatefulWidget {
  const new({
    required this.state,
    required this.geometry,
    required this.countries,
    required this.onAnswer,
    required this.onContinue,
    super.key,
  });

  final RoundState state;
  final GlobeGeometry geometry;

  /// Every selectable country (tap targets for tiny ones, names).
  final List<Country> countries;
  final ValueChanged<Country> onAnswer;
  final VoidCallback onContinue;

  @override
  State<FindQuestionView> createState() => _FindQuestionViewState();
}

class _FindQuestionViewState extends State<FindQuestionView>
    with SingleTickerProviderStateMixin {
  late final GlobeController _controller = GlobeController(
    vsync: this,
    initial: const GlobeCamera(centerLat: 20, centerLon: 15),
  );
  late Map<String, Country> _byId = _index(widget.countries);
  Country? _picked;

  /// Countries of the answer's continent once the hint is used.
  Set<String> _hintIds = const {};

  static Map<String, Country> _index(List<Country> countries) => {
    for (final c in countries) c.id: c,
  };

  @override
  void didUpdateWidget(FindQuestionView old) {
    super.didUpdateWidget(old);
    if (!identical(old.countries, widget.countries)) {
      _byId = _index(widget.countries);
    }
    final state = widget.state;
    if (old.state.index != state.index) {
      // A new question: clear the pick and hint and zoom back out.
      _picked = null;
      _hintIds = const {};
      unawaited(
        _controller.animateTo(
          GlobeCamera(
            centerLat: _controller.camera.centerLat,
            centerLon: _controller.camera.centerLon,
          ),
        ),
      );
    } else if (!old.state.isAnswered && state.isAnswered) {
      final answer = state.current.answer;
      unawaited(
        _controller.focusOn(
          widget.geometry,
          answer.id,
          lat: answer.centroidLat,
          lon: answer.centroidLon,
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTap(String? id) {
    if (widget.state.isAnswered) return;
    final country = id == null ? null : _byId[id];
    if (country != null) {
      playSfx(context, Sfx.tap);
      setState(() => _picked = country);
    }
  }

  void _showContinent() {
    final continent = widget.state.current.answer.continent;
    final members = [
      for (final c in widget.countries)
        if (c.continent == continent) c,
    ];
    setState(() => _hintIds = {for (final c in members) c.id});
    final center = meanDirection([
      for (final c in members) (lat: c.centroidLat, lon: c.centroidLon),
    ]);
    if (center != null) {
      unawaited(
        _controller.animateTo(
          GlobeCamera(centerLat: center.lat, centerLon: center.lon),
        ),
      );
    }
  }

  void _zoom(double factor) => unawaited(
    _controller.animateTo(
      _controller.camera.zoomedBy(factor),
      duration: const Duration(milliseconds: 300),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final state = widget.state;
    final answer = state.current.answer;
    final choice = state.currentChoice;
    final wrong = choice != null && choice.id != answer.id ? choice : null;

    // Before answering the pick is highlighted; afterwards the answer is,
    // with a wrong pick in the second color.
    final highlighted = choice == null ? _picked : answer;

    final header = <Widget>[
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
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Row(
          spacing: 12,
          children: [
            FlagImage(country: answer, width: 64, height: 48),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    answer.name.resolve(language),
                    style: theme.textTheme.titleLarge,
                  ),
                  Text(
                    l10n.findQuestion,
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
    ];
    final globe = ClipRect(
      child: Stack(
        children: [
          Positioned.fill(
            child: GlobeView(
              controller: _controller,
              geometry: widget.geometry,
              tinyTargets: [
                for (final c in widget.countries)
                  if (c.isTiny)
                    (id: c.id, lat: c.centroidLat, lon: c.centroidLon),
              ],
              selectedId: highlighted?.id,
              selectedMarker: highlighted != null && highlighted.isTiny
                  ? (lat: highlighted.centroidLat, lon: highlighted.centroidLon)
                  : null,
              relatedIds: {?wrong?.id},
              outlineIds: _hintIds,
              onCountryTap: _onTap,
            ),
          ),
          Positioned(
            right: 12,
            top: 12,
            child: Column(
              spacing: 8,
              children: [
                IconButton.filledTonal(
                  icon: const Icon(Icons.add),
                  tooltip: l10n.zoomIn,
                  onPressed: () => _zoom(2),
                ),
                IconButton.filledTonal(
                  icon: const Icon(Icons.remove),
                  tooltip: l10n.zoomOut,
                  onPressed: () => _zoom(0.5),
                ),
              ],
            ),
          ),
        ],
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
            if (choice == null) ...[
              Text(
                _picked == null ? l10n.findHint : l10n.findPicked,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              if (_hintIds.isEmpty)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: _showContinent,
                  icon: const Icon(Icons.lightbulb_outline),
                  label: Text(l10n.findHintContinent),
                )
              else
                Text(
                  l10n.findHintShown(answer.continent.label(l10n)),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: _picked == null
                    ? null
                    : () => widget.onAnswer(_picked!),
                child: Text(l10n.neighborConfirm),
              ),
            ] else ...[
              _Feedback(
                correct: wrong == null,
                text: wrong == null
                    ? l10n.answerCorrect
                    : l10n.findWrong(wrong.name.resolve(language)),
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
            ],
          ],
        ),
      ),
    );

    return QuestionKeys(
      onEnter: choice != null
          ? widget.onContinue
          : _picked == null
          ? null
          : () => widget.onAnswer(_picked!),
      child: LayoutBuilder(
        builder: (context, constraints) => SplitLayout.isWide(constraints)
            ? SplitLayout.row(
                constraints,
                picture: globe,
                side: [...header, footer],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...header,
                  Expanded(child: globe),
                  footer,
                ],
              ),
      ),
    );
  }
}

/// Right / wrong with an icon as well as a color.
class _Feedback extends StatelessWidget {
  const new({required this.correct, required this.text});

  final bool correct;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = correct
        ? AnswerColors.correct(theme.brightness)
        : AnswerColors.wrong(theme.colorScheme);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8,
      children: [
        Icon(correct ? Icons.check_circle : Icons.cancel, color: color),
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
