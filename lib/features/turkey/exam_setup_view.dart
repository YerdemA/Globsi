import 'package:globsi/app/mode_art.dart';
import 'package:globsi/app/mode_colors.dart';
import 'package:globsi/core/stats/practice_stats.dart';
import 'package:globsi/core/ui/readable_width.dart';
import 'package:globsi/features/practice/round_widgets.dart';
import 'package:globsi/features/turkey/engine/exam_data.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Topic choice before an exam-prep round.
class ExamSetupView extends StatelessWidget {
  const new({
    required this.data,
    required this.selected,
    required this.accuracy,
    required this.onChanged,
    required this.onStart,
    super.key,
  });

  final ExamData data;
  final Set<String> selected;

  /// Answers so far per topic id.
  final Map<String, AnswerCount> accuracy;
  final ValueChanged<Set<String>> onChanged;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final titles = data.titles(language);
    final all = data.topicIds.toSet();
    final colors = ModeColors.practice(theme.brightness);
    return ReadableWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ModeBanner(
                  text: l10n.menuExamSubtitle,
                  colors: colors,
                  art: ExamArt(colors: colors),
                ),
                const SizedBox(height: 12),
                Text(l10n.examIntro, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.examTopics,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    TextButton(
                      onPressed: () => onChanged(
                        selected.length == all.length ? const {} : all,
                      ),
                      child: Text(
                        selected.length == all.length
                            ? l10n.examSelectNone
                            : l10n.examSelectAll,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (final id in data.topicIds)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(titles[id]!),
                    subtitle: Text(switch (accuracy[id]) {
                      final count? when count.total > 0 =>
                        l10n.examTopicAccuracy(
                          (count.correct * 100 / count.total).round(),
                        ),
                      _ => l10n.examTopicNew,
                    }),
                    value: selected.contains(id),
                    onChanged: (on) => onChanged(
                      on ?? false
                          ? {...selected, id}
                          : ({...selected}..remove(id)),
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: MainButton(
                onPressed: selected.isEmpty ? null : onStart,
                label: selected.isEmpty
                    ? l10n.examPickTopic
                    : l10n.practiceStart,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
