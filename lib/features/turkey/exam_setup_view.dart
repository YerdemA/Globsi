import 'package:globsi/core/ui/readable_width.dart';
import 'package:globsi/features/turkey/engine/exam_data.dart';
import 'package:globsi/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Topic choice before an exam-prep round.
class ExamSetupView extends StatelessWidget {
  const new({
    required this.data,
    required this.selected,
    required this.onChanged,
    required this.onStart,
    super.key,
  });

  final ExamData data;
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final titles = {
      for (final t in data.topics) t.id: t.title.resolve(language),
      ExamData.factsId: data.factsTitle.resolve(language),
    };
    final all = data.topicIds.toSet();
    return ReadableWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(l10n.examIntro, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.examTopics,
                        style: theme.textTheme.titleMedium,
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
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final id in data.topicIds)
                      FilterChip(
                        label: Text(titles[id]!),
                        selected: selected.contains(id),
                        onSelected: (on) => onChanged(
                          on ? {...selected, id} : ({...selected}..remove(id)),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: selected.isEmpty ? null : onStart,
                child: Text(
                  selected.isEmpty ? l10n.examPickTopic : l10n.practiceStart,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
