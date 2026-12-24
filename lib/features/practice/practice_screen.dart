import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/app/router.dart';
import 'package:globsi/core/ads/ad_banner.dart';
import 'package:globsi/core/ads/ad_service.dart';
import 'package:globsi/core/data/country.dart';
import 'package:globsi/core/data/country_repository.dart';
import 'package:globsi/core/data/preferences.dart';
import 'package:globsi/core/geo/globe_geometry.dart';
import 'package:globsi/core/sound/sound_effects.dart';
import 'package:globsi/core/stats/practice_stats.dart';
import 'package:globsi/core/stats/review_service.dart';
import 'package:globsi/core/stats/stats_service.dart';
import 'package:globsi/features/globe/globe_providers.dart';
import 'package:globsi/features/practice/engine/practice_filter.dart';
import 'package:globsi/features/practice/engine/question_generator.dart';
import 'package:globsi/features/practice/engine/round_state.dart';
import 'package:globsi/features/practice/find_question_view.dart';
import 'package:globsi/features/practice/football_data.dart';
import 'package:globsi/features/practice/practice_labels.dart';
import 'package:globsi/features/practice/practice_setup_view.dart';
import 'package:globsi/features/practice/question_view.dart';
import 'package:globsi/features/practice/round_summary_view.dart';
import 'package:globsi/features/stats/badge_labels.dart';
import 'package:globsi/features/stats/badges.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Map or flag practice: filters → 10 questions → summary.
class PracticeScreen extends ConsumerStatefulWidget {
  const new({required this.mode, this.random, this.onTypeChanged, super.key});

  final PracticeMode mode;

  /// Offers the question type switch on the setup page (see
  /// `PracticeVariantsScreen`).
  final ValueChanged<PracticeMode>? onTypeChanged;

  /// Randomness for question order and options; injectable for tests.
  final Random? random;

  @override
  ConsumerState<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends ConsumerState<PracticeScreen> {
  late final Random _random = widget.random ?? Random();

  /// Filters are remembered per mode between visits.
  String get _filterPrefKey => 'practiceFilter.${widget.mode.name}';

  late PracticeFilter _filter = PracticeFilter.fromKey(
    ref.read(sharedPreferencesProvider).stringOrNull(_filterPrefKey) ?? '',
  );

  void _setFilter(PracticeFilter filter) {
    setState(() => _filter = filter);
    unawaited(
      ref.read(sharedPreferencesProvider).setString(_filterPrefKey, filter.key),
    );
  }

  /// Whether the finished round beat the previous best for its filter.
  bool _newBest = false;

  /// Badges the last round earned, shown on its summary.
  List<BadgeProgress> _newBadges = const [];

  /// `null` while choosing filters.
  RoundState? _round;

  bool get _playing => _round != null && !_round!.isFinished;

  QuestionGenerator _generator(CountryCatalog catalog) => QuestionGenerator(
    countries: catalog.countries,
    filter: _filter,
    mode: widget.mode,
    random: _random,
    weight: (c) => ref.read(reviewProvider).weight(widget.mode.name, c.id),
    players: widget.mode == PracticeMode.football
        ? ref.read(footballersProvider).value ?? const {}
        : const {},
  );

  void _start(CountryCatalog catalog) {
    final round = RoundState.start(_generator(catalog).generateRound());
    setState(() => _round = round);
    if (round.isShortened) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.practiceShortenedStarted(round.length))),
        );
    }
  }

  void _answer(Country country) {
    final round = _round!;
    setState(() => _round = round.answer(country));
    _sfx(country.id == round.current.answer.id ? Sfx.correct : Sfx.wrong);
  }

  void _sfx(Sfx sfx) => ref.read(soundEffectsProvider).play(sfx);

  void _continue(RoundState round) {
    final next = round.next();
    setState(() {
      _round = next;
      _newBest = false;
      _newBadges = const [];
    });
    if (next.isFinished) {
      _sfx(Sfx.roundEnd);
      unawaited(_record(next));
    }
  }

  Future<void> _record(RoundState round) async {
    final badgesBefore = ref.read(badgesProvider);
    final score = BestScore(round.score, round.length);
    final results = [
      for (final (i, q) in round.questions.indexed)
        (countryId: q.asked.id, correct: round.choices[i].id == q.answer.id),
    ];
    unawaited(
      ref.read(reviewProvider.notifier).record(widget.mode.name, results),
    );
    final previous = await ref
        .read(statsProvider.notifier)
        .recordRound(
          mode: widget.mode.name,
          filterKey: _filter.key,
          results: results,
        );
    if (!mounted) return;
    final earned = newlyEarned(badgesBefore, ref.read(badgesProvider));
    if (earned.isNotEmpty) {
      setState(() => _newBadges = earned);
      _sfx(Sfx.badge);
    }
    // Preload a full-screen ad now, in case leaving the summary may show one.
    _ads(
      (ads) => ads.prepareInterstitial(ref.read(statsProvider).roundsCompleted),
    );
    // A first round on a filter is not a "new best".
    if (previous != null && score.isBetterThan(previous)) {
      setState(() => _newBest = true);
    }
  }

  /// Runs an ad call; ad problems must never break the round flow (§8).
  void _ads(void Function(AdService ads) call) {
    try {
      call(ref.read(adServiceProvider));
    } on Object catch (e) {
      debugPrint('Ad call failed: $e');
    }
  }

  /// Leaving the summary is the only place a full-screen ad may appear.
  void _leaveSummary(VoidCallback then) {
    _ads((ads) => ads.onLeaveSummary(ref.read(statsProvider).roundsCompleted));
    then();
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
    if ((leave ?? false) && mounted) setState(() => _round = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final catalog = ref.watch(countryCatalogProvider);
    final geometry = widget.mode.usesGlobe
        ? ref.watch(globeGeometryProvider)
        : null;
    final players = widget.mode == PracticeMode.football
        ? ref.watch(footballersProvider)
        : null;
    // Question types of one menu entry share its title.
    final title = (widget.mode.variants.firstOrNull ?? widget.mode).label(l10n);

    final Widget body;
    if (catalog.hasError ||
        (geometry?.hasError ?? false) ||
        (players?.hasError ?? false)) {
      body = Center(
        child: FilledButton(
          onPressed: () => ref
            ..invalidate(countryCatalogProvider)
            ..invalidate(geoDatasetProvider)
            ..invalidate(footballersProvider),
          child: Text(l10n.retry),
        ),
      );
    } else if (catalog.value case final catalog?
        when (geometry == null || geometry.hasValue) &&
            (players == null || players.hasValue)) {
      body = _buildPhase(catalog, geometry?.value);
    } else {
      body = const Center(child: CircularProgressIndicator());
    }

    return PopScope(
      canPop: !_playing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          unawaited(_confirmQuit());
        } else if (_round?.isFinished ?? false) {
          _leaveSummary(() {});
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(title)),
        body: body,
        // Banner only on the summary; never during questions (§8).
        bottomNavigationBar: (_round?.isFinished ?? false)
            ? const AdBanner()
            : null,
      ),
    );
  }

  Widget _buildPhase(CountryCatalog catalog, GlobeGeometry? geometry) {
    final round = _round;
    if (round == null) {
      return PracticeSetupView(
        filter: _filter,
        poolSize: _generator(catalog).pool.length,
        showSimilarChoices: widget.mode.hasSimilarChoices,
        note: switch (widget.mode) {
          PracticeMode.oddNeighbor => AppLocalizations.of(
            context,
          ).oddNeighborNote,
          PracticeMode.football => AppLocalizations.of(context).footballNote,
          _ => null,
        },
        mode: widget.mode,
        onTypeChanged: widget.onTypeChanged,
        onChanged: _setFilter,
        onStart: () => _start(catalog),
      );
    }
    if (round.isFinished) {
      final language = Localizations.localeOf(context).languageCode;
      final l10n = AppLocalizations.of(context);
      return RoundSummaryView(
        score: round.score,
        total: round.length,
        results: round.results,
        mistakes: [
          for (final (i, q) in round.questions.indexed)
            if (round.choices[i].id != q.answer.id)
              (
                country: q.asked,
                detail: l10n.summaryYourAnswer(
                  optionLabel(widget.mode, q, round.choices[i], language),
                ),
              ),
        ],
        isNewBest: _newBest,
        newBadges: [for (final b in _newBadges) b.title(l10n)],
        onPlayAgain: () => _leaveSummary(() => _start(catalog)),
        onChangeFilters: () =>
            _leaveSummary(() => setState(() => _round = null)),
        onMainMenu: () => _leaveSummary(() => context.go(Routes.home)),
      );
    }
    if (widget.mode == PracticeMode.find) {
      return FindQuestionView(
        state: round,
        geometry: geometry!,
        countries: catalog.countries,
        onAnswer: _answer,
        onContinue: () => _continue(round),
      );
    }
    return QuestionView(
      mode: widget.mode,
      state: round,
      geometry: geometry,
      onAnswer: (id) =>
          _answer(round.current.options.firstWhere((o) => o.id == id)),
      onContinue: () => _continue(round),
    );
  }
}
