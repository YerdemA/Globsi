import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/core/data/country_repository.dart';
import 'package:globsi/core/stats/practice_stats.dart';
import 'package:globsi/core/stats/stats_service.dart';
import 'package:globsi/core/ui/flag_image.dart';
import 'package:globsi/core/ui/readable_width.dart';
import 'package:globsi/features/flags_learn/flag_detail_sheet.dart';
import 'package:globsi/features/practice/engine/practice_filter.dart';
import 'package:globsi/features/practice/practice_labels.dart';
import 'package:globsi/features/stats/badge_labels.dart';
import 'package:globsi/features/stats/badges.dart';
import 'package:globsi/features/turkey/exam_stats.dart';
import 'package:globsi/features/turkey/turkey_providers.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Overall accuracy, most confused countries and best scores.
class StatsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final stats = ref.watch(statsProvider);
    final catalog = ref.watch(countryCatalogProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.statsTitle)),
      body: ReadableWidth(
        child: _StatsBody(
          stats: stats,
          catalog: catalog,
          badges: ref.watch(badgesProvider),
          exam: ref.watch(examStatsProvider),
          examTopics:
              ref.watch(examDataProvider).value?.titles(l10n.localeName) ??
              const {},
        ),
      ),
    );
  }
}

class _StatsBody extends StatelessWidget {
  const new({
    required this.stats,
    required this.catalog,
    required this.badges,
    required this.exam,
    required this.examTopics,
  });

  final PracticeStats stats;
  final CountryCatalog? catalog;
  final List<BadgeProgress> badges;

  /// Exam answers per topic id, and the topics' names in display order.
  final Map<String, AnswerCount> exam;
  final Map<String, String> examTopics;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final missed = stats.mostMissed();
    final bests = [
      for (final MapEntry(:key, :value) in stats.bestScores.entries)
        if (key.split('|') case [final mode, final filter])
          (
            mode: PracticeMode.values.where((m) => m.name == mode).firstOrNull,
            filter: PracticeFilter.fromKey(filter),
            score: value,
          ),
    ]..sort((a, b) => (a.mode?.index ?? 9).compareTo(b.mode?.index ?? 9));

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      children: [
        if (stats.isEmpty && exam.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 16, 32, 8),
            child: Text(l10n.statsEmpty, textAlign: TextAlign.center),
          )
        else if (!stats.isEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: _StatTile(
                    label: l10n.statsRounds,
                    value: '${stats.roundsCompleted}',
                  ),
                ),
                Expanded(
                  child: _StatTile(
                    label: l10n.statsAccuracy,
                    value: _percent(stats.totals(), language),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (final mode in PracticeMode.values)
            if (stats.totals(mode: mode.name) case final t when t.total > 0)
              _AccuracyRow(label: mode.label(l10n), count: t),
        ],
        if (missed.isNotEmpty) ...[
          _SectionTitle(l10n.statsMostMissed),
          for (final m in missed)
            if (catalog?[m.countryId] case final country?)
              ListTile(
                leading: FlagImage(country: country, width: 48, height: 36),
                title: Text(country.name.resolve(language)),
                subtitle: Text(
                  l10n.statsMissedCount(m.count.wrong, m.count.correct),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showFlagDetail(context, country),
              ),
        ],
        if (bests.isNotEmpty) ...[
          _SectionTitle(l10n.statsBestScores),
          for (final b in bests)
            ListTile(
              title: Text(b.mode?.label(l10n) ?? ''),
              subtitle: Text(
                describeFilter(
                  b.filter,
                  l10n,
                  withChoices: b.mode?.hasSimilarChoices ?? true,
                ),
              ),
              trailing: Text(
                l10n.summaryScore(b.score.score, b.score.total),
                style: theme.textTheme.titleMedium,
              ),
            ),
        ],
        if (examTopics.keys.any((id) => (exam[id]?.total ?? 0) > 0)) ...[
          _SectionTitle(l10n.menuExam),
          for (final MapEntry(key: id, value: name) in examTopics.entries)
            if (exam[id] case final count? when count.total > 0)
              _AccuracyRow(label: name, count: count),
        ],
        _SectionTitle(l10n.badgesTitle),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            l10n.badgesEarned(
              badges.where((b) => b.earned).length,
              badges.length,
            ),
            style: theme.textTheme.bodyMedium,
          ),
        ),
        const SizedBox(height: 8),
        GridView.extent(
          maxCrossAxisExtent: 112,
          childAspectRatio: 0.8,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: [
            // Earned first, then the closest to being earned.
            for (final b in _sorted(badges)) BadgeTile(badge: b),
          ],
        ),
      ],
    );
  }
}

/// Locale-aware percentage ("%80" in Turkish, "80%" in English).
String _percent(AnswerCount c, String language) => c.total == 0
    ? '–'
    : NumberFormat.percentPattern(language).format(c.correct / c.total);

/// A name with its share of right answers, as a number and as a bar.
class _AccuracyRow extends StatelessWidget {
  const new({required this.label, required this.count});

  final String label;
  final AnswerCount count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Text(label, style: theme.textTheme.titleMedium),
                ),
                Text(
                  _percent(count, l10n.localeName),
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
            ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: ColoredBox(
                  color: scheme.surfaceContainerHighest,
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: count.correct / count.total,
                    child: ColoredBox(
                      color: scheme.primary,
                      child: const SizedBox(height: 8),
                    ),
                  ),
                ),
              ),
            ),
            Text(
              l10n.statsAnswers(count.correct, count.total),
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: theme.textTheme.displayMedium),
        Text(label, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleLarge),
  );
}

/// Earned first, then by progress; ties keep their list order.
List<BadgeProgress> _sorted(List<BadgeProgress> badges) {
  double rank(BadgeProgress b) => b.earned ? 2 : b.current / b.target;
  final indexed = [...badges.indexed]
    ..sort((a, b) {
      final byRank = rank(b.$2).compareTo(rank(a.$2));
      return byRank != 0 ? byRank : a.$1.compareTo(b.$1);
    });
  return [for (final (_, b) in indexed) b];
}
