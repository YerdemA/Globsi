import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/app/router.dart';
import 'package:globsi/core/ads/ad_banner.dart';
import 'package:globsi/core/ads/ad_service.dart';
import 'package:globsi/core/data/country_repository.dart';
import 'package:globsi/core/data/preferences.dart';
import 'package:globsi/core/sound/sound_effects.dart';
import 'package:globsi/core/stats/practice_stats.dart';
import 'package:globsi/core/stats/stats_service.dart';
import 'package:globsi/features/globe/globe_providers.dart';
import 'package:globsi/features/practice/engine/neighbor_round.dart';
import 'package:globsi/features/practice/engine/practice_filter.dart';
import 'package:globsi/features/practice/neighbor_question_view.dart';
import 'package:globsi/features/practice/practice_setup_view.dart';
import 'package:globsi/features/practice/round_summary_view.dart';
import 'package:globsi/features/stats/badge_labels.dart';
import 'package:globsi/features/stats/badges.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Neighbour practice: filters → up to 10 countries → summary.
class NeighborPracticeScreen extends ConsumerStatefulWidget {
  const new({this.random, this.onTypeChanged, super.key});

  /// Randomness for questions and options; injectable for tests.
  final Random? random;

  /// Offers the question type switch on the setup page.
  final ValueChanged<PracticeMode>? onTypeChanged;

  @override
  ConsumerState<NeighborPracticeScreen> createState() =>
      _NeighborPracticeScreenState();
}

class _NeighborPracticeScreenState
    extends ConsumerState<NeighborPracticeScreen> {
  static const PracticeMode _mode = PracticeMode.neighbors;
  static final String _filterPrefKey = 'practiceFilter.${_mode.name}';

  late final Random _random = widget.random ?? Random();
  late PracticeFilter _filter = PracticeFilter.fromKey(
    ref.read(sharedPreferencesProvider).stringOrNull(_filterPrefKey) ?? '',
  );
  NeighborRoundState? _round;
  bool _newBest = false;

  /// Badges the last round earned, shown on its summary.
  List<BadgeProgress> _newBadges = const [];

  bool get _playing => _round != null && !_round!.isFinished;

  NeighborQuestionGenerator _generator(CountryCatalog catalog) =>
      NeighborQuestionGenerator(
        countries: catalog.countries,
        filter: _filter,
        random: _random,
      );

  void _setFilter(PracticeFilter filter) {
    setState(() => _filter = filter);
    unawaited(
      ref.read(sharedPreferencesProvider).setString(_filterPrefKey, filter.key),
    );
  }

  void _start(CountryCatalog catalog) {
    final round = NeighborRoundState.start(_generator(catalog).generateRound());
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

  void _continue(NeighborRoundState round) {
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

  void _sfx(Sfx sfx) => ref.read(soundEffectsProvider).play(sfx);

  Future<void> _record(NeighborRoundState round) async {
    final badgesBefore = ref.read(badgesProvider);
    final score = BestScore(round.perfectCount, round.length);
    final previous = await ref
        .read(statsProvider.notifier)
        .recordRound(
          mode: _mode.name,
          filterKey: _filter.key,
          results: [
            for (final (i, q) in round.questions.indexed)
              (countryId: q.country.id, correct: round.results[i].isPerfect),
          ],
        );
    if (!mounted) return;
    final earned = newlyEarned(badgesBefore, ref.read(badgesProvider));
    if (earned.isNotEmpty) {
      setState(() => _newBadges = earned);
      _sfx(Sfx.badge);
    }
    _ads(
      (ads) => ads.prepareInterstitial(ref.read(statsProvider).roundsCompleted),
    );
    if (previous != null && score.isBetterThan(previous)) {
      setState(() => _newBest = true);
    }
  }

  /// Ad problems must never break the round flow (§8).
  void _ads(void Function(AdService ads) call) {
    try {
      call(ref.read(adServiceProvider));
    } on Object catch (e) {
      debugPrint('Ad call failed: $e');
    }
  }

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

    final Widget body;
    if (catalog.hasError) {
      body = Center(
        child: FilledButton(
          onPressed: () => ref.invalidate(countryCatalogProvider),
          child: Text(l10n.retry),
        ),
      );
    } else if (catalog.value case final catalog?) {
      body = _buildPhase(catalog);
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
        appBar: AppBar(title: Text(l10n.menuNeighborPractice)),
        body: body,
        // Banner only on the summary; never during questions (§8).
        bottomNavigationBar: (_round?.isFinished ?? false)
            ? const AdBanner()
            : null,
      ),
    );
  }

  Widget _buildPhase(CountryCatalog catalog) {
    final l10n = AppLocalizations.of(context);
    final round = _round;
    if (round == null) {
      return PracticeSetupView(
        filter: _filter,
        poolSize: _generator(catalog).pool.length,
        showSimilarChoices: false,
        note: l10n.neighborIslandsNote,
        mode: _mode,
        onTypeChanged: widget.onTypeChanged,
        onChanged: _setFilter,
        onStart: () => _start(catalog),
      );
    }
    if (round.isFinished) {
      return RoundSummaryView(
        score: round.perfectCount,
        total: round.length,
        results: [for (final r in round.results) r.isPerfect],
        note: l10n.summaryAverageAccuracy(
          NumberFormat.percentPattern(l10n.localeName)
              .format(round.averageAccuracy),
        ),
        mistakes: [
          for (final (i, q) in round.questions.indexed)
            if (round.results[i] case final r when !r.isPerfect)
              (
                country: q.country,
                detail: l10n.summaryNeighborDetail(
                  r.correct.length,
                  r.neighborCount,
                  r.wrong.length,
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
    return NeighborQuestionView(
      state: round,
      // The map after answering is a bonus; questions never wait for it.
      geometry: ref.watch(globeGeometryProvider).value,
      countryById: (id) => catalog[id],
      onConfirm: (picked) {
        final next = round.answer(picked);
        setState(() => _round = next);
        _sfx(next.currentResult!.isPerfect ? Sfx.correct : Sfx.wrong);
      },
      onContinue: () => _continue(round),
    );
  }
}
