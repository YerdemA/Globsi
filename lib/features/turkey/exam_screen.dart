import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/core/ads/ad_banner.dart';
import 'package:globsi/core/data/preferences.dart';
import 'package:globsi/core/data/province.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/core/sound/sound_effects.dart';
import 'package:globsi/core/stats/review_service.dart';
import 'package:globsi/core/ui/readable_width.dart';
import 'package:globsi/features/turkey/engine/exam_data.dart';
import 'package:globsi/features/turkey/engine/exam_round.dart';
import 'package:globsi/features/turkey/exam_question_view.dart';
import 'package:globsi/features/turkey/exam_setup_view.dart';
import 'package:globsi/features/turkey/exam_stats.dart';
import 'package:globsi/features/turkey/turkey_providers.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// YKS/KPSS geography of Turkey: pick topics, play 10 questions, see the
/// summary. Chosen topics are remembered (`examTopics`).
class ExamScreen extends ConsumerStatefulWidget {
  const new({this.random, super.key});

  /// Injectable for tests.
  final Random? random;

  @override
  ConsumerState<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends ConsumerState<ExamScreen> {
  static const _topicsKey = 'examTopics';

  late final Random _random = widget.random ?? Random();
  Set<String>? _topics;
  ExamRound? _round;

  bool get _playing => _round != null && !_round!.isFinished;

  Set<String> _savedTopics(ExamData data) {
    final saved = ref
        .read(sharedPreferencesProvider)
        .stringOrNull(_topicsKey)
        ?.split(',')
        .where(data.topicIds.contains)
        .toSet();
    return saved == null || saved.isEmpty ? data.topicIds.toSet() : saved;
  }

  void _setTopics(Set<String> topics) {
    setState(() => _topics = topics);
    unawaited(
      ref
          .read(sharedPreferencesProvider)
          .setString(_topicsKey, topics.join(',')),
    );
  }

  void _start(ExamData data, Set<String> topics) => setState(
    () => _round = ExamRound(
      ExamQuestionGenerator(
        data: data,
        random: _random,
        weight: (subject) => ref
            .read(reviewProvider)
            .weight(ExamStatsService.reviewMode, subject),
      ).generateRound(topics),
    ),
  );

  void _sfx(Sfx sfx) => ref.read(soundEffectsProvider).play(sfx);

  void _answer(ExamAnswer answer) {
    final next = _round!.answer(answer);
    setState(() => _round = next);
    _sfx(next.isCorrect(next.index) ? Sfx.correct : Sfx.wrong);
  }

  void _continue() {
    final next = _round!.next();
    setState(() => _round = next);
    if (next.isFinished) {
      _sfx(Sfx.roundEnd);
      unawaited(ref.read(examStatsProvider.notifier).record(next));
    }
  }

  Future<void> _confirmQuit() async {
    final l10n = AppLocalizations.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.quitRoundTitle),
        content: Text(l10n.quitRoundBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.quitRoundConfirm),
          ),
        ],
      ),
    );
    if ((leave ?? false) && mounted) setState(() => _round = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final data = ref.watch(examDataProvider);
    final geometry = ref.watch(turkeyGeometryProvider);
    final provinces = ref.watch(provincesProvider);
    final body = switch ((data, geometry, provinces)) {
      (
        AsyncData(value: final d),
        AsyncData(value: final g),
        AsyncData(value: final p),
      ) =>
        _phase(d, g, p),
      (AsyncError(), _, _) ||
      (_, AsyncError(), _) ||
      (_, _, AsyncError()) => Center(child: Text(l10n.loadError)),
      _ => const Center(child: CircularProgressIndicator()),
    };
    return PopScope(
      canPop: !_playing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmQuit());
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.menuExam)),
        body: body,
        // Banner only on the summary; never during questions (§8).
        bottomNavigationBar: (_round?.isFinished ?? false)
            ? const AdBanner()
            : null,
      ),
    );
  }

  Widget _phase(
    ExamData data,
    GlobeGeometry geometry,
    List<Province> provinces,
  ) {
    final topics = _topics ??= _savedTopics(data);
    final round = _round;
    if (round == null) {
      return ExamSetupView(
        data: data,
        selected: topics,
        onChanged: _setTopics,
        onStart: () => _start(data, topics),
      );
    }
    if (round.isFinished) {
      return _ExamSummary(
        round: round,
        onPlayAgain: () => _start(data, topics),
        onChangeTopics: () => setState(() => _round = null),
        onMainMenu: () => Navigator.of(context).maybePop(),
      );
    }
    return ExamQuestionView(
      round: round,
      geometry: geometry,
      provinces: provinces,
      onAnswer: _answer,
      onContinue: _continue,
    );
  }
}

class _ExamSummary extends StatelessWidget {
  const new({
    required this.round,
    required this.onPlayAgain,
    required this.onChangeTopics,
    required this.onMainMenu,
  });

  final ExamRound round;
  final VoidCallback onPlayAgain;
  final VoidCallback onChangeTopics;
  final VoidCallback onMainMenu;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final score = round.score;
    final total = round.length;
    final ratio = total == 0 ? 0 : score / total;
    final mistakes = [
      for (var i = 0; i < total; i++)
        if (!round.isCorrect(i)) round.questions[i],
    ];
    return ReadableWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 24),
              children: [
                Text(
                  l10n.summaryTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.summaryScore(score, total),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.displayMedium,
                ),
                Text(
                  ratio >= 0.9
                      ? l10n.summaryGreat
                      : ratio >= 0.6
                      ? l10n.summaryGood
                      : l10n.summaryKeepGoing,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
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
                for (final q in mistakes)
                  ListTile(
                    leading: const Icon(Icons.cancel_outlined),
                    title: Text(q.prompt.resolve(language)),
                    subtitle: Text(
                      l10n.examAnswerWas(q.answer.resolve(language)),
                    ),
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
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                    ),
                    onPressed: onPlayAgain,
                    icon: const Icon(Icons.replay),
                    label: Text(l10n.playAgain),
                  ),
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: onChangeTopics,
                    child: Text(l10n.examChangeTopics),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: onMainMenu,
                    child: Text(l10n.mainMenu),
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
