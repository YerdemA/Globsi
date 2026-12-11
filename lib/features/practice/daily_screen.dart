import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/app/router.dart';
import 'package:globsi/core/ads/ad_banner.dart';
import 'package:globsi/core/data/country_repository.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/core/sound/sound_effects.dart';
import 'package:globsi/core/ui/readable_width.dart';
import 'package:globsi/features/globe/globe_providers.dart';
import 'package:globsi/features/practice/daily_calendar.dart';
import 'package:globsi/features/practice/daily_service.dart';
import 'package:globsi/features/practice/engine/daily_challenge.dart';
import 'package:globsi/features/practice/engine/round_state.dart';
import 'package:globsi/features/practice/question_view.dart';
import 'package:globsi/features/practice/round_summary_view.dart';
import 'package:globsi/features/stats/badge_labels.dart';
import 'package:globsi/features/stats/badges.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The daily challenge: an intro with the calendar and streak, ten mixed
/// questions, then the summary. One result per day is kept.
class DailyScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<DailyScreen> createState() => _DailyScreenState();
}

class _DailyScreenState extends ConsumerState<DailyScreen> {
  late final DateTime _today = _dateOnly(ref.read(todayProvider)());
  List<DailyQuestion>? _questions;
  RoundState? _round;
  List<BadgeProgress> _newBadges = const [];

  static DateTime _dateOnly(DateTime t) => DateTime(t.year, t.month, t.day);

  bool get _playing => _round != null && !_round!.isFinished;

  void _start(CountryCatalog catalog) {
    final questions = DailyChallenge.questionsFor(_today, catalog.countries);
    setState(() {
      _questions = questions;
      _round = RoundState.start([for (final q in questions) q.question]);
    });
  }

  void _answer(String id) {
    final round = _round!;
    setState(
      () => _round = round.answer(
        round.current.options.firstWhere((o) => o.id == id),
      ),
    );
    _sfx(id == round.current.answer.id ? Sfx.correct : Sfx.wrong);
  }

  void _sfx(Sfx sfx) => ref.read(soundEffectsProvider).play(sfx);

  void _continue() {
    final next = _round!.next();
    setState(() => _round = next);
    if (next.isFinished) {
      _sfx(Sfx.roundEnd);
      unawaited(_record(next));
    }
  }

  Future<void> _record(RoundState round) async {
    final before = ref.read(badgesProvider);
    await ref.read(dailyProvider.notifier).record(_today, round.score);
    if (!mounted) return;
    final earned = newlyEarned(before, ref.read(badgesProvider));
    if (earned.isNotEmpty) {
      setState(() => _newBadges = earned);
      _sfx(Sfx.badge);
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
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.quitRoundConfirm),
          ),
        ],
      ),
    );
    if ((leave ?? false) && mounted) {
      setState(() {
        _round = null;
        _questions = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final catalog = ref.watch(countryCatalogProvider);
    final geometry = ref.watch(globeGeometryProvider);

    final Widget body;
    if (catalog.hasError || geometry.hasError) {
      body = Center(
        child: FilledButton(
          onPressed: () => ref
            ..invalidate(countryCatalogProvider)
            ..invalidate(geoDatasetProvider),
          child: Text(l10n.retry),
        ),
      );
    } else if ((catalog.value, geometry.value) case (
      final catalog?,
      final geometry?,
    )) {
      body = _buildPhase(catalog, geometry);
    } else {
      body = const Center(child: CircularProgressIndicator());
    }

    return PopScope(
      canPop: !_playing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmQuit());
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.menuDaily)),
        body: body,
        // Banner only on the summary (§8 rule 2).
        bottomNavigationBar: (_round?.isFinished ?? false)
            ? const AdBanner()
            : null,
      ),
    );
  }

  Widget _buildPhase(CountryCatalog catalog, GlobeGeometry geometry) {
    final round = _round;
    if (round == null) {
      return _DailyIntro(today: _today, onStart: () => _start(catalog));
    }
    final questions = _questions!;
    if (round.isFinished) {
      final language = Localizations.localeOf(context).languageCode;
      final l10n = AppLocalizations.of(context);
      return RoundSummaryView(
        score: round.score,
        total: round.length,
        note: l10n.dailyStreak(ref.watch(dailyProvider).streak(_today)),
        mistakes: [
          for (final (i, q) in questions.indexed)
            if (round.choices[i].id != q.question.answer.id)
              (
                country: q.question.answer,
                detail: l10n.summaryYourAnswer(
                  optionLabel(q.mode, q.question, round.choices[i], language),
                ),
              ),
        ],
        newBadges: [for (final b in _newBadges) b.title(l10n)],
        onMainMenu: () => context.go(Routes.home),
      );
    }
    return QuestionView(
      key: ValueKey(round.index),
      mode: questions[round.index].mode,
      state: round,
      geometry: geometry,
      onAnswer: _answer,
      onContinue: _continue,
    );
  }
}

class _DailyIntro extends ConsumerWidget {
  const new({required this.today, required this.onStart});

  final DateTime today;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final history = ref.watch(dailyProvider);
    final score = history.scoreOn(today);
    final total = DailyChallenge.modeMix.length;
    return ReadableWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  score == null
                      ? l10n.dailyIntro
                      : l10n.dailyDoneToday(score, total),
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 8,
                  children: [
                    Icon(
                      Icons.local_fire_department,
                      color: theme.colorScheme.tertiary,
                    ),
                    Flexible(
                      child: Text(
                        l10n.dailyStreak(history.streak(today)),
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.dailyCalendarTitle,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                DailyCalendar(month: today, today: today, history: history),
              ],
            ),
          ),
          if (score == null)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  onPressed: onStart,
                  child: Text(l10n.practiceStart),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
