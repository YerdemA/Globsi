import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:globsi/core/data/preferences.dart';
import 'package:globsi/core/stats/practice_stats.dart';
import 'package:globsi/core/stats/review_service.dart';
import 'package:globsi/features/turkey/engine/exam_round.dart';

/// Right and wrong answers per exam topic, on the device only (one JSON
/// value in shared_preferences). Kept apart from [PracticeStats], which
/// counts countries. Cleared together with the statistics.
final examStatsProvider =
    NotifierProvider<ExamStatsService, Map<String, AnswerCount>>(
      ExamStatsService.new,
    );

class ExamStatsService extends Notifier<Map<String, AnswerCount>> {
  static const storageKey = 'examStats';

  /// Key of the exam mode in the spaced repetition state.
  static const reviewMode = 'exam';

  @override
  Map<String, AnswerCount> build() {
    final raw = ref.read(sharedPreferencesProvider).stringOrNull(storageKey);
    if (raw == null) return const {};
    try {
      return {
        for (final MapEntry(:key, :value)
            in (jsonDecode(raw) as Map<String, Object?>).entries)
          key: AnswerCount.fromJson(value),
      };
    } on Object {
      // Broken data reads as no statistics.
      return const {};
    }
  }

  /// Adds a finished round, here and to spaced repetition (per item).
  Future<void> record(ExamRound round) async {
    final next = {...state};
    for (final (i, q) in round.questions.indexed) {
      final add = round.isCorrect(i)
          ? const AnswerCount(correct: 1)
          : const AnswerCount(wrong: 1);
      next[q.topicId] = (next[q.topicId] ?? const AnswerCount()) + add;
    }
    state = next;
    await ref
        .read(sharedPreferencesProvider)
        .setString(
          storageKey,
          jsonEncode({
            for (final MapEntry(:key, :value) in next.entries)
              key: value.toJson(),
          }),
        );
    await ref.read(reviewProvider.notifier).record(reviewMode, [
      for (final (i, q) in round.questions.indexed)
        (countryId: q.subject, correct: round.isCorrect(i)),
    ]);
  }

  Future<void> reset() async {
    state = const {};
    await ref.read(sharedPreferencesProvider).remove(storageKey);
  }
}
